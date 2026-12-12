import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/library_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class LibraryUnitPreviewSheet extends StatelessWidget {
  final Map<String, dynamic> unit;
  final VoidCallback onDownload;

  const LibraryUnitPreviewSheet({
    super.key,
    required this.unit,
    required this.onDownload,
  });

  static Future<void> show(
    BuildContext context, {
    required Map<String, dynamic> unit,
    required VoidCallback onDownload,
  }) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surfaceNavy,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => LibraryUnitPreviewSheet(
        unit: unit,
        onDownload: onDownload,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final title = (unit['title'] as String?) ?? l10n.previewWords;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppTheme.textMain,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 220,
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: context.read<LibraryProvider>().fetchUnitWordsPreview(unit),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(color: AppTheme.electricGold),
                    );
                  }
                  final words = snapshot.data ?? const [];
                  if (words.isEmpty) {
                    return Center(
                      child: Text(
                        l10n.noResultsFound,
                        style: const TextStyle(color: AppTheme.textDim),
                      ),
                    );
                  }
                  return ListView.separated(
                    itemCount: words.length,
                    separatorBuilder: (_, __) => const Divider(
                      color: AppTheme.borderNavy,
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final w = words[index];
                      return ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          (w['original_word'] as String?) ?? '',
                          style: const TextStyle(color: AppTheme.textMain, fontSize: 14),
                        ),
                        subtitle: Text(
                          (w['translation'] as String?) ?? '',
                          style: const TextStyle(color: AppTheme.textDim, fontSize: 13),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            NayzaButton(
              text: l10n.downloadAll,
              onPressed: () {
                Navigator.of(context).pop();
                onDownload();
              },
            ),
          ],
        ),
      ),
    );
  }
}
