import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:meta/meta.dart';
import 'package:xml/xml.dart';

import '../http/kestrel_http_client.dart';
import '../sources/source.dart';

/// A page listed in a sitemap.
@immutable
class SitemapPage {
  const SitemapPage(this.url, {this.lastModified});

  final String url;
  final DateTime? lastModified;
}

/// What happened when a sitemap was sent to Google.
@immutable
class SitemapSubmission {
  const SitemapSubmission({required this.sitemap, required this.pages, required this.submitted});

  final Uri sitemap;
  final int pages;

  /// False when nothing changed since the last time, so nothing was sent.
  final bool submitted;
}

/// Reads the pages of a sitemap, following sitemap indexes.
class SitemapReader {
  SitemapReader(this.client);

  static const _source = 'Sitemap';

  final KestrelHttpClient client;

  /// Every page once, in order. Throws [SourceException] when the sitemap
  /// cannot be read or lists no page.
  Future<List<SitemapPage>> read(Uri sitemap) async {
    final pages = <String, SitemapPage>{};
    final seen = <Uri>{};
    final pending = [sitemap];
    while (pending.isNotEmpty) {
      final url = pending.removeAt(0);
      if (!seen.add(url)) continue;
      final root = await _root(url);
      switch (root.name.local) {
        case 'sitemapindex':
          for (final e in root.childElements.where((e) => e.name.local == 'sitemap')) {
            final loc = _text(e, 'loc');
            if (loc != null) pending.add(url.resolve(loc));
          }
        case 'urlset':
          for (final e in root.childElements.where((e) => e.name.local == 'url')) {
            final loc = _text(e, 'loc');
            if (loc == null) continue;
            pages[loc] = SitemapPage(loc, lastModified: DateTime.tryParse(_text(e, 'lastmod') ?? ''));
          }
        default:
          throw SourceException(_source, '$url is not a sitemap: it starts with <${root.name.local}>.');
      }
    }
    if (pages.isEmpty) throw SourceException(_source, '$sitemap lists no page.');
    return pages.values.toList();
  }

  Future<XmlElement> _root(Uri url) async {
    final response = await client.getCached(url);
    if (response.statusCode != 200) throw SourceException(_source, 'HTTP ${response.statusCode} for $url');
    final body = response.bodyBytes;
    final zipped = body.length > 1 && body[0] == 0x1f && body[1] == 0x8b;
    try {
      return XmlDocument.parse(utf8.decode(zipped ? gzip.decode(body) : body)).rootElement;
    } on Exception {
      throw SourceException(_source, '$url is not valid XML.');
    }
  }

  static String? _text(XmlElement parent, String name) {
    for (final e in parent.childElements) {
      if (e.name.local == name) return e.innerText.trim();
    }
    return null;
  }
}

/// Changes when a page is added, removed or gets a new date.
String sitemapHash(List<SitemapPage> pages) {
  final lines = [for (final p in pages) '${p.url} ${p.lastModified?.toUtc().toIso8601String() ?? ''}']..sort();
  return sha256.convert(utf8.encode(lines.join('\n'))).toString();
}
