/// Language codes supported for learning words. Data comes in two formats
/// ("ar" from the library, "ar-SA" from the forms), so both map to one here.
class LanguageCodes {
  const LanguageCodes._();

  static const String fallback = 'en-US';

  static const Map<String, String> _locales = {
    'en': 'en-US',
    'ar': 'ar-SA',
    'de': 'de-DE',
    'ko': 'ko-KR',
    'ru': 'ru-RU',
    'uz': 'uz-UZ',
  };

  static final RegExp _arabic = RegExp(r'[\u0600-\u06FF]');
  static final RegExp _hangul = RegExp(r'[\uAC00-\uD7AF\u1100-\u11FF]');
  static final RegExp _cyrillic = RegExp(r'[\u0400-\u04FF]');

  /// Returns the full locale, or null when the language is not supported.
  static String? normalize(String? code) {
    if (code == null) return null;
    return _locales[code.trim().toLowerCase().split(RegExp('[-_]')).first];
  }

  /// Whether words of this language are written from right to left.
  static bool isRtl(String? code) => normalize(code) == 'ar-SA';

  /// Picks the voice for [text]. The script is checked first because library
  /// words saved by older versions are all marked as English.
  static String speechLocale(String? code, String text) {
    if (_arabic.hasMatch(text)) return 'ar-SA';
    if (_hangul.hasMatch(text)) return 'ko-KR';

    final locale = normalize(code) ?? code;
    final isCyrillic = _cyrillic.hasMatch(text);
    if (isCyrillic && (locale == null || locale == 'en-US')) return 'ru-RU';
    return locale ?? fallback;
  }
}
