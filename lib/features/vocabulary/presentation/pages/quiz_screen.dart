import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nayza_vocab/core/router/quiz_route_args.dart';
import 'package:nayza_vocab/core/utils/answer_matcher.dart';
import 'package:nayza_vocab/core/utils/audio_helper.dart';
import 'package:nayza_vocab/core/widgets/leave_guard.dart';
import 'package:nayza_vocab/core/widgets/mute_button.dart';
import 'package:nayza_vocab/core/widgets/nayza_progress_bar.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/quiz_question_generator.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_footer_button.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/quiz_question_page.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

export 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';

class QuizScreen extends StatefulWidget {
  final QuizMode quizMode;
  final QuizDirection direction;
  const QuizScreen({super.key, required this.quizMode, required this.direction});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  static const _correctAnswerPause = Duration(milliseconds: 900);

  final PageController _pageController = PageController();
  final TextEditingController _answerController = TextEditingController();
  final AudioHelper _audioHelper = AudioHelper();

  List<QuizQuestion> _questions = [];
  int _currentIndex = 0;
  String? _selectedAnswer;
  QuizAnswerState _answerState = QuizAnswerState.waiting;

  bool get _isAnswered => _answerState != QuizAnswerState.waiting;

  @override
  void initState() {
    super.initState();
    _generateQuestions();
  }

  void _generateQuestions() {
    final quizProvider = context.read<QuizProvider>();
    final vocabSetProvider = context.read<VocabSetProvider>();
    final allWords = vocabSetProvider.vocabSets.expand((s) => s.words).toList();

    _questions = QuizQuestionGenerator.generate(
      trainingList: quizProvider.trainingList,
      allWords: allWords,
      quizMode: widget.quizMode,
      direction: widget.direction,
    );
  }

  bool _isCorrect(String answer, QuizQuestion question) {
    // A choice must be the exact option; typed text may name one meaning.
    return widget.quizMode == QuizMode.choice
        ? AnswerMatcher.matches(answer, question.correctAnswer)
        : AnswerMatcher.matchesAny(answer, question.correctAnswer);
  }

  /// An empty [answer] means "I don't know".
  void _handleAnswer(String answer) {
    if (_isAnswered) return;

    final question = _questions[_currentIndex];
    final isCorrect = _isCorrect(answer, question);
    final quizProvider = context.read<QuizProvider>();

    setState(() {
      _selectedAnswer = answer;
      _answerState =
          isCorrect ? QuizAnswerState.correct : QuizAnswerState.wrong;
    });
    context
        .read<VocabSetProvider>()
        .updateWordStats(question.word, isCorrect: isCorrect);

    if (!isCorrect) {
      quizProvider.markIncorrect(question.word);
      _audioHelper.playError();
      return; // The user reads the right answer and continues by hand.
    }

    quizProvider.markCorrect();
    _audioHelper.playSuccess();
    Future<void>.delayed(_correctAnswerPause, () {
      if (mounted) _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentIndex >= _questions.length - 1) {
      context.pushReplacementNamed(
        'quiz-results',
        extra: QuizRouteArgs(mode: widget.quizMode, direction: widget.direction),
      );
      return;
    }

    setState(() {
      _currentIndex++;
      _answerState = QuizAnswerState.waiting;
      _answerController.clear();
    });
    _pageController.nextPage(
      duration: const Duration(milliseconds: 350),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Text(l10n.emptySelectionWarning, textAlign: TextAlign.center),
        ),
      );
    }

    return LeaveGuard(
      shouldConfirm: () => _currentIndex > 0 || _isAnswered,
      message: l10n.leaveQuizMessage,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${_currentIndex + 1} / ${_questions.length}'),
          centerTitle: true,
          actions: const [MuteButton(), SizedBox(width: 8)],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: NayzaProgressBar(
                    current: _currentIndex + 1,
                    total: _questions.length,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(child: _buildQuestions()),
                const SizedBox(height: 12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: QuizFooterButton(
                    state: _answerState,
                    onDontKnow: () => _handleAnswer(''),
                    onContinue: _nextQuestion,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestions() {
    return PageView.builder(
      controller: _pageController,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _questions.length,
      itemBuilder: (context, index) => QuizQuestionPage(
        question: _questions[index],
        quizMode: widget.quizMode,
        controller: _answerController,
        // The previous page keeps its answer while it slides away.
        isAnswered: index < _currentIndex || _isAnswered,
        isCorrect: _answerState == QuizAnswerState.correct,
        selectedAnswer: _selectedAnswer,
        onAnswer: _handleAnswer,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    _answerController.dispose();
    _audioHelper.stopAll();
    super.dispose();
  }
}
