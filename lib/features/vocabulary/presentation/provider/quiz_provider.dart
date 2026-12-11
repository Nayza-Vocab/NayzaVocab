import 'package:flutter/foundation.dart';
import 'package:nayza_vocab/core/services/analytics_service.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';

class QuizProvider with ChangeNotifier {
  /// Everything the user selected before the setup screen.
  final List<WordModel> _preparedWords = [];

  /// Words of the running session, after the word limit was applied.
  final List<WordModel> _sessionWords = [];

  /// Words of the current round: the session or only its mistakes.
  final List<WordModel> _trainingList = [];
  final List<WordModel> _failedQueue = [];
  int _correctCount = 0;
  int _incorrectCount = 0;

  int get preparedCount => _preparedWords.length;
  List<WordModel> get trainingList => _trainingList;
  List<WordModel> get failedQueue => _failedQueue;
  int get correctCount => _correctCount;
  int get incorrectCount => _incorrectCount;

  void prepareSession(List<WordModel> words) {
    _replaceWith(_preparedWords, words);
    applyWordLimit(null);
    AnalyticsService().logQuizStarted(
      mode: 'session',
      wordCount: words.length,
    );
  }

  /// Takes [limit] random words from the prepared ones; null takes them all.
  void applyWordLimit(int? limit) {
    final shuffled = List<WordModel>.of(_preparedWords)..shuffle();
    _replaceWith(_sessionWords, shuffled.take(limit ?? shuffled.length));
    _startRound(_sessionWords);
  }

  void markCorrect() {
    _correctCount++;
    notifyListeners();
  }

  void markIncorrect(WordModel word) {
    _incorrectCount++;
    if (!_failedQueue.any((w) => w.id == word.id)) {
      _failedQueue.add(word);
    }
    notifyListeners();
  }

  void retryFailedWords() => _startRound(_failedQueue);

  void restartFullSession() => _startRound(_sessionWords);

  void _startRound(List<WordModel> words) {
    _replaceWith(_trainingList, words);
    _trainingList.shuffle();
    _failedQueue.clear();
    _correctCount = 0;
    _incorrectCount = 0;
    notifyListeners();
  }

  void _replaceWith(List<WordModel> target, Iterable<WordModel> words) {
    final copy = words.toList();
    target
      ..clear()
      ..addAll(copy);
  }
}
