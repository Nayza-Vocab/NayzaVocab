import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/matching_item.dart';

/// Splits the words of a matching game into stages that fit the screen.
class MatchingStages {
  static const int wordsPerStage = 6;

  const MatchingStages._();

  static int count(List<WordModel> words) =>
      (words.length / wordsPerStage).ceil();

  /// Shuffled tiles of one stage; empty when there is no such stage.
  static List<MatchingItem> build(List<WordModel> words, int stageIndex) {
    return words
        .skip(stageIndex * wordsPerStage)
        .take(wordsPerStage)
        .expand(_tilesOf)
        .toList()
      ..shuffle();
  }

  static List<MatchingItem> _tilesOf(WordModel word) {
    return [
      MatchingItem(
        text: word.original,
        partnerText: word.translation,
        pairId: word.id,
        isOriginal: true,
      ),
      MatchingItem(
        text: word.translation,
        partnerText: word.original,
        pairId: word.id,
        isOriginal: false,
      ),
    ];
  }
}
