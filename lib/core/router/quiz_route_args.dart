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

  /// Falls back to defaults when [extra] is missing or has another type.
  factory QuizRouteArgs.from(Object? extra) {
    return extra is QuizRouteArgs ? extra : const QuizRouteArgs();
  }
}
