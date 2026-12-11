import 'dart:math';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nayza_vocab/core/router/quiz_route_args.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/audio_helper.dart';
import 'package:nayza_vocab/core/utils/speech_feedback.dart';
import 'package:nayza_vocab/core/widgets/leave_guard.dart';
import 'package:nayza_vocab/core/widgets/mute_button.dart';
import 'package:nayza_vocab/core/widgets/nayza_progress_bar.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/flashcard_action_buttons.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/flashcard_flip_card.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class FlashcardQuizScreen extends StatefulWidget {
  final QuizDirection direction;
  const FlashcardQuizScreen({super.key, required this.direction});

  @override
  State<FlashcardQuizScreen> createState() => _FlashcardQuizScreenState();
}

class _FlashcardQuizScreenState extends State<FlashcardQuizScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _flipController;
  late Animation<double> _flipAnimation;
  int _currentIndex = 0;
  bool _isFlipped = false;

  /// Stays true when the card is turned back to the question.
  bool _isAnswerShown = false;
  bool _isRating = false;
  final AudioHelper _audioHelper = AudioHelper();

  @override
  void initState() {
    super.initState();
    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
    _flipAnimation = Tween<double>(begin: 0, end: pi).animate(_flipController);
  }

  void _flipCard() {
    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }
    setState(() {
      _isFlipped = !_isFlipped;
      _isAnswerShown = true;
    });
  }

  void _handleCardTap() {
    // The card is already turning back for the next word.
    if (!_isRating) _flipCard();
  }

  Future<void> _handleMastery(bool known) async {
    if (_isRating) return;
    _isRating = true;

    final quizProvider = context.read<QuizProvider>();
    final word = quizProvider.trainingList[_currentIndex];

    if (known) {
      quizProvider.markCorrect();
      context.read<VocabSetProvider>().updateWordStats(word, isCorrect: true);
      _audioHelper.playSuccess();
    } else {
      quizProvider.markIncorrect(word);
      context.read<VocabSetProvider>().updateWordStats(word, isCorrect: false);
      _audioHelper.playError();
    }

    if (_isFlipped) {
      _flipCard();
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (!mounted) return;
    }

    if (_currentIndex >= quizProvider.trainingList.length - 1) {
      _showSummary();
      return;
    }
    setState(() {
      _currentIndex++;
      _isAnswerShown = false;
      _isRating = false;
    });
  }

  void _showSummary() {
    context.pushReplacementNamed('quiz-results', extra: QuizRouteArgs(
      mode: QuizMode.flashcard,
      direction: widget.direction,
    ));
  }

  @override
  Widget build(BuildContext context) {
    final quizProvider = context.watch<QuizProvider>();
    final l10n = AppLocalizations.of(context)!;

    final trainingList = quizProvider.trainingList;
    if (trainingList.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(l10n.emptySelectionWarning, textAlign: TextAlign.center),
        ),
      );
    }

    final word = trainingList[_currentIndex];
    bool isReversed = widget.direction == QuizDirection.translationToOriginal;
    if (widget.direction == QuizDirection.random) {
      isReversed = (_currentIndex % 2 != 0);
    }

    final frontText = isReversed ? word.translation : word.original;
    final backText = isReversed ? word.original : word.translation;
    final speakLang = word.langCode ?? 'en-US';
    final onSpeak = speakLang.startsWith('uz')
        ? null
        : () => speakWithFeedback(context, word.original, langCode: speakLang);

    return LeaveGuard(
      shouldConfirm: () => _currentIndex > 0 || _isAnswerShown,
      message: l10n.leaveQuizMessage,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${_currentIndex + 1} / ${trainingList.length}'),
          centerTitle: true,
          actions: const [MuteButton(), SizedBox(width: 8)],
        ),
        body: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            children: [
              Text(
                l10n.flashcardLabel,
                style: const TextStyle(
                  color: AppTheme.textDim,
                  letterSpacing: 4,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Hero(
                tag: 'quiz_progress_bar',
                child: NayzaProgressBar(
                  current: _currentIndex + 1,
                  total: trainingList.length,
                ),
              ),
              const SizedBox(height: 32),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: KeyedSubtree(
                    key: ValueKey(_currentIndex),
                    child: FlashcardFlipCard(
                      frontText: frontText,
                      backText: backText,
                      flipAnimation: _flipAnimation,
                      onFlip: _handleCardTap,
                      onSpeakFront: isReversed ? null : onSpeak,
                      onSpeakBack: isReversed ? onSpeak : null,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 48),
              FlashcardActionButtons(
                isAnswerShown: _isAnswerShown,
                onShowAnswer: _flipCard,
                onMastery: _handleMastery,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    _audioHelper.stopAll();
    super.dispose();
  }
}
