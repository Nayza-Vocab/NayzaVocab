import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class CreateSetActionBar extends StatelessWidget {
  final int wordCount;
  final bool isSaving;
  final VoidCallback onAddRow;
  final VoidCallback onBulkPaste;
  final VoidCallback onSave;

  const CreateSetActionBar({
    super.key,
    required this.wordCount,
    required this.isSaving,
    required this.onAddRow,
    required this.onBulkPaste,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(LucideIcons.clipboardPaste, color: AppTheme.electricGold),
            onPressed: onBulkPaste,
            tooltip: l10n.smartPasteTitle,
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: NayzaButton(
              text: l10n.addRowButton,
              icon: LucideIcons.plus,
              variant: NayzaButtonVariant.outlined,
              onPressed: onAddRow,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: NayzaButton(
              text: '${l10n.save} ($wordCount)',
              icon: LucideIcons.check,
              isLoading: isSaving,
              onPressed: onSave,
            ),
          ),
        ],
      ),
    );
  }
}
