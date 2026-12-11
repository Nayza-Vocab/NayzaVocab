import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/start_practice_bar.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class DifficultSetDetailsScreen extends StatelessWidget {
  final VocabSetModel virtualSet;
  const DifficultSetDetailsScreen({super.key, required this.virtualSet});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<VocabSetProvider>();

    // The group is a snapshot: show and practise only words that are still
    // difficult, in their current version.
    final groupIds = virtualSet.words.map((w) => w.id).toSet();
    final words = provider
        .getDifficultWords()
        .where((w) => groupIds.contains(w.id))
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(virtualSet.title)),
      body: words.isEmpty
          ? Center(child: Text(l10n.noDifficultWords, textAlign: TextAlign.center))
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: words.length,
              itemBuilder: (context, index) {
                final word = words[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Card(
                    color: AppTheme.cardDark,
                    child: ListTile(
                      title: Text(
                        word.original,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        word.translation,
                        style: const TextStyle(color: AppTheme.textDim),
                      ),
                      trailing: IconButton(
                        icon: const Icon(LucideIcons.check, color: AppTheme.success, size: 20),
                        tooltip: l10n.removeFromDifficult,
                        constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                        onPressed: () => provider.resetWordDifficultStatus(word),
                      ),
                    ),
                  ),
                );
              },
            ),
      bottomNavigationBar:
          words.isEmpty ? null : StartPracticeBar(words: words),
    );
  }
}
