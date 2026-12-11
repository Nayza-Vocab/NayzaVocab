import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';

/// What the user chose before starting a test.
class QuizSetup {
  static const List<int> wordLimits = [10, 20, 50];

  final QuizMode mode;
  final QuizDirection direction;

  /// Null means all selected words.
  final int? wordLimit;

  const QuizSetup({
    this.mode = QuizMode.choice,
    this.direction = QuizDirection.originalToTranslation,
    this.wordLimit,
  });

  /// Restores saved values; unknown ones fall back to the defaults.
  factory QuizSetup.fromStored({String? mode, String? direction, int? wordLimit}) {
    return QuizSetup(
      mode: QuizMode.values.asNameMap()[mode] ?? QuizMode.choice,
      direction: QuizDirection.values.asNameMap()[direction] ??
          QuizDirection.originalToTranslation,
      wordLimit: wordLimits.contains(wordLimit) ? wordLimit : null,
    );
  }
}
