import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';

/// Tells whether a library unit is already on the device.
class InstalledUnits {
  const InstalledUnits._();

  static bool contains({
    required List<VocabSetModel> sets,
    required List<FolderModel> folders,
    required String unitId,
    required String unitTitle,
    required String bookTitle,
  }) {
    if (sets.any((s) => s.sourceUnitId == unitId)) return true;

    // Sets downloaded before the unit ID was stored can only be recognised by
    // title, and only inside the folder that was created for the same book.
    final bookFolderIds =
        folders.where((f) => f.title == bookTitle).map((f) => f.id).toSet();
    return sets.any(
      (s) =>
          s.sourceUnitId == null &&
          s.title == unitTitle &&
          bookFolderIds.contains(s.folderId),
    );
  }
}
