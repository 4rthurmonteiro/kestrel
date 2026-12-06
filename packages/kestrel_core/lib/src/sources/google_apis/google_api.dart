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
}) async {
  final request = http.Request('POST', url)
    ..headers['authorization'] = 'Bearer ${(await tokens.token()).reveal()}'
    ..headers['content-type'] = 'application/json'
    ..body = jsonEncode(body);
  final response = await client.fetch(request);
  if (response.statusCode == 200) return jsonDecode(utf8.decode(response.bodyBytes));
  var message = '';
  try {
    final error = (jsonDecode(response.body) as Map)['error'];
    message = error is Map ? '${error['status'] ?? ''} ${error['message'] ?? ''}'.trim() : '$error';
  } on Object {
    message = response.reasonPhrase ?? '';
  }
  final access = response.statusCode == 401 || response.statusCode == 403;
  throw SourceException(source, 'HTTP ${response.statusCode} $message${access ? '. $hint' : ''}');
}

/// "20261201" to "2026-12-01".
String googleDay(String compact) =>
    compact.length == 8 ? '${compact.substring(0, 4)}-${compact.substring(4, 6)}-${compact.substring(6)}' : compact;

Map<String, int> googleDate(String day) {
  final d = DateTime.parse(day);
  return {'year': d.year, 'month': d.month, 'day': d.day};
}
