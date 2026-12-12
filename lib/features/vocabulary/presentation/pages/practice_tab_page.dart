import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_widgets.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class PracticeTabPage extends StatelessWidget {
  const PracticeTabPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final provider = context.watch<VocabSetProvider>();
    final hasSets = provider.vocabSets.any((s) => s.words.isNotEmpty);
    final totalWords = provider.vocabSets.fold<int>(
      0,
      (sum, s) => sum + s.words.length,
    );
    final difficultCount = provider.getDifficultWords().length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.practiceTab),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          _PracticeActionCard(
            icon: LucideIcons.playCircle,
            accentColor: AppTheme.electricGold,
            title: l10n.startTest,
            subtitle: hasSets
                ? l10n.wordCountLabel(totalWords)
                : l10n.noWordsToPractice,
            primaryButtonText: l10n.startTest,
            onTap: hasSets ? () => context.pushNamed('select-collections') : null,
          ),
          const SizedBox(height: 14),
          _PracticeActionCard(
            icon: LucideIcons.layoutGrid,
            accentColor: AppTheme.info,
            title: l10n.matchingGame,
            subtitle: l10n.matchingMode,
            onTap: hasSets ? () => context.pushNamed('select-collections') : null,
          ),
          const SizedBox(height: 14),
          _PracticeActionCard(
            icon: LucideIcons.alertTriangle,
            accentColor: AppTheme.warning,
            title: l10n.difficultWordsTitle,
            subtitle: l10n.wordCountLabel(difficultCount),
            onTap: difficultCount > 0
                ? () => context.pushNamed('difficult-words')
                : null,
          ),
        ],
      ),
    );
  }
}

class _PracticeActionCard extends StatelessWidget {
  final IconData icon;
  final Color accentColor;
  final String title;
  final String subtitle;
  final String? primaryButtonText;
  final VoidCallback? onTap;

  const _PracticeActionCard({
    required this.icon,
    required this.accentColor,
    required this.title,
    required this.subtitle,
    this.primaryButtonText,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;

    return Material(
      color: AppTheme.surfaceNavy,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: enabled
                  ? accentColor.withValues(alpha: 0.35)
                  : AppTheme.borderNavy,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: accentColor, size: 24),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textMain,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppTheme.textDim,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (primaryButtonText == null)
                    const Icon(
                      LucideIcons.chevronRight,
                      color: AppTheme.textDim,
                      size: 20,
                    ),
                ],
              ),
              if (primaryButtonText != null) ...[
                const SizedBox(height: 14),
                NayzaButton(
                  text: primaryButtonText!,
                  icon: LucideIcons.play,
                  onPressed: onTap,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
