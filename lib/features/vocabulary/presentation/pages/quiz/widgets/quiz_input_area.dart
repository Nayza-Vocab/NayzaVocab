import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class QuizInputArea extends StatelessWidget {
  final QuizQuestion question;
  final TextEditingController controller;
  final bool isAnswered;
  final bool isCorrect;
  final ValueChanged<String> onSubmit;

  const QuizInputArea({
    super.key,
    required this.question,
    required this.controller,
    required this.isAnswered,
    required this.isCorrect,
    required this.onSubmit,
  });

  void _submit() {
    if (controller.text.trim().isEmpty) return;
    onSubmit(controller.text);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      children: [
        TextField(
          controller: controller,
          autofocus: true,
          enabled: !isAnswered,
          decoration: InputDecoration(
            hintText: l10n.typeTranslationHint,
            filled: true,
            fillColor: AppTheme.surfaceNavy,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
            suffixIcon: isAnswered
                ? Icon(
                    isCorrect ? LucideIcons.checkCircle : LucideIcons.xCircle,
                    color: isCorrect ? AppTheme.success : AppTheme.error,
                  )
                : null,
          ),
          // Keeps the keyboard open when the field is still empty.
          onEditingComplete: _submit,
        ),
        const SizedBox(height: 16),
        if (isAnswered)
          Text(
            l10n.correctAnswerLabel(question.correctAnswer),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppTheme.success,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          )
        else
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: controller,
            builder: (context, value, _) => NayzaButton(
              text: l10n.submitAnswer,
              onPressed: value.text.trim().isEmpty ? null : _submit,
            ),
          ),
      ],
    );
  }
}
