class SmartPasteResult {
  final List<MapEntry<String, String>> pairs;

  /// Lines that could not be split into a word and its translation.
  final List<String> skippedLines;

  const SmartPasteResult({required this.pairs, required this.skippedLines});
}

/// Splits pasted text into word / translation pairs, one pair per line.
class SmartPasteParser {
  const SmartPasteParser._();

  static final RegExp _listMarker = RegExp(r'^(?:[•*\-–—]|\d+[.)])\s+');

  /// Tried from the most to the least reliable. Within one pattern the
  /// earliest match in the line wins.
  static final List<RegExp> _strongSeparators = [
    RegExp(r'\t+'),
    RegExp(r'\s[-–—=:]\s|[:;]\s'),
    RegExp(r'[=;–—]|(?<!\d):|:(?!\d)'),
  ];

  static final RegExp _hyphen = RegExp('-');
  static final RegExp _comma = RegExp(',');

  static SmartPasteResult parse(String text) {
    final lines = text
        .split(RegExp(r'\r\n|\r|\n'))
        .where((line) => line.trim().isNotEmpty)
        .toList();
    final separators = [..._strongSeparators, ..._weakSeparatorsFor(lines)];

    final pairs = <MapEntry<String, String>>[];
    final skipped = <String>[];
    for (final line in lines) {
      final pair = _split(line.trim().replaceFirst(_listMarker, ''), separators);
      if (pair == null) {
        skipped.add(line.trim());
      } else {
        pairs.add(pair);
      }
    }
    return SmartPasteResult(pairs: pairs, skippedLines: skipped);
  }

  /// A bare hyphen or comma can be part of a word or of a translation, so the
  /// one found in more lines of the whole text is trusted first.
  static List<RegExp> _weakSeparatorsFor(List<String> lines) {
    final weakLines =
        lines.where((line) => !_strongSeparators.any((s) => s.hasMatch(line)));
    final hyphens = weakLines.where((line) => line.contains(_hyphen)).length;
    final commas = weakLines.where((line) => line.contains(_comma)).length;
    return commas > hyphens ? [_comma, _hyphen] : [_hyphen, _comma];
  }

  static MapEntry<String, String>? _split(String line, List<RegExp> separators) {
    for (final separator in separators) {
      final match = separator.firstMatch(line);
      if (match == null) continue;

      final original = line.substring(0, match.start).trim();
      final translation =
          line.substring(match.end).replaceAll('\t', ' ').trim();
      if (original.isEmpty || translation.isEmpty) return null;
      return MapEntry(original, translation);
    }
    return null;
  }
}
