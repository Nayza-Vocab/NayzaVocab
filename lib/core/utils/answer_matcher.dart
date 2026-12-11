/// Compares quiz answers while ignoring differences the learner cannot see:
/// surrounding or repeated spaces, letter case and apostrophe variants
/// (Uzbek keyboards produce several characters for o' and g').
class AnswerMatcher {
  const AnswerMatcher._();

  static final RegExp _apostrophes = RegExp('[‘’ʻʼ`´]');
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
}
