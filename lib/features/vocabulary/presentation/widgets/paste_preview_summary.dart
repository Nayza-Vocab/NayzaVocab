import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/smart_paste_parser.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

/// Shows how many pasted lines were understood and which ones were not.
class PastePreviewSummary extends StatelessWidget {
  static const int _maxShownLines = 3;

  final SmartPasteResult result;

  const PastePreviewSummary({super.key, required this.result});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final skipped = result.skippedLines;
    final hiddenCount = skipped.length - _maxShownLines;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.pasteReadyCount(result.pairs.length),
          style: const TextStyle(color: AppTheme.success, fontSize: 14),
        ),
        if (skipped.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            l10n.pasteSkippedCount(skipped.length),
            style: const TextStyle(color: AppTheme.warning, fontSize: 14),
          ),
          for (final line in skipped.take(_maxShownLines))
            Text(
              '• $line',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppTheme.textDim, fontSize: 12),
            ),
          if (hiddenCount > 0)
            Text(
              '… +$hiddenCount',
              style: const TextStyle(color: AppTheme.textDim, fontSize: 12),
            ),
        ],
      ],
    );
  }
}
