import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/settings/presentation/provider/settings_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class OnboardingLanguageBar extends StatelessWidget {
  const OnboardingLanguageBar({super.key});

  static const _languages = [
    (code: 'uz', label: "O'zbekcha"),
    (code: 'en', label: 'English'),
    (code: 'ru', label: 'Русский'),
    (code: 'ar', label: 'العربية'),
    (code: 'de', label: 'Deutsch'),
    (code: 'ko', label: '한국어'),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = context.watch<SettingsProvider>();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          l10n.chooseLanguage,
          style: const TextStyle(
            color: AppTheme.textDim,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: _languages.map((lang) {
            final isSelected = settings.languageCode == lang.code;
            return ChoiceChip(
              label: Text(lang.label),
              selected: isSelected,
              onSelected: (_) => settings.setLanguage(lang.code),
              selectedColor: AppTheme.electricGold.withValues(alpha: 0.2),
              backgroundColor: AppTheme.surfaceNavy,
              side: BorderSide(
                color: isSelected ? AppTheme.electricGold : AppTheme.borderNavy,
              ),
              labelStyle: TextStyle(
                color: isSelected ? AppTheme.electricGold : AppTheme.textMain,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
