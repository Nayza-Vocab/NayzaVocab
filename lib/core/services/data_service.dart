import 'export_helper/export_helper.dart'
    if (dart.library.html) 'export_helper/web_export_helper.dart'
    if (dart.library.io) 'export_helper/mobile_export_helper.dart';

import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:file_picker/file_picker.dart' as fp;
import 'package:nayza_vocab/core/error/failures.dart';
import 'package:nayza_vocab/core/services/backup_parser.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'dart:io' show File;

class DataService {
  static const int _currentVersion = 1;

  /// Exports the provided sets and optional folders as JSON.
  static Future<bool> exportSets(List<VocabSetModel> sets, {List<dynamic>? folders}) async {
    try {
      final exportData = {
        'app': BackupParser.appIdentifier,
        'version': _currentVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'sets': sets.map((s) => s.toMap()).toList(),
        'folders': folders, // Optional: folders mapping
      };

      final jsonString = jsonEncode(exportData);
      final fileName = 'nayza_backup_${DateTime.now().millisecondsSinceEpoch}.json';

      final helper = getExportHelper();
      final result = await helper.downloadJson(jsonString, fileName);

      debugPrint('DataService: Export completed (shared=$result).');
      return result;
    } catch (e) {
      debugPrint('DataService: Export Error: $e');
      rethrow;
    }
  }

  /// Shares a single set using the standard JSON backup format.
  static Future<void> shareSingleSet(VocabSetModel set, {required String subject, required String message}) async {
    try {
      final exportData = {
        'app': BackupParser.appIdentifier,
        'version': _currentVersion,
        'exportedAt': DateTime.now().toIso8601String(),
        'sets': [set.toMap()], // Wrapped as a single-set backup
      };

      final String jsonString = jsonEncode(exportData);
      
      final safeTitle = set.title.replaceAll(RegExp(r'[^a-zA-Z0-9_\-]'), '_');
      final fileName = 'nayza_$safeTitle.json';

      final helper = getExportHelper();
      await helper.shareFile(jsonString, fileName, subject, message);

      debugPrint('DataService: Single set shared successfully as JSON.');
    } catch (e) {
      debugPrint('DataService: Share Single Set Error: $e');
      rethrow;
    }
  }

  /// Opens a file picker and parses a JSON backup file.
  /// Returns null when the user cancels; throws [ImportFailure] for bad files.
  static Future<ImportedBackup?> importData({required String importedSuffix}) async {
    final result = await fp.FilePicker.platform.pickFiles(
      type: fp.FileType.custom,
      allowedExtensions: ['json'],
      withData: kIsWeb,
    );
    if (result == null || result.files.isEmpty) return null;

    final content = await _readContent(result.files.first);
    return BackupParser.parse(content, importedSuffix: importedSuffix);
  }

  static Future<String> _readContent(fp.PlatformFile file) async {
    try {
      if (!kIsWeb) return await File(file.path!).readAsString();
      return utf8.decode(file.bytes!);
    } catch (e, stack) {
      debugPrint('DataService: Import read error: $e\n$stack');
      throw const ImportFailure('The backup file could not be read');
    }
  }
}
