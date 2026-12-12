import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/folder_card.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/vocab_set_card.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class DashboardSearchResults extends StatelessWidget {
  final String query;
  final VocabSetProvider provider;
  final void Function(FolderModel folder) onFolderOptions;

  const DashboardSearchResults({
    super.key,
    required this.query,
    required this.provider,
    required this.onFolderOptions,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final normalized = query.trim().toLowerCase();

    final matchingFolders = provider.folders
        .where((f) => f.title.toLowerCase().contains(normalized))
        .toList();

    final matchingSets = provider.vocabSets.where((VocabSetModel set) {
      if (set.title.toLowerCase().contains(normalized)) return true;
      return set.words.any(
        (w) =>
            w.original.toLowerCase().contains(normalized) ||
            w.translation.toLowerCase().contains(normalized),
      );
    }).toList();

    if (matchingFolders.isEmpty && matchingSets.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(32.0),
        child: Center(
          child: Text(
            l10n.noResults,
            style: const TextStyle(color: AppTheme.textDim),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (matchingFolders.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              l10n.folders,
              style: const TextStyle(
                color: AppTheme.textDim,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          ...matchingFolders.map(
            (folder) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: FolderCard(
                folder: folder,
                onLongPress: () => onFolderOptions(folder),
              ),
            ),
          ),
        ],
        if (matchingSets.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Text(
              l10n.collections,
              style: const TextStyle(
                color: AppTheme.textDim,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
          ),
          ...matchingSets.map(
            (set) => Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: VocabSetCard(set: set),
            ),
          ),
        ],
      ],
    );
  }
}
