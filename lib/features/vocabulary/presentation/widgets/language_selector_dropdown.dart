import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class LanguageSelectorDropdown extends StatelessWidget {
  final String selectedLangCode;
  final ValueChanged<String> onChanged;

  const LanguageSelectorDropdown({
    super.key,
    required this.selectedLangCode,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return DropdownButtonFormField<String>(
      // Null for an unsupported code: the field stays empty instead of failing.
      initialValue: LanguageCodes.normalize(selectedLangCode),
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.languageLabel,
        prefixIcon: const Icon(LucideIcons.languages, size: 20, color: AppTheme.electricGold),
      ),
      dropdownColor: AppTheme.surfaceNavy,
      items: [
        DropdownMenuItem(value: 'en-US', child: Text(l10n.englishLang, overflow: TextOverflow.ellipsis)),
        DropdownMenuItem(value: 'ar-SA', child: Text(l10n.arabicLang, overflow: TextOverflow.ellipsis)),
        DropdownMenuItem(value: 'de-DE', child: Text(l10n.germanLang, overflow: TextOverflow.ellipsis)),
        DropdownMenuItem(value: 'ko-KR', child: Text(l10n.koreanLang, overflow: TextOverflow.ellipsis)),
        DropdownMenuItem(value: 'ru-RU', child: Text(l10n.russianLang, overflow: TextOverflow.ellipsis)),
        DropdownMenuItem(value: 'uz-UZ', child: Text(l10n.uzbekLang, overflow: TextOverflow.ellipsis)),
      ],
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }
}
