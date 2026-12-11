import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/set_words_editor.dart';

WordModel _word(String id, {String? original, String? translation}) {
  return WordModel(
    id: id,
    original: original ?? 'o$id',
    translation: translation ?? 't$id',
  );
}

void main() {
  late VocabSetModel set;
  List<String> idsOf(VocabSetModel set) => set.words.map((w) => w.id).toList();

  setUp(() {
    set = VocabSetModel(
      id: 's',
      title: 'S',
      words: [_word('1'), _word('2'), _word('3')],
      createdAt: DateTime(2026),
      folderId: 'f',
    );
  });

  test('save replaces a word or adds a new one', () {
    final edited = SetWordsEditor.save(set, _word('2', original: 'new'));
    expect(idsOf(edited), ['1', '2', '3']);
    expect(edited.words[1].original, 'new');

    final extended = SetWordsEditor.save(set, _word('4'));
    expect(idsOf(extended), ['1', '2', '3', '4']);
    expect(extended.words.last.setId, 's');
  });

  test('addAll links pasted words to the set', () {
    final result = SetWordsEditor.addAll(set, [_word('4'), _word('5')]);
    expect(idsOf(result), ['1', '2', '3', '4', '5']);
    expect(result.words.last.setId, 's');
  });

  test('remove followed by insert restores the order', () {
    final removed = SetWordsEditor.remove(set, '2');
    expect(idsOf(removed), ['1', '3']);
    expect(idsOf(set), ['1', '2', '3']);

    final restored = SetWordsEditor.insert(removed, 1, set.words[1]);
    expect(idsOf(restored), ['1', '2', '3']);
  });

  test('insert limits the index and never duplicates a word', () {
    expect(idsOf(SetWordsEditor.insert(set, 99, _word('4'))).last, '4');
    expect(idsOf(SetWordsEditor.insert(set, 0, _word('1'))), ['1', '2', '3']);
  });

  test('copyWith can take the set out of its folder', () {
    expect(set.copyWith(title: 'T').folderId, 'f');
    expect(set.copyWith(clearFolder: true).folderId, isNull);
  });
}
