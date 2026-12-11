import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/speech_feedback.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// Tap edits the word, a swipe deletes it.
class SetWordTile extends StatelessWidget {
  static final BorderRadius _radius = BorderRadius.circular(14);

  final WordModel word;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const SetWordTile({
    super.key,
    required this.word,
    required this.onTap,
    required this.onDelete,
  });

  Color get _statusColor {
    if (word.isLearned) return AppTheme.success;
    if (word.isDifficult || word.wrongAttempts > 0) return AppTheme.error;
    return AppTheme.borderNavy;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Dismissible(
        key: ValueKey('word-${word.id}'),
        direction: DismissDirection.endToStart,
        onDismissed: (_) => onDelete(),
        background: Container(
          alignment: AlignmentDirectional.centerEnd,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(color: AppTheme.error, borderRadius: _radius),
          child: const Icon(LucideIcons.trash2, color: AppTheme.darkNavy),
        ),
        child: Material(
          color: AppTheme.surfaceNavy,
          shape: RoundedRectangleBorder(
            borderRadius: _radius,
            side: const BorderSide(color: AppTheme.borderNavy),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 4, 8),
              child: _buildContent(context),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: _statusColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                word.original,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppTheme.textMain,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                word.translation,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: AppTheme.textDim, fontSize: 14),
              ),
            ],
          ),
        ),
        IconButton(
          icon: const Icon(LucideIcons.volume2, size: 20, color: AppTheme.electricGold),
          tooltip: AppLocalizations.of(context)!.listen,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () =>
              speakWithFeedback(context, word.original, langCode: word.langCode),
        ),
      ],
    );
  }
}
