import 'package:flutter/foundation.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/installed_units.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/library_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';

/// Downloads units of one library book into the folder named after the book.
class LibraryInstaller {
  final LibraryProvider library;
  final VocabSetProvider vocab;
  final String bookTitle;
  final String? targetLang;

  const LibraryInstaller({
    required this.library,
    required this.vocab,
    required this.bookTitle,
    required this.targetLang,
  });

  bool isInstalled(Map<String, dynamic> unit) {
    return InstalledUnits.contains(
      sets: vocab.vocabSets,
      folders: vocab.folders,
      unitId: unit['id'].toString(),
      unitTitle: unit['title'] as String? ?? '',
      bookTitle: bookTitle,
    );
  }

  /// Returns how many of [units] were actually downloaded and saved.
  Future<int> install(List<Map<String, dynamic>> units) async {
    final downloaded = await Future.wait(
      units.map((u) => library.downloadUnitAsSet(u, targetLang: targetLang)),
    );
    final sets = downloaded.nonNulls.toList();
    if (sets.isEmpty) return 0;

    var saved = 0;
    try {
      final folderId = await _getOrCreateFolder();
      for (final set in sets) {
        await vocab.addSet(set.copyWith(folderId: folderId));
        saved++;
      }
    } catch (e, stack) {
      debugPrint('LibraryInstaller: $e\n$stack');
    }
    return saved;
  }

  Future<String> _getOrCreateFolder() async {
    String? findId() =>
        vocab.folders.where((f) => f.title == bookTitle).firstOrNull?.id;

    final existing = findId();
    if (existing != null) return existing;
    await vocab.createFolder(bookTitle);
    return findId()!;
  }
}
