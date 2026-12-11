import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';

WordModel _word(String id, {String? original, String? translation}) {
  return WordModel(
    id: id,
    original: original ?? 'o$id',
    translation: translation ?? 't$id',
  );
}

void main() {
  late QuizProvider provider;

  setUp(() {
    provider = QuizProvider()
      ..prepareSession(List.generate(15, (i) => _word('$i')));
  });

  test('word limit takes a part of the prepared words', () {
    provider.applyWordLimit(10);
    expect(provider.trainingList, hasLength(10));
    expect(provider.preparedCount, 15);

    provider.applyWordLimit(50);
    expect(provider.trainingList, hasLength(15));
  });

  test('repeating mistakes starts a round with clean counts', () {
    final failed = provider.trainingList.first;
    provider
      ..markCorrect()
      ..markIncorrect(failed)
      ..markIncorrect(failed)
      ..retryFailedWords();

    expect(provider.trainingList.map((w) => w.id), [failed.id]);
    expect(provider.failedQueue, isEmpty);
    expect(provider.correctCount, 0);
    expect(provider.incorrectCount, 0);
  });

  test('repeat all after a round of mistakes brings the session back', () {
    provider.applyWordLimit(10);
    final sessionIds = provider.trainingList.map((w) => w.id).toSet();

    provider
      ..markIncorrect(provider.trainingList.first)
      ..retryFailedWords()
      ..restartFullSession();

    expect(provider.trainingList.map((w) => w.id).toSet(), sessionIds);
  });
}
