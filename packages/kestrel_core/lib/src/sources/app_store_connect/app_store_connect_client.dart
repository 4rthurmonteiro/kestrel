import 'dart:convert';
import 'dart:io' show gzip;

import 'package:http/http.dart' as http;

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../source.dart';

/// An App Store Connect API error, with Apple's own explanation.
class AppStoreConnectException implements Exception {
  AppStoreConnectException(this.statusCode, this.detail);

  final int statusCode;
  final String detail;

  @override
  String toString() {
    final hint = switch (statusCode) {
      401 => ' Check app_store_connect.issuer_id, key_id and the .p8 file in the credentials file.',
      403 => ' The API key needs the Admin role for analytics reports, or Finance or Sales for sales reports.',
      _ => '',
    };
    return 'App Store Connect: HTTP $statusCode $detail.$hint';
  }
}

/// The App Store Connect API calls Kestrel uses. See
/// https://developer.apple.com/documentation/appstoreconnectapi
class AppStoreConnectClient {
  AppStoreConnectClient(this.client, this.tokens) {
    client.setRateLimit(host, const Duration(milliseconds: 300));
  }

  static const name = 'App Store Connect';
  static const host = 'api.appstoreconnect.apple.com';

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;

  Future<Map<String, String>> _headers() async => {'authorization': 'Bearer ${(await tokens.token()).reveal()}'};

  Future<http.Response> _send(String method, Uri url, {Object? json, Map<String, String>? extra}) async {
    final request = http.Request(method, url)..headers.addAll({...await _headers(), ...?extra});
    if (json != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(json);
    }
    return client.fetch(request);
  }

  Never _fail(http.Response r) {
    var detail = '';
    try {
      final errors = (jsonDecode(r.body) as Map)['errors'] as List;
      detail = errors.map((e) => (e as Map)['detail'] ?? e['title']).join('; ');
    } on Object {
      detail = r.reasonPhrase ?? '';
    }
    throw AppStoreConnectException(r.statusCode, detail);
  }

  /// Follows `links.next` and returns every item in `data`.
  Future<List<Map<String, Object?>>> _all(Uri first) async {
    final out = <Map<String, Object?>>[];
    Uri? next = first;
    while (next != null) {
      final r = await _send('GET', next);
      if (r.statusCode != 200) _fail(r);
      final body = jsonDecode(r.body) as Map<String, Object?>;
      out.addAll((body['data']! as List).cast<Map<String, Object?>>());
      final link = (body['links'] as Map?)?['next'];
      next = link is String ? Uri.parse(link) : null;
    }
    return out;
  }

  Uri _api(String path, [Map<String, String>? query]) => Uri.https(host, path, query);

  /// The id of the app's ongoing analytics report request, created if there
  /// is none. Apple starts producing reports a day or two after creation.
  Future<(String id, bool created)> ongoingReportRequest(String appId) async {
    final existing = await _all(_api('/v1/apps/$appId/analyticsReportRequests', {'filter[accessType]': 'ONGOING'}));
    if (existing.isNotEmpty) return (existing.first['id']! as String, false);
    final r = await _send(
      'POST',
      _api('/v1/analyticsReportRequests'),
      json: {
        'data': {
          'type': 'analyticsReportRequests',
          'attributes': {'accessType': 'ONGOING'},
          'relationships': {
            'app': {
              'data': {'type': 'apps', 'id': appId},
            },
          },
        },
      },
    );
    if (r.statusCode != 201) _fail(r);
    return (((jsonDecode(r.body) as Map)['data'] as Map)['id'] as String, true);
  }

  /// Report ids by name for a report request.
  Future<Map<String, String>> reports(String requestId, String category) async {
    final data = await _all(_api('/v1/analyticsReportRequests/$requestId/reports', {'filter[category]': category}));
    return {for (final r in data) ((r['attributes']! as Map)['name'] as String): r['id']! as String};
  }

  /// Daily instances of a report, by processing date.
  Future<Map<String, String>> dailyInstances(String reportId) async {
    final data = await _all(_api('/v1/analyticsReports/$reportId/instances', {'filter[granularity]': 'DAILY'}));
    return {for (final i in data) ((i['attributes']! as Map)['processingDate'] as String): i['id']! as String};
  }

  /// The decompressed text of every segment of a report instance.
  Future<List<String>> segmentTexts(String instanceId) async {
    final segments = await _all(_api('/v1/analyticsReportInstances/$instanceId/segments'));
    return [for (final s in segments) await _download(Uri.parse((s['attributes']! as Map)['url']! as String))];
  }

  /// Segment URLs are pre-signed: no Authorization header.
  Future<String> _download(Uri url) async {
    final r = await client.fetch(http.Request('GET', url));
    if (r.statusCode != 200) throw SourceHttpException(name, r.statusCode);
    return _text(r.bodyBytes);
  }

  /// A daily sales or subscription report, or null when Apple has none for
  /// that day (no sales, or not published yet).
  Future<String?> salesReport({
    required String vendorNumber,
    required String reportType,
    required String version,
    required String day,
  }) async {
    final r = await _send(
      'GET',
      _api('/v1/salesReports', {
        'filter[frequency]': 'DAILY',
        'filter[reportDate]': day,
        'filter[reportSubType]': 'SUMMARY',
        'filter[reportType]': reportType,
        'filter[vendorNumber]': vendorNumber,
        'filter[version]': version,
      }),
      extra: {'accept': 'application/a-gzip'},
    );
    if (r.statusCode == 404) return null;
    if (r.statusCode != 200) _fail(r);
    return _text(r.bodyBytes);
  }

  /// The pages of an app's written reviews, newest first, with the
  /// developer's answers. At most 2,000 reviews.
  Future<List<Map<String, Object?>>> reviewPages(String appId) async {
    final pages = <Map<String, Object?>>[];
    Uri? next = _api('/v1/apps/$appId/customerReviews', {
      'sort': '-createdDate',
      'limit': '200',
      'include': 'response',
    });
    while (next != null && pages.length < 10) {
      final r = await _send('GET', next);
      if (r.statusCode != 200) _fail(r);
      final body = jsonDecode(r.body) as Map<String, Object?>;
      pages.add(body);
      final link = (body['links'] as Map?)?['next'];
      next = link is String ? Uri.parse(link) : null;
    }
    return pages;
  }

  /// Posts [text] as the developer's response to the review [reviewId],
  /// replacing the response it had. The key needs the Admin, App Manager or
  /// Customer Support role.
  Future<void> respondToReview(String reviewId, String text) async {
    final r = await _send(
      'POST',
      _api('/v1/customerReviewResponses'),
      json: {
        'data': {
          'type': 'customerReviewResponses',
          'attributes': {'responseBody': text},
          'relationships': {
            'review': {
              'data': {'type': 'customerReviews', 'id': reviewId},
            },
          },
        },
      },
    );
    if (r.statusCode != 201 && r.statusCode != 200) _fail(r);
  }

  static String _text(List<int> bytes) {
    final isGzip = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
    return utf8.decode(isGzip ? gzip.decode(bytes) : bytes, allowMalformed: true);
  }
}
