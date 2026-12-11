import 'dart:math' as math;
import 'package:nayza_vocab/core/utils/answer_matcher.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';

class QuizQuestionGenerator {
  static const int _optionCount = 4;

  /// [random] is injectable so that tests can be deterministic.
  static List<QuizQuestion> generate({
    required List<WordModel> trainingList,
    required List<WordModel> allWords,
    required QuizMode quizMode,
    required QuizDirection direction,
    math.Random? random,
  }) {
    final rng = random ?? math.Random();

    return trainingList.map((word) {
      final isReversed = switch (direction) {
        QuizDirection.random => rng.nextBool(),
        QuizDirection.translationToOriginal => true,
        QuizDirection.originalToTranslation => false,
      };
      final correctAnswer = _answerOf(word, isReversed);

      return QuizQuestion(
        word: word,
        displayWord: _answerOf(word, !isReversed),
        correctAnswer: correctAnswer,
        displayLangCode: isReversed ? 'uz-UZ' : (word.langCode ?? 'en-US'),
        options: quizMode == QuizMode.choice
            ? _buildOptions(
                correctAnswer: correctAnswer,
                isReversed: isReversed,
                pools: [trainingList, allWords],
                rng: rng,
              )
            : const [],
        isReversed: isReversed,
      );
    }).toList();
  }

  static String _answerOf(WordModel word, bool isReversed) {
    return (isReversed ? word.original : word.translation).trim();
  }

  /// Picks distractors at random for every question. Words from the current
  /// session are preferred; the rest of the library only fills the gaps.
  static List<String> _buildOptions({
    required String correctAnswer,
    required bool isReversed,
    required List<List<WordModel>> pools,
    required math.Random rng,
  }) {
    final options = <String>[correctAnswer];
    final used = <String>{AnswerMatcher.normalize(correctAnswer)};

    for (final pool in pools) {
      if (options.length >= _optionCount) break;

      for (final word in [...pool]..shuffle(rng)) {
        if (options.length >= _optionCount) break;
        final candidate = _answerOf(word, isReversed);
        if (candidate.isEmpty) continue;
        if (used.add(AnswerMatcher.normalize(candidate))) {
          options.add(candidate);
        }
      }
    }

    return options..shuffle(rng);
  }
}
