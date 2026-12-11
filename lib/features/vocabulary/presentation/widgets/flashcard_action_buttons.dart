import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_widgets.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// Offers to show the answer first; rating is possible only after that.
class FlashcardActionButtons extends StatelessWidget {
  final bool isAnswerShown;
  final VoidCallback onShowAnswer;
  final ValueChanged<bool> onMastery;

  const FlashcardActionButtons({
    super.key,
    required this.isAnswerShown,
    required this.onShowAnswer,
    required this.onMastery,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (!isAnswerShown) {
      return NayzaButton(
        text: l10n.showAnswer,
        icon: LucideIcons.eye,
        variant: NayzaButtonVariant.outlined,
        onPressed: onShowAnswer,
      );
    }

    return Row(
      children: [
        Expanded(
          child: NayzaButton(
            text: l10n.dontKnowWord,
            icon: LucideIcons.xCircle,
            variant: NayzaButtonVariant.outlined,
            color: AppTheme.error,
            onPressed: () => onMastery(false),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: NayzaButton(
            text: l10n.knowWord,
            icon: LucideIcons.checkCircle,
            color: AppTheme.success,
            onPressed: () => onMastery(true),
          ),
        ),
      ],
    );
  }
}
