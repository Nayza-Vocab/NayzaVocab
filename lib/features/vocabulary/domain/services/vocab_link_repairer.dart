import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';

/// Restores broken links left behind by earlier backup imports: words that
/// point to another set (their progress was never saved) and sets that point
/// to a folder which does not exist (they were not visible anywhere).
class VocabLinkRepairer {
  const VocabLinkRepairer._();

  static VocabSetModel repair(VocabSetModel set, Set<String> folderIds) {
    final hasForeignWords = set.words.any((w) => w.setId != set.id);
    final hasLostFolder =
        set.folderId != null && !folderIds.contains(set.folderId);
    if (!hasForeignWords && !hasLostFolder) return set;

    return VocabSetModel(
      id: set.id,
      title: set.title,
      createdAt: set.createdAt,
      folderId: hasLostFolder ? null : set.folderId,
      sourceUnitId: set.sourceUnitId,
      words: hasForeignWords
          ? set.words.map((w) => w.copyWith(setId: set.id)).toList()
          : set.words,
    );
  }
}
