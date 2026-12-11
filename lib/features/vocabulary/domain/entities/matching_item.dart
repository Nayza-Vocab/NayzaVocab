import 'package:nayza_vocab/core/utils/answer_matcher.dart';

class MatchingItem {
  final String text;

  /// Text of the other half of the same word.
  final String partnerText;
  final String pairId;
  final bool isOriginal;
  bool isMatched;
  bool isSelected;

  MatchingItem({
    required this.text,
    required this.partnerText,
    required this.pairId,
    required this.isOriginal,
    this.isMatched = false,
    this.isSelected = false,
  });

  /// Two words may share a translation. Their tiles look the same, so either
  /// of them is a right answer.
  bool isPairWith(MatchingItem other) {
    if (isOriginal == other.isOriginal) return false;
    return pairId == other.pairId ||
        AnswerMatcher.matches(partnerText, other.text) ||
        AnswerMatcher.matches(other.partnerText, text);
  }
}
