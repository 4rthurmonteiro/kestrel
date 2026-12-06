import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// A plain HTTP client that honors `HTTPS_PROXY`, `HTTP_PROXY` and
/// `NO_PROXY`, so Kestrel works behind a corporate proxy.
///
/// Dart ignores those variables unless told to use them.
http.Client systemHttpClient({Map<String, String>? environment}) {
  final env = environment ?? Platform.environment;
  final io = HttpClient()
    ..findProxy = (uri) => HttpClient.findProxyFromEnvironment(
      uri,
      environment: {
        for (final key in const ['http_proxy', 'https_proxy', 'no_proxy'])
          if ((env[key] ?? env[key.toUpperCase()]) != null) key: (env[key] ?? env[key.toUpperCase()])!,
      },
    );
  return IOClient(io);
}
