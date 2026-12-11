import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nayza_vocab/core/router/quiz_route_args.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/audio_helper.dart';
import 'package:nayza_vocab/core/widgets/leave_guard.dart';
import 'package:nayza_vocab/core/widgets/nayza_progress_bar.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/matching_item.dart';
import 'package:nayza_vocab/features/vocabulary/domain/entities/quiz_models.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/matching_stages.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/matching_game_app_bar.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/pages/quiz/widgets/matching_grid.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class MatchingGameScreen extends StatefulWidget {
  const MatchingGameScreen({super.key});

  @override
  State<MatchingGameScreen> createState() => _MatchingGameScreenState();
}

class _MatchingGameScreenState extends State<MatchingGameScreen> {
  List<MatchingItem> _currentItems = [];
  int _stageIndex = 0;
  MatchingItem? _firstSelection;
  MatchingItem? _wrongSelection;
  MatchingItem? _secondWrongSelection;
  MatchingItem? _correctSelection;
  MatchingItem? _secondCorrectSelection;
  final AudioHelper _audioHelper = AudioHelper();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _prepareStage();
    });
  }

  void _prepareStage() {
    final words = context.read<QuizProvider>().trainingList;
    final items = MatchingStages.build(words, _stageIndex);
    if (items.isEmpty) {
      _showSummary();
      return;
    }
    setState(() {
      _currentItems = items;
      _firstSelection = null;
    });
  }

  Future<void> _handleTap(MatchingItem item) async {
    if (item.isMatched || _wrongSelection != null || _correctSelection != null) return;

    if (_firstSelection == item) {
      setState(() {
        item.isSelected = false;
        _firstSelection = null;
      });
      return;
    }

    if (_firstSelection != null && _firstSelection!.isOriginal == item.isOriginal) {
      setState(() {
        _firstSelection!.isSelected = false;
        item.isSelected = true;
        _firstSelection = item;
      });
      return;
    }

    if (_firstSelection == null) {
      setState(() {
        item.isSelected = true;
        _firstSelection = item;
      });
      return;
    }

    setState(() => item.isSelected = true);
    final first = _firstSelection!;
    final quiz = context.read<QuizProvider>();
    final word = quiz.trainingList.where((w) => w.id == first.pairId).firstOrNull;

    if (first.isPairWith(item)) {
      await _onMatchSuccess(first, item, word);
    } else {
      await _onMatchFailure(first, item, word);
    }
  }

  Future<void> _onMatchSuccess(MatchingItem first, MatchingItem second, WordModel? word) async {
    _audioHelper.playSuccess();
    context.read<QuizProvider>().markCorrect();
    if (word != null) context.read<VocabSetProvider>().updateWordStats(word, isCorrect: true);
    setState(() {
      _correctSelection = first;
      _secondCorrectSelection = second;
    });
    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;
    setState(() {
      first.isMatched = second.isMatched = true;
      first.isSelected = second.isSelected = false;
      _correctSelection = _secondCorrectSelection = _firstSelection = null;
    });
    if (_currentItems.every((it) => it.isMatched)) {
      Future<void>.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        setState(() => _stageIndex++);
        _prepareStage();
      });
    }
  }

  Future<void> _onMatchFailure(MatchingItem first, MatchingItem second, WordModel? word) async {
    _audioHelper.playError();
    if (word != null) {
      context.read<QuizProvider>().markIncorrect(word);
      context.read<VocabSetProvider>().updateWordStats(word, isCorrect: false);
    }
    setState(() {
      _wrongSelection = first;
      _secondWrongSelection = second;
    });
    await Future<void>.delayed(const Duration(milliseconds: 550));
    if (!mounted) return;
    setState(() {
      first.isSelected = second.isSelected = false;
      _wrongSelection = _secondWrongSelection = _firstSelection = null;
    });
  }

  void _showSummary() {
    context.pushReplacementNamed('quiz-results', extra: const QuizRouteArgs(mode: QuizMode.matching));
  }

  @override
  Widget build(BuildContext context) {
    final words = context.watch<QuizProvider>().trainingList;
    final stageCount = MatchingStages.count(words);
    final currentStage = math.min(_stageIndex + 1, stageCount);
    final l10n = AppLocalizations.of(context)!;

    return LeaveGuard(
      shouldConfirm: () =>
          _stageIndex > 0 || _currentItems.any((item) => item.isMatched),
      message: l10n.leaveQuizMessage,
      child: Scaffold(
        appBar: const MatchingGameAppBar(),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              NayzaProgressBar(current: _stageIndex, total: stageCount),
              const SizedBox(height: 12),
              Text(
                '${l10n.findPairsLabel} ($currentStage / $stageCount)',
                style: const TextStyle(
                  color: AppTheme.textDim,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: MatchingGrid(
                  items: _currentItems,
                  correctSelection: _correctSelection,
                  secondCorrectSelection: _secondCorrectSelection,
                  wrongSelection: _wrongSelection,
                  secondWrongSelection: _secondWrongSelection,
                  onTap: _handleTap,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _audioHelper.stopAll();
    super.dispose();
  }
}
