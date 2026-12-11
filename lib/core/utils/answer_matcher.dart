/// Compares quiz answers while ignoring differences the learner cannot see:
/// surrounding or repeated spaces, letter case and apostrophe variants
/// (Uzbek keyboards produce several characters for o' and g').
class AnswerMatcher {
  const AnswerMatcher._();

  static final RegExp _apostrophes = RegExp('[‘’ʻʼ`´]');
  static final RegExp _separators = RegExp('[,;،]');
  static final RegExp _spaces = RegExp(r'\s+');

  static String normalize(String text) {
    return text
        .trim()
        .replaceAll(_apostrophes, "'")
        .replaceAll(_spaces, ' ')
        .toLowerCase();
  }

  static bool matches(String answer, String expected) {
    return normalize(answer) == normalize(expected);
  }

  /// Accepts one or several of the meanings listed in [expected]:
  /// for "kitob, daftar" both "kitob" and "daftar, kitob" are right.
  static bool matchesAny(String answer, String expected) {
    if (normalize(answer).isEmpty) return false;
    if (matches(answer, expected)) return true;

    final given = _meanings(answer);
    return given.isNotEmpty && _meanings(expected).containsAll(given);
  }

  static Set<String> _meanings(String text) {
    return text
        .split(_separators)
        .map(normalize)
        .where((meaning) => meaning.isNotEmpty)
        .toSet();
  }
}
