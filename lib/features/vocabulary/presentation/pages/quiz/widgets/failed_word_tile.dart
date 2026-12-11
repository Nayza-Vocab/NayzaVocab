import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/speech_feedback.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class FailedWordTile extends StatelessWidget {
  final WordModel word;

  const FailedWordTile({super.key, required this.word});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(
          word.original,
          style: const TextStyle(
            color: AppTheme.textMain,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          word.translation,
          style: const TextStyle(color: AppTheme.textDim),
        ),
        trailing: IconButton(
          icon: const Icon(LucideIcons.volume2, size: 20, color: AppTheme.electricGold),
          tooltip: AppLocalizations.of(context)!.listen,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () =>
              speakWithFeedback(context, word.original, langCode: word.langCode),
        ),
      ),
    );
  }
}
