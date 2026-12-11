import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nayza_vocab/core/error/failures.dart';
import 'package:nayza_vocab/core/services/backup_parser.dart';

String _backup() {
  return jsonEncode({
    'app': BackupParser.appIdentifier,
    'version': 1,
    'folders': [
      {'id': 'f1', 'title': 'Folder', 'createdAt': '2026-01-01T00:00:00.000'},
    ],
    'sets': [
      {
        'id': 's1',
        'title': 'Set',
        'folderId': 'f1',
        'sourceUnitId': 'u1',
        'createdAt': '2026-01-01T00:00:00.000',
        'words': [
          {
            'id': 'w1',
            'original': 'apple',
            'translation': 'olma',
            'correctAnswersCount': 2,
            'setId': 's1',
          },
        ],
      },
      {'id': 's2', 'title': 'Orphan', 'folderId': 'missing', 'words': <Object>[]},
    ],
  });
}

void main() {
  group('BackupParser', () {
    test('links sets to the folder that gets saved', () {
      final backup = BackupParser.parse(_backup(), importedSuffix: '(new)');
      final folder = backup.folders.single;

      expect(folder.id, isNot('f1'));
      expect(folder.title, 'Folder (new)');
      expect(backup.sets.first.folderId, folder.id);
      expect(backup.sets.first.title, 'Set (new)');
    });

    test('links words to the new set and keeps their progress', () {
      final set =
          BackupParser.parse(_backup(), importedSuffix: '(new)').sets.first;

      expect(set.id, isNot('s1'));
      expect(set.sourceUnitId, 'u1');
      expect(set.words.single.setId, set.id);
      expect(set.words.single.id, isNot('w1'));
      expect(set.words.single.correctAnswersCount, 2);
    });

    test('drops a folder link that is not in the backup', () {
      final backup = BackupParser.parse(_backup(), importedSuffix: '(new)');
      expect(backup.sets.last.folderId, isNull);
    });

    test('throws ImportFailure for foreign or damaged files', () {
      for (final content in ['', 'not json', '[]', '{"app":"Other"}']) {
        expect(
          () => BackupParser.parse(content, importedSuffix: ''),
          throwsA(isA<ImportFailure>()),
          reason: content,
        );
      }
    });
  });
}
