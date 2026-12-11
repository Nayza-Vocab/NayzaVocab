import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';

void main() {
  group('LanguageCodes.normalize', () {
    test('maps short and full codes to one format', () {
      expect(LanguageCodes.normalize('en'), 'en-US');
      expect(LanguageCodes.normalize('ar'), 'ar-SA');
      expect(LanguageCodes.normalize('de-DE'), 'de-DE');
      expect(LanguageCodes.normalize('KO_kr'), 'ko-KR');
    });

    test('returns null for unknown codes', () {
      expect(LanguageCodes.normalize(null), isNull);
      expect(LanguageCodes.normalize('tr'), isNull);
    });
  });

  test('LanguageCodes.isRtl is true only for Arabic', () {
    expect(LanguageCodes.isRtl('ar'), isTrue);
    expect(LanguageCodes.isRtl('ar-SA'), isTrue);
    expect(LanguageCodes.isRtl('en-US'), isFalse);
    expect(LanguageCodes.isRtl(null), isFalse);
  });

  group('LanguageCodes.speechLocale', () {
    test('uses the language of the word', () {
      expect(LanguageCodes.speechLocale('de-DE', 'Apfel'), 'de-DE');
      expect(LanguageCodes.speechLocale('uz-UZ', 'olma'), 'uz-UZ');
      expect(LanguageCodes.speechLocale(null, 'apple'), 'en-US');
    });

    test('detects the script of old library words marked as English', () {
      expect(LanguageCodes.speechLocale('en', 'كتاب'), 'ar-SA');
      expect(LanguageCodes.speechLocale('en', '사과'), 'ko-KR');
      expect(LanguageCodes.speechLocale('en', 'яблоко'), 'ru-RU');
    });
  });
}
