import 'package:drift/drift.dart';

import '../../auth/access_tokens.dart';
import '../../campaigns/campaigns.dart';
import '../../config/config.dart';
import '../../http/kestrel_http_client.dart';
import '../../model.dart';
import '../../performance/records.dart';
import '../../performance/sync.dart';
import '../../storage/database.dart';
import '../source.dart';
import 'google_api.dart';

/// Active users, retention cohorts and first-open sources from Firebase
/// Analytics, through the Google Analytics Data API (GA4). See
/// docs/METRICS.md, section 4.
class Ga4Sync implements PerformanceSync {
  Ga4Sync({required this.client, required this.tokens, DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    client.setRateLimit(host, const Duration(milliseconds: 300));
  }

  static const scope = 'https://www.googleapis.com/auth/analytics.readonly';
  static const host = 'analyticsdata.googleapis.com';

  /// GA4 allows at most 12 cohorts per request.
  static const cohortsPerRequest = 12;

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;
  final DateTime Function() _clock;

  @override
  String get name => 'Google Analytics';

  Future<Map<String, Object?>> _report(String property, Map<String, Object?> body) async => await postGoogleJson(
    client,
    tokens,
    Uri.https(host, '/v1beta/properties/$property:runReport'),
    body,
    source: name,
    hint: 'Add the service account email as a Viewer of GA4 property $property (Admin, Property access management).',
  ) as Map<String, Object?>;

  static List<(List<String>, List<String>)> rowsOf(Map<String, Object?> report) => [
    for (final row in (report['rows'] as List? ?? const []).cast<Map<String, Object?>>())
      (
        [for (final v in (row['dimensionValues'] as List? ?? const [])) (v as Map)['value'] as String? ?? ''],
        [for (final v in (row['metricValues'] as List? ?? const [])) (v as Map)['value'] as String? ?? '0'],
      ),
  ];

  @override
  Future<SyncResult> run(KestrelDatabase db, SyncWindow window, {void Function(String)? onProgress}) async {
    final apps = window.apps.where((a) => a.ga4Property != null).toList();
    if (apps.isEmpty) return SyncResult(name, notes: const ['No app has ga4_property.']);
    var rows = 0;
    for (final app in apps) {
      onProgress?.call('$name: ${app.id}');
      rows += await _activeUsers(db, app, window);
      rows += await _retention(db, app, window);
      rows += await _acquisition(db, app, window);
      rows += await _campaigns(db, app, window);
    }
    return SyncResult(name, rows: rows);
  }

  Future<int> _activeUsers(KestrelDatabase db, AppConfig app, SyncWindow window) async {
    final report = await _report(app.ga4Property!, {
      'dateRanges': [
        {'startDate': window.from, 'endDate': window.to},
      ],
      'dimensions': [
        {'name': 'date'},
      ],
      'metrics': [
        {'name': 'activeUsers'},
        {'name': 'active7DayUsers'},
        {'name': 'active28DayUsers'},
      ],
    });
    final rows = rowsOf(report);
    await db.batch((b) {
      for (final (dims, metrics) in rows) {
        b.insert(
          db.engagements,
          EngagementsCompanion.insert(
            appId: app.id,
            day: googleDay(dims[0]),
            dau: Value(int.tryParse(metrics[0])),
            wau: Value(int.tryParse(metrics[1])),
            mau: Value(int.tryParse(metrics[2])),
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
    return rows.length;
  }

  /// Daily first-session cohorts from 30 days before the window, so D30
  /// fills in as days pass. A day N value stays null until day N is over.
  Future<int> _retention(KestrelDatabase db, AppConfig app, SyncWindow window) async {
    final today = dayKey(_clock());
    final start = DateTime.parse(window.from).subtract(const Duration(days: 30));
    final cohortDays = [
      for (var d = start; !d.isAfter(DateTime.parse(window.to)); d = d.add(const Duration(days: 1))) dayKey(d),
    ];
    var written = 0;
    for (var i = 0; i < cohortDays.length; i += cohortsPerRequest) {
      final chunk = cohortDays.sublist(i, (i + cohortsPerRequest).clamp(0, cohortDays.length));
      final report = await _report(app.ga4Property!, {
        'dimensions': [
          {'name': 'cohort'},
          {'name': 'cohortNthDay'},
        ],
        'metrics': [
          {'name': 'cohortActiveUsers'},
          {'name': 'cohortTotalUsers'},
        ],
        'cohortSpec': {
          'cohorts': [
            for (final day in chunk)
              {
                'name': day,
                'dimension': 'firstSessionDate',
                'dateRange': {'startDate': day, 'endDate': day},
              },
          ],
          'cohortsRange': {'granularity': 'DAILY', 'startOffset': 0, 'endOffset': 30},
        },
      });
      final byCohort = <String, Map<int, (int active, int total)>>{};
      for (final (dims, metrics) in rowsOf(report)) {
        (byCohort[dims[0]] ??= {})[int.parse(dims[1])] = (int.tryParse(metrics[0]) ?? 0, int.tryParse(metrics[1]) ?? 0);
      }
      await db.batch((b) {
        for (final MapEntry(key: cohort, value: days) in byCohort.entries) {
          final size = days[0]?.$2 ?? days.values.first.$2;
          if (size == 0) continue;
          int? at(int n) {
            final complete = DateTime.parse(cohort).add(Duration(days: n + 1));
            if (!complete.isBefore(DateTime.parse(today).add(const Duration(days: 1)))) return null;
            return days[n]?.$1 ?? 0;
          }

          b.insert(
            db.retentions,
            RetentionsCompanion.insert(
              appId: app.id,
              cohortDay: cohort,
              cohortSize: size,
              day1: Value(at(1)),
              day7: Value(at(7)),
              day30: Value(at(30)),
            ),
            mode: InsertMode.insertOrReplace,
          );
          written++;
        }
      });
    }
    return written;
  }

  Future<int> _acquisition(KestrelDatabase db, AppConfig app, SyncWindow window) async {
    final report = await _report(app.ga4Property!, {
      'dateRanges': [
        {'startDate': window.from, 'endDate': window.to},
      ],
      'dimensions': [
        {'name': 'date'},
        {'name': 'firstUserSource'},
        {'name': 'firstUserMedium'},
        {'name': 'firstUserCampaignName'},
      ],
      'metrics': [
        {'name': 'eventCount'},
      ],
      'dimensionFilter': {
        'filter': {
          'fieldName': 'eventName',
          'stringFilter': {'value': 'first_open'},
        },
      },
    });
    final rows = rowsOf(report);
    if (rows.any((r) => r.$1.length < 4)) throw SourceFormatException(name, 'acquisition rows have fewer dimensions');
    await db.batch((b) {
      for (final (dims, metrics) in rows) {
        b.insert(
          db.acquisitions,
          AcquisitionsCompanion.insert(
            appId: app.id,
            day: googleDay(dims[0]),
            source: dims[1],
            medium: dims[2],
            campaign: dims[3],
            firstOpens: int.tryParse(metrics[0]) ?? 0,
          ),
          mode: InsertMode.insertOrReplace,
        );
      }
    });
    return rows.length;
  }

  /// GA4 placeholders that are not campaigns.
  static const notCampaigns = {'', '(not set)', '(direct)', '(organic)', '(referral)', '(none)', '(data deleted)'};

  /// New users and revenue per first-user campaign on Android, as Google
  /// Play campaign results. Revenue counts every purchase and ad event GA4
  /// has for the users the campaign brought, in the property currency.
  Future<int> _campaigns(KestrelDatabase db, AppConfig app, SyncWindow window) async {
    final report = await _report(app.ga4Property!, {
      'dateRanges': [
        {'startDate': window.from, 'endDate': window.to},
      ],
      'dimensions': [
        {'name': 'date'},
        {'name': 'platform'},
        {'name': 'firstUserCampaignName'},
      ],
      'metrics': [
        {'name': 'newUsers'},
        {'name': 'totalRevenue'},
      ],
    });
    final records = parseCampaigns(report, app.id);
    await db.saveCampaignResults(records);
    return records.length;
  }

  static List<CampaignResultRecord> parseCampaigns(Map<String, Object?> report, String appId) {
    final currency = (report['metadata'] as Map?)?['currencyCode'] as String? ?? 'USD';
    final records = <CampaignResultRecord>[];
    for (final (dims, metrics) in rowsOf(report)) {
      if (dims.length < 3 || metrics.length < 2) {
        throw SourceFormatException('Google Analytics', 'campaign rows have fewer columns');
      }
      if (dims[1].toLowerCase() != 'android' || notCampaigns.contains(dims[2].toLowerCase())) continue;
      records.add(
        CampaignResultRecord(
          appId: appId,
          campaign: dims[2],
          channel: Channel.googlePlay,
          day: googleDay(dims[0]),
          downloads: int.tryParse(metrics[0]) ?? 0,
          revenueMicros: toMicros(metrics[1]),
          currency: currency,
        ),
      );
    }
    return records;
  }
}
