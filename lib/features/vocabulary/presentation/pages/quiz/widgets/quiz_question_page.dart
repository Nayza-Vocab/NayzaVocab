import 'package:flutter/material.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_choice_grid.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_input_area.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_prompt_card.dart';

class QuizQuestionPage extends StatelessWidget {
  final QuizQuestion question;
  final QuizMode quizMode;
  final TextEditingController controller;
  final bool isAnswered;
  final bool isCorrect;
  final String? selectedAnswer;
  final ValueChanged<String> onAnswer;

  const QuizQuestionPage({
    super.key,
    required this.question,
    required this.quizMode,
    required this.controller,
    required this.isAnswered,
    required this.isCorrect,
    required this.selectedAnswer,
    required this.onAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final canPlayAudio =
        !question.isReversed && !question.displayLangCode.startsWith('uz');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Expanded(
            flex: 3,
            child: QuizPromptCard(
              question: question,
              canPlayAudio: canPlayAudio,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(flex: 5, child: _buildAnswerArea()),
        ],
      ),
    );
  }

  Widget _buildAnswerArea() {
    if (quizMode == QuizMode.choice) {
      return QuizChoiceGrid(
        question: question,
        isAnswered: isAnswered,
        selectedAnswer: selectedAnswer,
        onSelectAnswer: onAnswer,
      );
    }
    return SingleChildScrollView(
      child: QuizInputArea(
        question: question,
        controller: controller,
        isAnswered: isAnswered,
        isCorrect: isCorrect,
        onSubmit: onAnswer,
      ),
    );
  }
}
