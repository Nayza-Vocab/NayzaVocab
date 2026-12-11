import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:nayza_vocab/core/error/failures.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:uuid/uuid.dart';

class ImportedBackup {
  final List<VocabSetModel> sets;
  final List<FolderModel> folders;

  const ImportedBackup({required this.sets, required this.folders});
}

/// Turns backup JSON into models with fresh IDs, keeping the links between
/// folders, sets and words intact so nothing existing is overwritten.
class BackupParser {
  const BackupParser._();

  static const String appIdentifier = 'NayzaVocab_Backup';
  static const Uuid _uuid = Uuid();

  /// Throws [ImportFailure] when [content] is not a valid backup.
  static ImportedBackup parse(String content, {required String importedSuffix}) {
    try {
      final decoded = jsonDecode(content);
      if (decoded is! Map<String, dynamic> || decoded['app'] != appIdentifier) {
        throw const ImportFailure('Not a Nayza Vocab backup file');
      }

      final folderIds = <String, String>{}; // Old ID -> new ID
      final folders = [
        for (final json in _mapsOf(decoded['folders']))
          _parseFolder(json, importedSuffix, folderIds),
      ];
      final sets = [
        for (final json in _mapsOf(decoded['sets']))
          _parseSet(json, importedSuffix, folderIds),
      ];
      return ImportedBackup(sets: sets, folders: folders);
    } on ImportFailure {
      rethrow;
    } catch (e, stack) {
      debugPrint('BackupParser: $e\n$stack');
      throw const ImportFailure('The backup file is damaged');
    }
  }

  static List<Map<String, dynamic>> _mapsOf(Object? list) {
    if (list is! List) return const [];
    return list.whereType<Map<String, dynamic>>().toList();
  }

  static FolderModel _parseFolder(
    Map<String, dynamic> json,
    String suffix,
    Map<String, String> folderIds,
  ) {
    final newId = _uuid.v4();
    final oldId = json['id'] as String?;
    if (oldId != null) folderIds[oldId] = newId;

    return FolderModel(
      id: newId,
      title: '${json['title'] as String? ?? ''} $suffix'.trim(),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  static VocabSetModel _parseSet(
    Map<String, dynamic> json,
    String suffix,
    Map<String, String> folderIds,
  ) {
    final source = VocabSetModel.fromMap(json);
    final newSetId = _uuid.v4();

    return VocabSetModel(
      id: newSetId,
      title: '${source.title} $suffix',
      createdAt: DateTime.now(),
      folderId: folderIds[source.folderId],
      sourceUnitId: source.sourceUnitId,
      words: source.words
          .map((w) => w.copyWith(id: _uuid.v4(), setId: newSetId))
          .toList(),
    );
  }
}
