import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/router/quiz_route_args.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/features/settings/presentation/provider/settings_provider.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_setup.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_direction_tile.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_mode_card.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_section_title.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_word_limit_selector.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class QuizSetupScreen extends StatefulWidget {
  const QuizSetupScreen({super.key});

  @override
  State<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends State<QuizSetupScreen> {
  late QuizMode _mode;
  late QuizDirection _direction;
  int? _wordLimit;

  @override
  void initState() {
    super.initState();
    final setup = context.read<SettingsProvider>().lastQuizSetup;
    _mode = setup.mode;
    _direction = setup.direction;
    _wordLimit = setup.wordLimit;
  }

  void _startTraining() {
    context.read<SettingsProvider>().saveQuizSetup(
          QuizSetup(mode: _mode, direction: _direction, wordLimit: _wordLimit),
        );
    context.read<QuizProvider>().applyWordLimit(_wordLimit);

    final args = QuizRouteArgs(mode: _mode, direction: _direction);
    context.pushReplacementNamed(args.routeName, extra: args);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final totalCount = context.watch<QuizProvider>().preparedCount;
    final hasLimitChoice = totalCount > QuizSetup.wordLimits.first;
    // A saved limit above the total behaves like "all words".
    final isLimitUsed = _wordLimit != null && _wordLimit! < totalCount;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.quizSetupTitle)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            QuizSectionTitle(title: l10n.selectQuizMode, icon: LucideIcons.gamepad2),
            const SizedBox(height: 16),
            _buildModeGrid(l10n),
            if (hasLimitChoice) ...[
              const SizedBox(height: 32),
              QuizSectionTitle(title: l10n.wordLimitTitle, icon: LucideIcons.listOrdered),
              const SizedBox(height: 16),
              QuizWordLimitSelector(
                totalCount: totalCount,
                selectedLimit: isLimitUsed ? _wordLimit : null,
                onChanged: (limit) => setState(() => _wordLimit = limit),
              ),
            ],
            // Both sides are always visible in the matching game.
            if (_mode != QuizMode.matching) ...[
              const SizedBox(height: 32),
              QuizSectionTitle(title: l10n.selectDirection, icon: LucideIcons.repeat),
              const SizedBox(height: 16),
              _buildDirectionSelector(l10n),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: NayzaButton(
          text: l10n.start,
          icon: LucideIcons.play,
          onPressed: totalCount == 0 ? null : _startTraining,
        ),
      ),
    );
  }

  Widget _buildModeGrid(AppLocalizations l10n) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 16,
      crossAxisSpacing: 16,
      childAspectRatio: 0.9,
      children: [
        _buildMode(QuizMode.choice, l10n.choiceMode, l10n.choiceSubtitle, LucideIcons.layoutGrid),
        _buildMode(QuizMode.input, l10n.inputMode, l10n.inputSubtitle, LucideIcons.pencil),
        _buildMode(QuizMode.flashcard, l10n.flashcardMode, l10n.flashcardSubtitle, LucideIcons.layers),
        _buildMode(QuizMode.matching, l10n.matchingMode, l10n.matchingSubtitle, LucideIcons.layoutGrid),
      ],
    );
  }

  Widget _buildMode(QuizMode mode, String title, String subtitle, IconData icon) {
    return QuizModeCard(
      title: title,
      subtitle: subtitle,
      icon: icon,
      mode: mode,
      isSelected: _mode == mode,
      onTap: () => setState(() => _mode = mode),
    );
  }

  Widget _buildDirectionSelector(AppLocalizations l10n) {
    return Column(
      children: [
        _buildDirection(
          QuizDirection.originalToTranslation,
          l10n.originalToTranslation,
          l10n.originalToTranslationSubtitle,
        ),
        const SizedBox(height: 12),
        _buildDirection(
          QuizDirection.translationToOriginal,
          l10n.translationToOriginal,
          l10n.translationToOriginalSubtitle,
        ),
        const SizedBox(height: 12),
        _buildDirection(
          QuizDirection.random,
          l10n.randomDirection,
          l10n.randomDirectionSubtitle,
        ),
      ],
    );
  }

  Widget _buildDirection(QuizDirection direction, String title, String subtitle) {
    return QuizDirectionTile(
      title: title,
      subtitle: subtitle,
      direction: direction,
      isSelected: _direction == direction,
      onTap: () => setState(() => _direction = direction),
    );
  }
}
