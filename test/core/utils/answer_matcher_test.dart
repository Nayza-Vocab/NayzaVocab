import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/core/utils/answer_matcher.dart';

void main() {
  group('AnswerMatcher', () {
    test('ignores spaces and letter case', () {
      expect(AnswerMatcher.matches('  Olma ', 'olma'), isTrue);
      expect(AnswerMatcher.matches('olma', 'olma '), isTrue);
      expect(AnswerMatcher.matches('yaxshi  kun', 'yaxshi kun'), isTrue);
    });

    test('treats apostrophe variants as the same character', () {
      for (final variant in ['o‘qish', 'o’qish', 'oʻqish', 'oʼqish', 'o`qish']) {
        expect(AnswerMatcher.matches(variant, "o'qish"), isTrue, reason: variant);
      }
    });

    test('rejects different words', () {
      expect(AnswerMatcher.matches('olma', 'nok'), isFalse);
      expect(AnswerMatcher.matches('', 'olma'), isFalse);
    });
  });
}
