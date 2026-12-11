import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';

/// Arguments passed through `extra` to every quiz route, so that all of them
/// are written and read in one format.
class QuizRouteArgs {
  final QuizMode? mode;
  final QuizDirection direction;

  const QuizRouteArgs({
    this.mode,
    this.direction = QuizDirection.originalToTranslation,
  });

  /// Route of the screen that runs this kind of test.
  String get routeName => switch (mode) {
        QuizMode.flashcard => 'flashcard-quiz',
        QuizMode.matching => 'matching-game',
        QuizMode.choice || QuizMode.input || null => 'quiz',
      };

  /// Falls back to defaults when [extra] is missing or has another type.
  factory QuizRouteArgs.from(Object? extra) {
    return extra is QuizRouteArgs ? extra : const QuizRouteArgs();
  }
}
