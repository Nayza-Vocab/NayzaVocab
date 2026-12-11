import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/core/router/quiz_route_args.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';

void main() {
  group('QuizRouteArgs.from', () {
    test('keeps the passed mode and direction', () {
      const args = QuizRouteArgs(
        mode: QuizMode.flashcard,
        direction: QuizDirection.translationToOriginal,
      );
      final restored = QuizRouteArgs.from(args);

      expect(restored.mode, QuizMode.flashcard);
      expect(restored.direction, QuizDirection.translationToOriginal);
    });

    test('falls back to defaults for missing or foreign data', () {
      for (final extra in <Object?>[null, <String, dynamic>{'mode': 'x'}, 5]) {
        final args = QuizRouteArgs.from(extra);
        expect(args.mode, isNull);
        expect(args.direction, QuizDirection.originalToTranslation);
      }
    });
  });
}
