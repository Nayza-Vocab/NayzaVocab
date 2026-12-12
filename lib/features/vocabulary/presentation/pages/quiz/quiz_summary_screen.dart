import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/router/quiz_route_args.dart';
import 'package:nayza_vocab/core/services/analytics_service.dart';
import 'package:nayza_vocab/core/services/review_service.dart';
import 'package:nayza_vocab/core/services/study_activity_service.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/failed_word_tile.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_result_header.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class QuizSummaryScreen extends StatefulWidget {
  final QuizRouteArgs args;

  const QuizSummaryScreen({super.key, required this.args});

  @override
  State<QuizSummaryScreen> createState() => _QuizSummaryScreenState();
}

class _QuizSummaryScreenState extends State<QuizSummaryScreen> {
  // Copied once: the provider is reset as soon as a new round starts, while
  // this screen is still visible.
  late final int _correctCount;
  late final int _incorrectCount;
  late final List<WordModel> _failedWords;

  int get _total => _correctCount + _incorrectCount;
  int get _accuracy =>
      _total == 0 ? 0 : (_correctCount / _total * 100).toInt();

  @override
  void initState() {
    super.initState();
    final provider = context.read<QuizProvider>();
    _correctCount = provider.correctCount;
    _incorrectCount = provider.incorrectCount;
    _failedWords = List.of(provider.failedQueue);
    _recordResult();
  }

  void _recordResult() {
    AnalyticsService().logQuizCompleted(
      mode: widget.args.mode?.name ?? 'standard',
      total: _total,
      correct: _correctCount,
    );
    StudyActivityService().recordToday();

    Future<void>.delayed(const Duration(milliseconds: 1200), () {
      if (!mounted) return;
      ReviewService().recordQuizCompletedAndMaybePrompt(
        accuracy: _accuracy,
        totalWords: _total,
      );
    });
  }

  void _repeat({required bool onlyMistakes}) {
    final provider = context.read<QuizProvider>();
    if (onlyMistakes) {
      provider.retryFailedWords();
    } else {
      provider.restartFullSession();
    }
    context.pushReplacementNamed(widget.args.routeName, extra: widget.args);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.summaryTitle),
        leading: BackButton(onPressed: () => context.goNamed('home')),
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          QuizResultHeader(
            accuracy: _accuracy,
            correctCount: _correctCount,
            incorrectCount: _incorrectCount,
          ),
          if (_failedWords.isNotEmpty) ...[
            const SizedBox(height: 32),
            Text(
              l10n.wordsToReview,
              style: const TextStyle(
                color: AppTheme.electricGold,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            for (final word in _failedWords) FailedWordTile(word: word),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_failedWords.isNotEmpty) ...[
              NayzaButton(
                text: l10n.repeatMistakes(_failedWords.length),
                icon: LucideIcons.refreshCcw,
                onPressed: () => _repeat(onlyMistakes: true),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                Expanded(
                  child: NayzaButton(
                    text: l10n.repeatAll,
                    variant: NayzaButtonVariant.outlined,
                    onPressed: () => _repeat(onlyMistakes: false),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: NayzaButton(
                    text: l10n.finish,
                    variant: _failedWords.isEmpty
                        ? NayzaButtonVariant.filled
                        : NayzaButtonVariant.outlined,
                    onPressed: () => context.goNamed('home'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
