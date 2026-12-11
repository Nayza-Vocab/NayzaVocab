import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_setup.dart';

void main() {
  test('restores saved values', () {
    final setup = QuizSetup.fromStored(
      mode: 'input',
      direction: 'random',
      wordLimit: 20,
    );
    expect(setup.mode, QuizMode.input);
    expect(setup.direction, QuizDirection.random);
    expect(setup.wordLimit, 20);
  });

  test('falls back to defaults for missing or unknown values', () {
    for (final setup in [
      QuizSetup.fromStored(),
      QuizSetup.fromStored(mode: 'old', direction: '?', wordLimit: 0),
    ]) {
      expect(setup.mode, QuizMode.choice);
      expect(setup.direction, QuizDirection.originalToTranslation);
      expect(setup.wordLimit, isNull);
    }
  });
}
