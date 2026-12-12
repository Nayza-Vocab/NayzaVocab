import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';

class LibraryFlagBadge extends StatelessWidget {
  final String? langCode;
  final double size;
  final double fontSize;

  const LibraryFlagBadge({
    super.key,
    required this.langCode,
    this.size = 60,
    this.fontSize = 30,
  });

  static String flagFor(String? code) {
    switch ((code ?? '').toLowerCase()) {
      case 'en':
        return '🇬🇧';
      case 'ru':
        return '🇷🇺';
      case 'ar':
        return '🇸🇦';
      case 'de':
        return '🇩🇪';
      case 'ko':
        return '🇰🇷';
      case 'uz':
        return '🇺🇿';
      default:
        return '📖';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppTheme.darkNavy,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderNavy, width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(
        flagFor(langCode),
        style: TextStyle(fontSize: fontSize),
      ),
    );
  }
}
