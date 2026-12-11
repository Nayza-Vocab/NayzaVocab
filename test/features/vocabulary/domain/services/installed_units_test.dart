import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/installed_units.dart';

VocabSetModel _set({String? folderId, String? sourceUnitId}) {
  return VocabSetModel(
    id: 'set',
    title: '1-dars',
    words: [],
    createdAt: DateTime(2026),
    folderId: folderId,
    sourceUnitId: sourceUnitId,
  );
}

bool _isInstalled(VocabSetModel set, {required String unitId, required String book}) {
  return InstalledUnits.contains(
    sets: [set],
    folders: [
      FolderModel(id: 'a', title: 'Book A', createdAt: DateTime(2026)),
      FolderModel(id: 'b', title: 'Book B', createdAt: DateTime(2026)),
    ],
    unitId: unitId,
    unitTitle: '1-dars',
    bookTitle: book,
  );
}

void main() {
  group('InstalledUnits', () {
    test('same title in another book is not installed', () {
      final set = _set(folderId: 'a', sourceUnitId: 'unit-a');

      expect(_isInstalled(set, unitId: 'unit-a', book: 'Book A'), isTrue);
      expect(_isInstalled(set, unitId: 'unit-b', book: 'Book B'), isFalse);
    });

    test('recognises old sets by title inside the folder of the book', () {
      final set = _set(folderId: 'a');

      expect(_isInstalled(set, unitId: 'unit-a', book: 'Book A'), isTrue);
      expect(_isInstalled(set, unitId: 'unit-b', book: 'Book B'), isFalse);
    });
  });
}
