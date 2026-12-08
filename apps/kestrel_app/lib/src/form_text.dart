/// The keywords in [text], one per line or separated by commas, without
/// repeats.
List<String> splitKeywords(String text) {
  final seen = <String>{};
  return [
    for (final part in text.split(RegExp(r'[\n,]')))
      if (part.trim().replaceAll(RegExp(r'\s+'), ' ') case final k when k.isNotEmpty && seen.add(k.toLowerCase())) k,
  ];
}

/// The App Store id in [text]: the id itself, or a store link.
String appStoreIdFrom(String text) => RegExp(r'/id(\d+)').firstMatch(text)?.group(1) ?? text.trim();

/// The package name in [text]: the name itself, or a Google Play link.
String playPackageFrom(String text) => RegExp(r'[?&]id=([\w.]+)').firstMatch(text)?.group(1) ?? text.trim();

/// A kebab case id for an app named [name].
String appIdFrom(String name) {
  const accents = {
    'a': 'áàâãä', 'e': 'éèêë', 'i': 'íìîï', 'o': 'óòôõö', 'u': 'úùûü', 'c': 'ç', 'n': 'ñ', //
  };
  var s = name.toLowerCase();
  for (final e in accents.entries) {
    s = s.replaceAll(RegExp('[${e.value}]'), e.key);
  }
  return s.replaceAll(RegExp('[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '');
}
