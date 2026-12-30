import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../auth/access_tokens.dart';
import '../../http/kestrel_http_client.dart';
import '../source.dart';

/// Replies to Google Play reviews with the Google Play Developer API. The
/// reports bucket is read only, so this uses its own scope: the service
/// account needs the "Reply to reviews" permission in Play Console, and the
/// Google Play Android Developer API turned on in its Cloud project.
class GooglePlayReviewReplies {
  GooglePlayReviewReplies({required this.client, required this.tokens});

  static const scope = 'https://www.googleapis.com/auth/androidpublisher';
  static const host = 'androidpublisher.googleapis.com';
  static const name = 'Google Play Developer API';

  final KestrelHttpClient client;
  final AccessTokenProvider tokens;

  /// Sets [text] as the reply to the review [reviewId] of [package],
  /// replacing the reply it had.
  Future<void> reply(String package, String reviewId, String text) async {
    final url = Uri(
      scheme: 'https',
      host: host,
      pathSegments: ['androidpublisher', 'v3', 'applications', package, 'reviews', '$reviewId:reply'],
    );
    final request = http.Request('POST', url)
      ..headers['authorization'] = 'Bearer ${(await tokens.token()).reveal()}'
      ..headers['content-type'] = 'application/json'
      ..body = jsonEncode({'replyText': text});
    final r = await client.fetch(request);
    if (r.statusCode == 200) return;
    var detail = '';
    try {
      detail = '${((jsonDecode(r.body) as Map)['error'] as Map)['message']}';
    } on Object {
      detail = r.reasonPhrase ?? '';
    }
    // Google names the API to turn on itself; the hint would repeat it.
    final apiDisabled = detail.contains('androidpublisher.googleapis.com');
    final hint = switch (r.statusCode) {
      _ when apiDisabled => '',
      401 || 403 =>
        ' Give the service account the "Reply to reviews" permission in Play Console, Users and permissions, '
            'and turn on the Google Play Android Developer API in its Google Cloud project.',
      404 => ' Google Play does not know this review.',
      400 => ' The reply may be too long: Google Play takes about 350 characters.',
      _ => '',
    };
    final sentence = RegExp(r'[.!?]$').hasMatch(detail.trim()) ? detail.trim() : '${detail.trim()}.';
    throw SourceException(name, 'HTTP ${r.statusCode} $sentence$hint');
  }
}
