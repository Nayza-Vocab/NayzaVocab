import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class DeleteFolderDialog extends StatelessWidget {
  final FolderModel folder;

  const DeleteFolderDialog({
    super.key,
    required this.folder,
  });

  static Future<void> show(BuildContext context, FolderModel folder) {
    return showDialog<void>(
      context: context,
      builder: (ctx) => DeleteFolderDialog(folder: folder),
    );
  }

  void _delete(BuildContext context, {required bool keepSets}) {
    context.read<VocabSetProvider>().deleteFolder(folder.id, keepSets: keepSets);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final sets = context.read<VocabSetProvider>().getSetsByFolder(folder.id);
    final wordCount = sets.fold<int>(0, (sum, s) => sum + s.words.length);

    return AlertDialog(
      scrollable: true,
      backgroundColor: AppTheme.surfaceNavy,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(
        l10n.deleteFolderTitle(folder.title),
        style: const TextStyle(color: AppTheme.textMain, fontWeight: FontWeight.bold),
      ),
      content: Text(
        sets.isEmpty
            ? l10n.deleteEmptyFolderMessage
            : l10n.deleteFolderMessage(sets.length, wordCount),
        style: const TextStyle(color: AppTheme.textMain),
      ),
      actionsOverflowButtonSpacing: 8,
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel, style: const TextStyle(color: AppTheme.textDim)),
        ),
        if (sets.isNotEmpty)
          TextButton(
            onPressed: () => _delete(context, keepSets: false),
            child: Text(
              l10n.deleteFolderWithSets,
              style: const TextStyle(color: AppTheme.error),
            ),
          ),
        ElevatedButton(
          onPressed: () => _delete(context, keepSets: true),
          child: Text(sets.isEmpty ? l10n.delete : l10n.deleteFolderOnly),
        ),
      ],
    );
  }
}
