import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';

/// Returns changed copies of a set; the original is never modified.
class SetWordsEditor {
  const SetWordsEditor._();

  /// Replaces the word with the same ID, or adds it to the end.
  static VocabSetModel save(VocabSetModel set, WordModel word) {
    final words = List<WordModel>.of(set.words);
    final stamped = word.copyWith(setId: set.id);
    final index = words.indexWhere((w) => w.id == word.id);
    if (index == -1) {
      words.add(stamped);
    } else {
      words[index] = stamped;
    }
    return set.copyWith(words: words);
  }

  static VocabSetModel addAll(VocabSetModel set, List<WordModel> words) {
    return set.copyWith(
      words: [
        ...set.words,
        ...words.map((w) => w.copyWith(setId: set.id)),
      ],
    );
  }

  static VocabSetModel remove(VocabSetModel set, String wordId) {
    return set.copyWith(
      words: set.words.where((w) => w.id != wordId).toList(),
    );
  }

  /// Puts a removed word back; [index] is limited to the current length.
  static VocabSetModel insert(VocabSetModel set, int index, WordModel word) {
    final words = List<WordModel>.of(set.words);
    if (words.any((w) => w.id == word.id)) return set;
    words.insert(index.clamp(0, words.length), word);
    return set.copyWith(words: words);
  }
}
