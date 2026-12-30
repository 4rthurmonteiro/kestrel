import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../source.dart';

/// POSTs JSON to a Google API with a bearer token and decodes the answer.
/// Errors keep Google's message and add [hint] for access problems.
Future<Object?> postGoogleJson(
  KestrelHttpClient client,
  AccessTokenProvider tokens,
  Uri url,
  Object body, {
  required String source,
  required String hint,
  Map<String, String> headers = const {},
  Duration? cacheFor,
}) async {
  final request = http.Request('POST', url)
    ..headers.addAll(headers)
    ..headers['authorization'] = 'Bearer ${(await tokens.token()).reveal()}'
    ..headers['content-type'] = 'application/json'
    ..body = jsonEncode(body);
  final response = await client.fetch(request, cacheFor: cacheFor);
  if (response.statusCode == 200) return jsonDecode(utf8.decode(response.bodyBytes));
  throw googleApiError(response, source: source, hint: hint);
}

/// The exception for a failed Google API [response]: Google's message, and
/// [hint] for access problems.
SourceException googleApiError(http.Response response, {required String source, required String hint}) {
  var message = '';
  try {
    final error = (jsonDecode(response.body) as Map)['error'];
    message = error is Map ? '${error['status'] ?? ''} ${error['message'] ?? ''}'.trim() : '$error';
    // Google Ads puts the useful part in details[].errors[].message.
    final details = error is Map ? error['details'] : null;
    if (details is List) {
      final inner = [
        for (final d in details)
          if (d is Map && d['errors'] is List)
            for (final e in d['errors'] as List)
              if (e is Map && e['message'] is String) e['message'] as String,
      ];
      if (inner.isNotEmpty) message = '$message: ${inner.join('; ')}';
    }
  } on Object {
    message = response.reasonPhrase ?? '';
  }
  final access = response.statusCode == 401 || response.statusCode == 403;
  return SourceException(source, 'HTTP ${response.statusCode} $message${access ? '. $hint' : ''}');
}

/// "20261201" to "2026-12-01".
String googleDay(String compact) =>
    compact.length == 8 ? '${compact.substring(0, 4)}-${compact.substring(4, 6)}-${compact.substring(6)}' : compact;

Map<String, int> googleDate(String day) {
  final d = DateTime.parse(day);
  return {'year': d.year, 'month': d.month, 'day': d.day};
}
