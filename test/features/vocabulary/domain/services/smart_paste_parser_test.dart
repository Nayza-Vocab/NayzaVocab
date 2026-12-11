import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/smart_paste_parser.dart';

void _expectPair(String line, String original, String translation) {
  final result = SmartPasteParser.parse(line);
  expect(result.pairs, hasLength(1), reason: line);
  expect(result.pairs.single.key, original, reason: line);
  expect(result.pairs.single.value, translation, reason: line);
}

void main() {
  group('SmartPasteParser', () {
    test('splits by the usual separators', () {
      _expectPair('apple - olma', 'apple', 'olma');
      _expectPair('apple-olma', 'apple', 'olma');
      _expectPair('apple – olma', 'apple', 'olma');
      _expectPair('apple=olma', 'apple', 'olma');
      _expectPair('apple: olma', 'apple', 'olma');
      _expectPair('apple;olma', 'apple', 'olma');
      _expectPair('apple, olma', 'apple', 'olma');
      _expectPair('apple\tolma', 'apple', 'olma');
    });

    test('keeps hyphens and times inside words', () {
      _expectPair('well-known: mashhur', 'well-known', 'mashhur');
      _expectPair('T-shirt: futbolka', 'T-shirt', 'futbolka');
      _expectPair('e-mail = elektron pochta', 'e-mail', 'elektron pochta');
      _expectPair('12:30 - vaqt', '12:30', 'vaqt');
      _expectPair('12:30=vaqt', '12:30', 'vaqt');
    });

    test('keeps several translations together', () {
      _expectPair('apple - olma, olmacha', 'apple', 'olma, olmacha');
      _expectPair('apple: olma; meva', 'apple', 'olma; meva');
    });

    test('removes list numbers and bullets', () {
      _expectPair('1. apple - olma', 'apple', 'olma');
      _expectPair('2) apple = olma', 'apple', 'olma');
      _expectPair('• apple - olma', 'apple', 'olma');
    });

    test('chooses between comma and hyphen by the whole text', () {
      final result = SmartPasteParser.parse(
        'apple, olma\nwell-known, mashhur\nbook, kitob',
      );
      expect(result.pairs[1].key, 'well-known');
      expect(result.pairs[1].value, 'mashhur');
    });

    test('reports lines it could not split and ignores empty ones', () {
      final result = SmartPasteParser.parse('apple - olma\r\n\r\nbook kitob\npen -');
      expect(result.pairs, hasLength(1));
      expect(result.skippedLines, ['book kitob', 'pen -']);
    });
  });
}
