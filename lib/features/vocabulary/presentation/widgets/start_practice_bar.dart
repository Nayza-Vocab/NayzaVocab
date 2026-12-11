import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/widgets/nayza_button.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/quiz_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

/// Bottom button that starts a test with the words shown on the screen.
class StartPracticeBar extends StatelessWidget {
  final List<WordModel> words;

  const StartPracticeBar({super.key, required this.words});

  void _start(BuildContext context) {
    context.read<QuizProvider>().prepareSession(words);
    context.pushNamed('quiz-setup');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      minimum: const EdgeInsets.all(16),
      child: NayzaButton(
        text: AppLocalizations.of(context)!.startTest,
        icon: LucideIcons.play,
        onPressed: words.isEmpty ? null : () => _start(context),
      ),
    );
  }
}
