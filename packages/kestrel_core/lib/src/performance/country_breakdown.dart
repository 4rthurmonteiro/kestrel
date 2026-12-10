import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../storage/database.dart';

/// Store traffic and sales of one country, both stores together.
@immutable
class CountryRow {
  const CountryRow({required this.code, this.impressions = 0, this.pageViews = 0, this.downloads = 0, this.units = 0});

  /// Two letters, lowercase; `zz` for countries a store does not name.
  final String code;

  /// App Store only: Google Play reports no impressions.
  final int impressions;

  /// App Store product page views plus Google Play store listing visitors.
  final int pageViews;

  /// App Store first-time downloads plus Google Play store listing
  /// acquisitions.
  final int downloads;

  /// Net units sold, refunds subtracted.
  final int units;

  bool get isUnknown => code == 'zz';
  String get name => countryNames[code]?.$1 ?? code.toUpperCase();

  /// The language a store listing for this country would use.
  String get language => countryNames[code]?.$2 ?? 'Other';

  double? get conversion => pageViews == 0 ? null : downloads / pageViews;

  CountryRow operator +(CountryRow o) => CountryRow(
    code: code,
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
  const CountryBreakdown(this.countries);

  /// Most page views first, then downloads and units. Includes `zz`.
  final List<CountryRow> countries;

  /// Countries a store does not name: Google Play groups countries with few
  /// visitors as "Other".
  CountryRow? get unknown => countries.where((c) => c.isUnknown).firstOrNull;

  int get pageViews => countries.fold(0, (sum, c) => sum + c.pageViews);

  /// Known countries grouped by [CountryRow.language], ordered like
  /// [countries].
  List<LanguageRow> get languages {
    final byLanguage = <String, List<CountryRow>>{};
    for (final c in countries) {
      if (!c.isUnknown) (byLanguage[c.language] ??= []).add(c);
    }
    final rows = [
      for (final MapEntry(key: language, value: rows) in byLanguage.entries)
        LanguageRow(language, [for (final r in rows) r.code], rows.reduce((a, b) => a + b)),
    ];
    return rows..sort((a, b) => _order(a.total, b.total));
  }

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
          'SELECT country, SUM(impressions) AS impressions, SUM(page_views) AS page_views, '
          'SUM(downloads) AS downloads, 0 AS units FROM store_metrics '
          "WHERE app_id = ?1 AND source = '' AND day BETWEEN ?2 AND ?3 GROUP BY country "
          'UNION ALL SELECT country, 0, 0, 0, SUM(units) FROM revenues '
          'WHERE app_id = ?1 AND day BETWEEN ?2 AND ?3 GROUP BY country',
          variables: [Variable.withString(appId), Variable.withString(from), Variable.withString(to)],
          readsFrom: {db.storeMetrics, db.revenues},
        )
        .get();
    final byCountry = <String, CountryRow>{};
    for (final r in rows) {
      final code = r.read<String>('country');
      final row = CountryRow(
        code: code,
        impressions: r.read<int?>('impressions') ?? 0,
        pageViews: r.read<int?>('page_views') ?? 0,
        downloads: r.read<int?>('downloads') ?? 0,
        units: r.read<int?>('units') ?? 0,
      );
      byCountry[code] = byCountry[code] == null ? row : byCountry[code]! + row;
    }
    final countries = [
      for (final c in byCountry.values)
        if (c.impressions != 0 || c.pageViews != 0 || c.downloads != 0 || c.units != 0) c,
    ]..sort(_order);
    return CountryBreakdown(countries);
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
