import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class QuizResultHeader extends StatelessWidget {
  final int accuracy;
  final int correctCount;
  final int incorrectCount;

  const QuizResultHeader({
    super.key,
    required this.accuracy,
    required this.correctCount,
    required this.incorrectCount,
  });

  ({IconData icon, Color color}) get _badge {
    if (accuracy == 100) {
      return (icon: LucideIcons.partyPopper, color: AppTheme.success);
    }
    if (accuracy < 50) {
      return (icon: LucideIcons.frown, color: AppTheme.warning);
    }
    return (icon: LucideIcons.trophy, color: AppTheme.electricGold);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final badge = _badge;

    return Column(
      children: [
        Container(
          width: 120,
          height: 120,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: badge.color.withValues(alpha: 0.1),
            border: Border.all(color: badge.color.withValues(alpha: 0.3), width: 2),
          ),
          child: Icon(badge.icon, size: 60, color: badge.color),
        ),
        const SizedBox(height: 24),
        Text(
          '${l10n.scoreLabel(accuracy)}%',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.textMain,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: _buildCount(
                l10n.correctCountLabel(correctCount),
                AppTheme.success,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildCount(
                l10n.incorrectCountLabel(incorrectCount),
                AppTheme.error,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildCount(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
      decoration: BoxDecoration(
        color: AppTheme.cardDark,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold),
      ),
    );
  }
}
