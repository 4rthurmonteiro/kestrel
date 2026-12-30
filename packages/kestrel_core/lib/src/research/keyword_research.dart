import 'package:drift/drift.dart' show Value;
import 'package:meta/meta.dart';

import '../config/config.dart';
import '../metrics/keyword_metrics.dart';
import '../model.dart';
import '../sources/source.dart';
import '../storage/database.dart';
import '../website/search_console_report.dart';
import 'expansion.dart';
import 'official_popularity.dart';
import 'relevance.dart';

/// What to research.
@immutable
class ResearchRequest {
  const ResearchRequest({
    required this.seeds,
    required this.countries,
    this.channels = Channel.values,
    this.app,
    this.expander = const KeywordExpander(),
    this.websiteSearch = const {},
  });

  final List<String> seeds;
  final List<String> countries;
  final List<Channel> channels;

  /// Search Console data per country, for the Google channel: its queries
  /// that contain a seed join the keywords, and every Google keyword shows
  /// its website clicks and impressions.
  final Map<String, SearchConsoleReport> websiteSearch;

  /// When set, relevance is read and suggested for this app.
  final AppConfig? app;

  final KeywordExpander expander;
}

/// The metrics of one keyword in one country and channel.
@immutable
class KeywordResult {
  const KeywordResult({
    required this.keyword,
    required this.country,
    required this.channel,
    required this.popularity,
    required this.difficulty,
    required this.opportunity,
    required this.depth,
    this.relevance,
    this.suggestedRelevance,
    this.topResults = const [],
    this.search,
    this.estimate,
    this.searchVolume,
  });

  final String keyword;
  final String country;
  final Channel channel;

  /// Official when a service gave a number, otherwise Kestrel's estimate.
  final Metric popularity;

  /// Kestrel's autocomplete estimate, set when [popularity] is official, so
  /// the two can be compared.
  final Metric? estimate;

  /// Average monthly Google searches, from Keyword Planner.
  final int? searchVolume;

  /// Null on Google, where there is no difficulty yet.
  final Metric? difficulty;
  final Metric opportunity;
  final AutocompleteDepth depth;

  /// Set by the user.
  final Relevance? relevance;

  /// Kestrel's guess, shown when the user has not decided.
  final Relevance? suggestedRelevance;

  final List<StoreApp> topResults;

  /// How the website did for this keyword in Search Console, on Google.
  final QueryPerformance? search;

  Map<String, Object?> toJson() => {
    'keyword': keyword,
    'country': country,
    'channel': channel.name,
    'popularity': popularity.toJson(),
    if (estimate != null) 'estimated_popularity': estimate!.toJson(),
    if (searchVolume != null) 'monthly_searches': searchVolume,
    'difficulty': difficulty?.toJson(),
    'opportunity': opportunity.toJson(),
    'autocomplete': {'depth': depth.depth, 'position': depth.position, 'length': depth.length},
    'relevance': relevance?.name,
    'suggested_relevance': suggestedRelevance?.name,
    'top_results': [for (final a in topResults) a.toJson()],
    if (channel == Channel.google) 'search_console': search?.toJson(),
  };
}

/// A problem that skipped part of the research. The rest still ran.
@immutable
class ResearchError {
  const ResearchError({required this.country, required this.channel, this.keyword, required this.message});

  final String country;
  final Channel channel;
  final String? keyword;
  final String message;

  Map<String, Object?> toJson() => {
    'country': country,
    'channel': channel.name,
    'keyword': keyword,
    'message': message,
  };

  @override
  String toString() => '${channel.label} ${country.toUpperCase()}${keyword == null ? '' : ' "$keyword"'}: $message';
}

/// The outcome of a research run.
@immutable
class ResearchReport {
  const ResearchReport({
    required this.generatedAt,
    required this.request,
    required this.results,
    required this.hiddenIrrelevant,
    required this.errors,
  });

  final DateTime generatedAt;
  final ResearchRequest request;

  /// Best opportunity first. Keywords marked irrelevant are left out.
  final List<KeywordResult> results;

  /// How many keywords were left out because they are marked irrelevant.
  final int hiddenIrrelevant;

  final List<ResearchError> errors;

  Map<String, Object?> toJson() => {
    'generated_at': generatedAt.toUtc().toIso8601String(),
    'app': request.app?.id,
    'seeds': request.seeds,
    'countries': request.countries,
    'channels': [for (final c in request.channels) c.name],
    'hidden_irrelevant': hiddenIrrelevant,
    'results': [for (final r in results) r.toJson()],
    'errors': [for (final e in errors) e.toJson()],
  };
}

/// Whether every word of one of [seeds] is a word of [query].
bool matchesAnySeed(String query, List<String> seeds) {
  List<String> words(String s) => s.toLowerCase().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  final queryWords = words(query).toSet();
  return seeds.any((seed) {
    final seedWords = words(seed);
    return seedWords.isNotEmpty && seedWords.every(queryWords.contains);
  });
}

/// Expands seeds into keywords and scores each one, per country and channel.
///
/// Every snapshot and top result list is saved for the day, so running it
/// again the same day updates instead of duplicating. A failing source skips
/// its channel or keyword and is reported, so one broken service does not
/// stop the rest. Formulas are in docs/METRICS.md.
class KeywordResearch {
  KeywordResearch({
    required this.db,
    required this.autocomplete,
    required this.search,
    this.official = const {},
    DateTime Function()? clock,
    this.onProgress,
    this.isCancelled,
  }) : _clock = clock ?? DateTime.now;

  final KestrelDatabase db;
  final Map<Channel, AutocompleteSource> autocomplete;
  final Map<Channel, StoreSearchSource> search;

  /// Official popularity, like Apple Ads on the App Store and Keyword
  /// Planner on Google. It replaces the estimate for the keywords it has a
  /// number for; when it fails, the estimate is used and the error reported.
  final Map<Channel, PopularitySource> official;
  final DateTime Function() _clock;

  /// Called with a short message as work progresses.
  final void Function(String message)? onProgress;

  /// Asked before each keyword. When true, the run stops with what it has.
  final bool Function()? isCancelled;

  static const _autocompleteLabel = {
    Channel.appStore: 'App Store autocomplete depth',
    Channel.googlePlay: 'Google Play autocomplete depth',
    Channel.google: 'Google autocomplete depth',
  };

  static const _searchLabel = {
    Channel.appStore: 'top 10 App Store results (iTunes Search API)',
    Channel.googlePlay: 'top 10 Google Play results',
  };

  Future<ResearchReport> run(ResearchRequest request) async {
    final now = _clock();
    final day = dayKey(now);
    final app = request.app;
    final relevances = app == null ? const <String, Relevance>{} : await db.relevances(app.id);
    final results = <KeywordResult>[];
    final errors = <ResearchError>[];
    var hidden = 0;

    for (final country in request.countries) {
      for (final channel in request.channels) {
        final source = autocomplete[channel];
        if (source == null) continue;
        if (isCancelled?.call() ?? false) break;

        final website = channel == Channel.google ? request.websiteSearch[country] : null;
        final websiteQueries = website?.byQuery ?? const <String, QueryPerformance>{};
        final keywords = <String>[];
        try {
          onProgress?.call('${channel.label} ${country.toUpperCase()}: expanding ${request.seeds.join(', ')}');
          keywords.addAll(await request.expander.expand(source, request.seeds, country));
        } on Object catch (e) {
          errors.add(ResearchError(country: country, channel: channel, message: 'expansion failed: $e'));
          if (website == null) continue;
        }
        if (website != null) {
          final known = keywords.map((k) => k.toLowerCase()).toSet();
          final fromSearch = website.queries
              .where((q) => !known.contains(q.query.toLowerCase()) && matchesAnySeed(q.query, request.seeds))
              .take(request.expander.maxKeywords)
              .map((q) => q.query);
          keywords.addAll(fromSearch);
        }

        final officialSource = official[channel];
        if (officialSource case final KeywordIdeaSource ideaSource) {
          try {
            onProgress?.call('${channel.label} ${country.toUpperCase()}: ideas from ${ideaSource.label}');
            final known = keywords.map(normalizeKeyword).toSet();
            final ideas = await ideaSource.ideas(request.seeds, country, limit: request.expander.maxKeywords);
            keywords.addAll(ideas.where(known.add));
          } on Object catch (e) {
            errors.add(ResearchError(country: country, channel: channel, message: 'keyword ideas unavailable: $e'));
          }
        }

        var officialValues = const <String, OfficialPopularity>{};
        final wanted = keywords.where((k) => relevances[k] != Relevance.irrelevant).toList();
        if (officialSource != null && wanted.isNotEmpty) {
          try {
            onProgress?.call('${channel.label} ${country.toUpperCase()}: ${officialSource.label}');
            officialValues = await officialSource.popularity(wanted, country);
          } on Object catch (e) {
            errors.add(
              ResearchError(
                country: country,
                channel: channel,
                message: '${officialSource.label} unavailable, using estimates: $e',
              ),
            );
          }
        }

        for (final (i, keyword) in keywords.indexed) {
          if (isCancelled?.call() ?? false) break;
          final relevance = relevances[keyword];
          if (relevance == Relevance.irrelevant) {
            hidden++;
            continue;
          }
          onProgress?.call('${channel.label} ${country.toUpperCase()}: ${i + 1}/${keywords.length} $keyword');
          try {
            final result = await _score(
              keyword,
              country,
              channel,
              source,
              day,
              officialValues[normalizeKeyword(keyword)],
              officialSource?.label,
            );
            results.add(
              KeywordResult(
                search: websiteQueries[keyword.toLowerCase()],
                keyword: result.keyword,
                country: country,
                channel: channel,
                popularity: result.popularity,
                difficulty: result.difficulty,
                opportunity: result.opportunity,
                depth: result.depth,
                topResults: result.topResults,
                estimate: result.estimate,
                searchVolume: result.searchVolume,
                relevance: relevance,
                suggestedRelevance: relevance == null && app != null ? suggestRelevance(keyword, app) : null,
              ),
            );
          } on Object catch (e) {
            errors.add(ResearchError(country: country, channel: channel, keyword: keyword, message: '$e'));
          }
        }
      }
    }

    results.sort((a, b) {
      final byOpportunity = b.opportunity.value.compareTo(a.opportunity.value);
      return byOpportunity != 0 ? byOpportunity : b.popularity.value.compareTo(a.popularity.value);
    });
    return ResearchReport(
      generatedAt: now,
      request: request,
      results: results,
      hiddenIrrelevant: hidden,
      errors: errors,
    );
  }

  Future<KeywordResult> _score(
    String keyword,
    String country,
    Channel channel,
    AutocompleteSource source,
    String day,
    OfficialPopularity? officialValue,
    String? officialLabel,
  ) async {
    final depth = await measureAutocompleteDepth(source, keyword, country);
    final estimate = Metric(autocompletePopularity(depth), MetricType.estimated, _autocompleteLabel[channel]!);
    final popularity = officialValue == null
        ? estimate
        : Metric(
            officialValue.value,
            MetricType.official,
            officialValue.period == null ? officialLabel! : '$officialLabel, ${officialValue.period}',
          );

    Metric? difficultyMetric;
    var top = const <StoreApp>[];
    final searchSource = search[channel];
    if (channel.isStore && searchSource != null) {
      top = await searchSource.search(keyword, country);
      difficultyMetric = Metric(
        difficulty(keyword, top.map(Competitor.fromApp).toList()),
        MetricType.estimated,
        _searchLabel[channel]!,
      );
    }
    final opportunityMetric = Metric(
      opportunity(popularity.value, difficultyMetric?.value),
      MetricType.derived,
      difficultyMetric == null ? 'popularity (no difficulty on this channel)' : 'popularity × (100 − difficulty) / 100',
    );

    final keywordId = await db.keywordId(keyword, country, channel, now: _clock());
    await db.saveSnapshot(
      keywordId: keywordId,
      day: day,
      popularity: popularity.value,
      popularityType: popularity.type,
      difficulty: difficultyMetric?.value,
      opportunity: opportunityMetric.value,
      estimatedPopularity: officialValue == null ? null : estimate.value,
      searchVolume: officialValue?.searchVolume,
    );
    if (top.isNotEmpty) {
      await db.saveCompetitors(keywordId, day, [
        for (final (rank, app) in top.indexed)
          CompetitorsCompanion.insert(
            keywordId: keywordId,
            day: day,
            rank: rank + 1,
            storeAppId: app.id,
            title: app.title,
            developer: Value(app.developer),
            ratingsCount: Value(app.ratingsCount),
            rating: Value(app.rating),
          ),
      ]);
    }

    return KeywordResult(
      keyword: keyword,
      country: country,
      channel: channel,
      popularity: popularity,
      difficulty: difficultyMetric,
      opportunity: opportunityMetric,
      depth: depth,
      topResults: top,
      estimate: officialValue == null ? null : estimate,
      searchVolume: officialValue?.searchVolume,
    );
  }
}
