import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/vocab_link_repairer.dart';

VocabSetModel _set({required String wordSetId, String? folderId}) {
  return VocabSetModel(
    id: 's1',
    title: 'Set',
    createdAt: DateTime(2026),
    folderId: folderId,
    words: [
      WordModel(id: 'w', original: 'a', translation: 'b', setId: wordSetId),
    ],
  );
}

void main() {
  group('VocabLinkRepairer', () {
    test('returns the same object when nothing is broken', () {
      final set = _set(wordSetId: 's1', folderId: 'f1');
      expect(VocabLinkRepairer.repair(set, {'f1'}), same(set));
    });

    test('points words back to their own set', () {
      final repaired = VocabLinkRepairer.repair(_set(wordSetId: 'old'), {});
      expect(repaired.words.single.setId, 's1');
    });

    test('moves a set out of a folder that does not exist', () {
      final set = _set(wordSetId: 's1', folderId: 'gone');
      expect(VocabLinkRepairer.repair(set, {'f1'}).folderId, isNull);
    });
  });
}
