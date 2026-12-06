import 'package:meta/meta.dart';

import '../model.dart';

/// Thrown when a source cannot use a response, usually because the service
/// changed its format. Fragile sources throw this rather than guess.
class SourceFormatException implements Exception {
  SourceFormatException(this.source, this.message);

  final String source;
  final String message;

  @override
  String toString() => '$source: $message. The service may have changed its format.';
}

/// Thrown when a service answers with an error status.
class SourceHttpException implements Exception {
  SourceHttpException(this.source, this.statusCode);

  final String source;
  final int statusCode;

  @override
  String toString() => '$source answered HTTP $statusCode.';
}

/// Thrown when a source fails for a reason the user can fix, like missing
/// access. The message says what to check.
class SourceException implements Exception {
  SourceException(this.source, this.message);

  final String source;
  final String message;

  @override
  String toString() => '$source: $message';
}

/// Keyword suggestions as a user types, in one channel.
abstract interface class AutocompleteSource {
  Channel get channel;

  /// Suggestions for [prefix] in [country], in the order the service shows
  /// them. Lower case and trimmed.
  Future<List<String>> suggest(String prefix, String country);
}

/// Store search results, used for competitors, difficulty and rankings.
abstract interface class StoreSearchSource {
  Channel get channel;

  /// The top results for [keyword] in [country], best first.
  Future<List<StoreApp>> search(String keyword, String country, {int limit = 10});
}

/// Where apps rank in store search results.
abstract interface class RankingSource {
  Channel get channel;

  /// How many results [rankedIds] can return at most.
  int get rankingDepth;

  /// Store ids of the results for [keyword] in [country], best first.
  Future<List<String>> rankedIds(String keyword, String country);
}

/// One app in store search results.
@immutable
class StoreApp {
  const StoreApp({
    required this.id,
    required this.title,
    this.developer,
    this.rating,
    this.ratingsCount,
    this.installs,
    this.price,
    this.currency,
    this.genre,
    this.updatedAt,
  });

  /// App Store track id or Google Play package name.
  final String id;
  final String title;
  final String? developer;

  /// Average rating, 0 to 5.
  final double? rating;
  final int? ratingsCount;

  /// Lower bound of the install range shown on Google Play, like 1000000.
  final int? installs;

  final double? price;
  final String? currency;
  final String? genre;
  final DateTime? updatedAt;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'developer': developer,
    'rating': rating,
    'ratings_count': ratingsCount,
    'installs': installs,
    'price': price,
    'currency': currency,
    'genre': genre,
    'updated_at': updatedAt?.toIso8601String(),
  };
}

/// Normalizes a keyword: lower case, trimmed, single spaces.
String normalizeKeyword(String keyword) => keyword.toLowerCase().trim().replaceAll(RegExp(r'\s+'), ' ');

/// The main language of each supported country, as a BCP 47 tag.
///
/// Stores and Google answer in the language asked for, which changes the
/// suggestions. Countries not listed use English.
const countryLanguages = {
  'ar': 'es-AR',
  'at': 'de-AT',
  'au': 'en-AU',
  'be': 'nl-BE',
  'br': 'pt-BR',
  'ca': 'en-CA',
  'ch': 'de-CH',
  'cl': 'es-CL',
  'co': 'es-CO',
  'de': 'de-DE',
  'dk': 'da-DK',
  'es': 'es-ES',
  'fi': 'fi-FI',
  'fr': 'fr-FR',
  'gb': 'en-GB',
  'ie': 'en-IE',
  'in': 'en-IN',
  'it': 'it-IT',
  'jp': 'ja-JP',
  'kr': 'ko-KR',
  'mx': 'es-MX',
  'nl': 'nl-NL',
  'no': 'nb-NO',
  'nz': 'en-NZ',
  'pe': 'es-PE',
  'pl': 'pl-PL',
  'pt': 'pt-PT',
  'se': 'sv-SE',
  'tr': 'tr-TR',
  'us': 'en-US',
};

String languageFor(String country) => countryLanguages[country] ?? 'en-US';
