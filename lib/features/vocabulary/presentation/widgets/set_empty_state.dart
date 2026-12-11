import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class SetEmptyState extends StatelessWidget {
  final VoidCallback onAddWord;
  final VoidCallback onPaste;

  const SetEmptyState({
    super.key,
    required this.onAddWord,
    required this.onPaste,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            const Icon(LucideIcons.plusCircle, size: 48, color: AppTheme.textDim),
            const SizedBox(height: 16),
            Text(
              l10n.emptySetWarning,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppTheme.textDim),
            ),
            const SizedBox(height: 24),
            NayzaButton(
              text: l10n.addWord,
              icon: LucideIcons.plus,
              onPressed: onAddWord,
            ),
            const SizedBox(height: 12),
            NayzaButton(
              text: l10n.smartPasteTitle,
              icon: LucideIcons.clipboardPaste,
              variant: NayzaButtonVariant.outlined,
              onPressed: onPaste,
            ),
          ],
        ),
      ),
    );
  }
}
