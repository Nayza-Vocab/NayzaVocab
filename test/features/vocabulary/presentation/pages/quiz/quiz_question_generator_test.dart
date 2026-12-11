import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/quiz_question_generator.dart';

List<WordModel> _words(int count) {
  return List.generate(
    count,
    (i) => WordModel(id: '$i', original: 'word$i', translation: 'soz$i '),
  );
}

List<QuizQuestion> _generate(
  List<WordModel> training, {
  List<WordModel>? all,
  QuizDirection direction = QuizDirection.originalToTranslation,
}) {
  return QuizQuestionGenerator.generate(
    trainingList: training,
    allWords: all ?? training,
    quizMode: QuizMode.choice,
    direction: direction,
    random: Random(7),
  );
}

void main() {
  group('QuizQuestionGenerator', () {
    test('every question has four unique options with the correct one', () {
      for (final question in _generate(_words(20))) {
        expect(question.options, hasLength(4));
        expect(question.options.toSet(), hasLength(4));
        expect(question.options, contains(question.correctAnswer));
      }
    });

    test('wrong options differ between questions', () {
      final used = <String>{
        for (final q in _generate(_words(20)))
          ...q.options.where((o) => o != q.correctAnswer),
      };
      expect(used.length, greaterThan(10));
    });

    test('answers are trimmed', () {
      expect(_generate(_words(4)).first.correctAnswer, 'soz0');
    });

    test('fills missing options from the rest of the library', () {
      final all = _words(10);
      expect(_generate(all.take(1).toList(), all: all).single.options, hasLength(4));
    });

    test('never shows the same answer twice', () {
      final words = [
        WordModel(id: '1', original: 'big', translation: 'katta'),
        WordModel(id: '2', original: 'large', translation: 'Katta '),
        WordModel(id: '3', original: 'small', translation: 'kichik'),
      ];
      for (final question in _generate(words)) {
        expect(question.options, hasLength(2));
      }
    });

    test('reversed direction asks for the original word', () {
      final question = _generate(
        _words(4),
        direction: QuizDirection.translationToOriginal,
      ).first;
      expect(question.displayWord, 'soz0');
      expect(question.correctAnswer, 'word0');
    });
  });
}
