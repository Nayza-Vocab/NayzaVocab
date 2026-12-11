import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_setup.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class QuizWordLimitSelector extends StatelessWidget {
  final int totalCount;

  /// Null means all words.
  final int? selectedLimit;
  final ValueChanged<int?> onChanged;

  const QuizWordLimitSelector({
    super.key,
    required this.totalCount,
    required this.selectedLimit,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Wrap(
      spacing: 8,
      runSpacing: 4,
      children: [
        for (final limit in QuizSetup.wordLimits)
          if (limit < totalCount) _buildChip('$limit', limit),
        _buildChip(l10n.allWordsCount(totalCount), null),
      ],
    );
  }

  Widget _buildChip(String label, int? limit) {
    final isSelected = limit == selectedLimit;

    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      showCheckmark: false,
      onSelected: (_) => onChanged(limit),
      backgroundColor: AppTheme.surfaceNavy,
      selectedColor: AppTheme.electricGold,
      side: const BorderSide(color: AppTheme.borderNavy),
      labelStyle: TextStyle(
        color: isSelected ? AppTheme.darkNavy : AppTheme.textMain,
        fontWeight: FontWeight.bold,
      ),
    );
  }
}
