import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../model.dart';
import '../storage/database.dart';

/// Store traffic and sales of one country, in the [stores] it came from.
@immutable
class CountryRow {
  const CountryRow({
    required this.code,
    this.stores = const {},
    this.pageViewsByStore = const {},
    this.impressions = 0,
    this.pageViews = 0,
    this.downloads = 0,
    this.units = 0,
  });

  /// Two letters, lowercase; `zz` for countries a store does not name.
  final String code;

  /// The stores the figures come from.
  final Set<Channel> stores;

  /// [pageViews] split by store, to see which store matters in a country.
  final Map<Channel, int> pageViewsByStore;

  /// [store]'s part of [pageViews], or null without page views.
  double? storeShare(Channel store) => pageViews == 0 ? null : (pageViewsByStore[store] ?? 0) / pageViews;

  /// App Store only: Google Play reports no impressions.
  final int impressions;

  /// App Store product page views and Google Play store listing visitors.
  final int pageViews;

  /// App Store first-time downloads and Google Play store listing
  /// acquisitions.
  final int downloads;

  /// Net units sold, refunds subtracted.
  final int units;

  bool get isUnknown => code == 'zz';
  bool get isEmpty => impressions == 0 && pageViews == 0 && downloads == 0 && units == 0;
  String get name => countryNames[code]?.$1 ?? code.toUpperCase();

  /// The language a store listing for this country would use.
  String get language => countryNames[code]?.$2 ?? 'Other';

  double? get conversion => pageViews == 0 ? null : downloads / pageViews;

  CountryRow operator +(CountryRow o) => CountryRow(
    code: code,
    stores: {...stores, ...o.stores},
    pageViewsByStore: {
      for (final s in {...pageViewsByStore.keys, ...o.pageViewsByStore.keys})
        s: (pageViewsByStore[s] ?? 0) + (o.pageViewsByStore[s] ?? 0),
    },
    impressions: impressions + o.impressions,
    pageViews: pageViews + o.pageViews,
    downloads: downloads + o.downloads,
    units: units + o.units,
  );
}

/// The countries of a language, summed.
@immutable
class LanguageRow {
  const LanguageRow(this.language, this.countries, this.total);

  final String language;

  /// Codes, most page views first.
  final List<String> countries;
  final CountryRow total;
}

/// Where an app's store visitors and buyers are, for deciding which
/// languages deserve a localized store listing.
@immutable
class CountryBreakdown {
  /// [perStore] holds one row per country and store.
  CountryBreakdown(this.perStore)
    : countries = _sorted([for (final rows in _groupBy(perStore, (r) => r.code).values) rows.reduce((a, b) => a + b)]);

  final List<CountryRow> perStore;

  /// Both stores together, most page views first, then downloads and units.
  /// Includes `zz`.
  final List<CountryRow> countries;

  /// The stores with any figure.
  Set<Channel> get stores => {for (final r in perStore) ...r.stores};

  /// The same, for one store; every store when [store] is null.
  CountryBreakdown forStore(Channel? store) => store == null
      ? this
      : CountryBreakdown([
          for (final r in perStore)
            if (r.stores.contains(store)) r,
        ]);

  /// Countries a store does not name: Google Play groups countries with few
  /// visitors as "Other".
  CountryRow? get unknown => countries.where((c) => c.isUnknown).firstOrNull;

  int get pageViews => countries.fold(0, (sum, c) => sum + c.pageViews);

  /// Known countries grouped by [CountryRow.language], ordered like
  /// [countries].
  List<LanguageRow> get languages {
    final byLanguage = _groupBy(countries.where((c) => !c.isUnknown), (c) => c.language);
    final rows = [
      for (final MapEntry(key: language, value: rows) in byLanguage.entries)
        LanguageRow(language, [for (final r in rows) r.code], rows.reduce((a, b) => a + b)),
    ];
    return rows..sort((a, b) => _order(a.total, b.total));
  }

  static Map<String, List<CountryRow>> _groupBy(Iterable<CountryRow> rows, String Function(CountryRow) key) {
    final out = <String, List<CountryRow>>{};
    for (final r in rows) {
      (out[key(r)] ??= []).add(r);
    }
    return out;
  }

  static List<CountryRow> _sorted(List<CountryRow> rows) => rows..sort(_order);

  static int _order(CountryRow a, CountryRow b) {
    for (final (x, y) in [(a.pageViews, b.pageViews), (a.downloads, b.downloads), (a.units, b.units)]) {
      if (x != y) return y.compareTo(x);
    }
    return a.code.compareTo(b.code);
  }

  /// Every country with store traffic or sales of [appId] between [from]
  /// and [to], both days included.
  static Future<CountryBreakdown> build(
    KestrelDatabase db,
    String appId, {
    required String from,
    required String to,
  }) async {
    final rows = await db
        .customSelect(
          'SELECT country, channel, SUM(impressions) AS impressions, SUM(page_views) AS page_views, '
          'SUM(downloads) AS downloads, 0 AS units FROM store_metrics '
          "WHERE app_id = ?1 AND source = '' AND day BETWEEN ?2 AND ?3 GROUP BY country, channel "
          'UNION ALL SELECT country, channel, 0, 0, 0, SUM(units) FROM revenues '
          'WHERE app_id = ?1 AND day BETWEEN ?2 AND ?3 GROUP BY country, channel',
          variables: [Variable.withString(appId), Variable.withString(from), Variable.withString(to)],
          readsFrom: {db.storeMetrics, db.revenues},
        )
        .get();
    final byKey = <String, CountryRow>{};
    for (final r in rows) {
      final code = r.read<String>('country');
      final channel = Channel.values.byName(r.read<String>('channel'));
      final row = CountryRow(
        code: code,
        stores: {channel},
        pageViewsByStore: {channel: r.read<int?>('page_views') ?? 0},
        impressions: r.read<int?>('impressions') ?? 0,
        pageViews: r.read<int?>('page_views') ?? 0,
        downloads: r.read<int?>('downloads') ?? 0,
        units: r.read<int?>('units') ?? 0,
      );
      final key = '$code|${channel.name}';
      byKey[key] = byKey[key] == null ? row : byKey[key]! + row;
    }
    return CountryBreakdown([
      for (final r in byKey.values)
        if (!r.isEmpty) r,
    ]);
  }
}

/// Country names in English, and the language its store listing would use:
/// the one most of its store users read, not every official language.
const countryNames = <String, (String, String)>{
  'ae': ('United Arab Emirates', 'Arabic'),
  'al': ('Albania', 'Albanian'),
  'am': ('Armenia', 'Armenian'),
  'ao': ('Angola', 'Portuguese'),
  'ar': ('Argentina', 'Spanish'),
  'at': ('Austria', 'German'),
  'au': ('Australia', 'English'),
  'az': ('Azerbaijan', 'Azerbaijani'),
  'ba': ('Bosnia and Herzegovina', 'Bosnian'),
  'bd': ('Bangladesh', 'Bengali'),
  'be': ('Belgium', 'Dutch'),
  'bg': ('Bulgaria', 'Bulgarian'),
  'bh': ('Bahrain', 'Arabic'),
  'bo': ('Bolivia', 'Spanish'),
  'br': ('Brazil', 'Portuguese'),
  'by': ('Belarus', 'Russian'),
  'ca': ('Canada', 'English'),
  'cg': ('Congo', 'French'),
  'ch': ('Switzerland', 'German'),
  'ci': ('Côte d’Ivoire', 'French'),
  'cl': ('Chile', 'Spanish'),
  'cm': ('Cameroon', 'French'),
  'cn': ('China', 'Chinese (Simplified)'),
  'co': ('Colombia', 'Spanish'),
  'cr': ('Costa Rica', 'Spanish'),
  'cy': ('Cyprus', 'Greek'),
  'cz': ('Czechia', 'Czech'),
  'de': ('Germany', 'German'),
  'dk': ('Denmark', 'Danish'),
  'do': ('Dominican Republic', 'Spanish'),
  'dz': ('Algeria', 'Arabic'),
  'ec': ('Ecuador', 'Spanish'),
  'ee': ('Estonia', 'Estonian'),
  'eg': ('Egypt', 'Arabic'),
  'es': ('Spain', 'Spanish'),
  'fi': ('Finland', 'Finnish'),
  'fr': ('France', 'French'),
  'gb': ('United Kingdom', 'English'),
  'ge': ('Georgia', 'Georgian'),
  'gh': ('Ghana', 'English'),
  'gr': ('Greece', 'Greek'),
  'gt': ('Guatemala', 'Spanish'),
  'hk': ('Hong Kong', 'Chinese (Traditional)'),
  'hn': ('Honduras', 'Spanish'),
  'hr': ('Croatia', 'Croatian'),
  'hu': ('Hungary', 'Hungarian'),
  'id': ('Indonesia', 'Indonesian'),
  'ie': ('Ireland', 'English'),
  'il': ('Israel', 'Hebrew'),
  'in': ('India', 'English'),
  'iq': ('Iraq', 'Arabic'),
  'ir': ('Iran', 'Persian'),
  'is': ('Iceland', 'Icelandic'),
  'it': ('Italy', 'Italian'),
  'jm': ('Jamaica', 'English'),
  'jo': ('Jordan', 'Arabic'),
  'jp': ('Japan', 'Japanese'),
  'ke': ('Kenya', 'English'),
  'kh': ('Cambodia', 'Khmer'),
  'kr': ('South Korea', 'Korean'),
  'kw': ('Kuwait', 'Arabic'),
  'kz': ('Kazakhstan', 'Russian'),
  'lb': ('Lebanon', 'Arabic'),
  'lk': ('Sri Lanka', 'English'),
  'lt': ('Lithuania', 'Lithuanian'),
  'lu': ('Luxembourg', 'French'),
  'lv': ('Latvia', 'Latvian'),
  'ma': ('Morocco', 'Arabic'),
  'md': ('Moldova', 'Romanian'),
  'mk': ('North Macedonia', 'Macedonian'),
  'mm': ('Myanmar', 'Burmese'),
  'mn': ('Mongolia', 'Mongolian'),
  'mo': ('Macao', 'Chinese (Traditional)'),
  'mt': ('Malta', 'English'),
  'mx': ('Mexico', 'Spanish'),
  'my': ('Malaysia', 'Malay'),
  'mz': ('Mozambique', 'Portuguese'),
  'ng': ('Nigeria', 'English'),
  'ni': ('Nicaragua', 'Spanish'),
  'nl': ('Netherlands', 'Dutch'),
  'no': ('Norway', 'Norwegian'),
  'np': ('Nepal', 'Nepali'),
  'nz': ('New Zealand', 'English'),
  'om': ('Oman', 'Arabic'),
  'pa': ('Panama', 'Spanish'),
  'pe': ('Peru', 'Spanish'),
  'ph': ('Philippines', 'English'),
  'pk': ('Pakistan', 'English'),
  'pl': ('Poland', 'Polish'),
  'pr': ('Puerto Rico', 'Spanish'),
  'pt': ('Portugal', 'Portuguese'),
  'py': ('Paraguay', 'Spanish'),
  'qa': ('Qatar', 'Arabic'),
  'ro': ('Romania', 'Romanian'),
  'rs': ('Serbia', 'Serbian'),
  'ru': ('Russia', 'Russian'),
  'sa': ('Saudi Arabia', 'Arabic'),
  'se': ('Sweden', 'Swedish'),
  'sg': ('Singapore', 'English'),
  'si': ('Slovenia', 'Slovenian'),
  'sk': ('Slovakia', 'Slovak'),
  'sn': ('Senegal', 'French'),
  'sv': ('El Salvador', 'Spanish'),
  'th': ('Thailand', 'Thai'),
  'tn': ('Tunisia', 'Arabic'),
  'tr': ('Türkiye', 'Turkish'),
  'tw': ('Taiwan', 'Chinese (Traditional)'),
  'tz': ('Tanzania', 'Swahili'),
  'ua': ('Ukraine', 'Ukrainian'),
  'ug': ('Uganda', 'English'),
  'us': ('United States', 'English'),
  'uy': ('Uruguay', 'Spanish'),
  'uz': ('Uzbekistan', 'Uzbek'),
  've': ('Venezuela', 'Spanish'),
  'vn': ('Vietnam', 'Vietnamese'),
  'za': ('South Africa', 'English'),
};
