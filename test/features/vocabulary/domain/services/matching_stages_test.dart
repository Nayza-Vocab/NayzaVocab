import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/matching_item.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/matching_stages.dart';

WordModel _word(String id, {String? original, String? translation}) {
  return WordModel(
    id: id,
    original: original ?? 'o$id',
    translation: translation ?? 't$id',
  );
}

void main() {
  test('splits words into stages of six', () {
    final words = List.generate(8, (i) => _word('$i'));

    expect(MatchingStages.count(words), 2);
    expect(MatchingStages.build(words, 0), hasLength(12));
    expect(MatchingStages.build(words, 1), hasLength(4));
    expect(MatchingStages.build(words, 2), isEmpty);
    expect(MatchingStages.count([]), 0);
  });

  group('isPairWith', () {
    late List<MatchingItem> tiles;

    MatchingItem tile(String id, {required bool isOriginal}) => tiles
        .singleWhere((t) => t.pairId == id && t.isOriginal == isOriginal);

    setUp(() {
      tiles = MatchingStages.build(
        [
          _word('big', original: 'big', translation: 'katta'),
          _word('large', original: 'large', translation: 'Katta '),
          _word('small', original: 'small', translation: 'kichik'),
        ],
        0,
      );
    });

    test('accepts the same word and an equal translation of another', () {
      final big = tile('big', isOriginal: true);
      expect(big.isPairWith(tile('big', isOriginal: false)), isTrue);
      expect(big.isPairWith(tile('large', isOriginal: false)), isTrue);
      expect(tile('large', isOriginal: false).isPairWith(big), isTrue);
    });

    test('rejects other translations and tiles of one side', () {
      final big = tile('big', isOriginal: true);
      expect(big.isPairWith(tile('small', isOriginal: false)), isFalse);
      expect(big.isPairWith(tile('large', isOriginal: true)), isFalse);
    });
  });
}
