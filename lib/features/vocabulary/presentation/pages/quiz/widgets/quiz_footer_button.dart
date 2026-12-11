import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// "I don't know" before the answer, "Continue" after a wrong one. The height
/// never changes, so the question above does not jump.
class QuizFooterButton extends StatelessWidget {
  static const double _height = 54;

  final QuizAnswerState state;
  final VoidCallback onDontKnow;
  final VoidCallback onContinue;

  const QuizFooterButton({
    super.key,
    required this.state,
    required this.onDontKnow,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return switch (state) {
      QuizAnswerState.waiting => NayzaButton(
          text: l10n.dontKnowWord,
          height: _height,
          variant: NayzaButtonVariant.outlined,
          color: AppTheme.textDim,
          onPressed: onDontKnow,
        ),
      QuizAnswerState.wrong => NayzaButton(
          text: l10n.continueLabel,
          icon: LucideIcons.arrowRight,
          height: _height,
          onPressed: onContinue,
        ),
      QuizAnswerState.correct => const SizedBox(height: _height),
    };
  }
}
