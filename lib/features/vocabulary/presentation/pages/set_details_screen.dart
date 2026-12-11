import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/services/data_service.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/set_words_editor.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/delete_set_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/edit_set_title_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/smart_paste_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/add_edit_word_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/set_empty_state.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/set_options_menu.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/set_stats_header.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/set_word_tile.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/start_practice_bar.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

class SetDetailsScreen extends StatefulWidget {
  final String setId;
  const SetDetailsScreen({super.key, required this.setId});

  @override
  State<SetDetailsScreen> createState() => _SetDetailsScreenState();
}

class _SetDetailsScreenState extends State<SetDetailsScreen> {
  /// Applies [change] to the current version of the set, which may be newer
  /// than the one on the screen when a dialog or a SnackBar was open.
  Future<void> _updateSet(VocabSetModel Function(VocabSetModel set) change) async {
    final provider = context.read<VocabSetProvider>();
    final set = provider.getSetById(widget.setId);
    if (set != null) await provider.updateVocabSet(change(set));
  }

  String _langCodeOf(VocabSetModel set) =>
      set.words.firstOrNull?.langCode ?? LanguageCodes.fallback;

  Future<void> _openWordDialog(VocabSetModel set, {WordModel? word}) async {
    final saved = await showDialog<WordModel>(
      context: context,
      builder: (_) => AddEditWordDialog(
        word: word,
        setId: widget.setId,
        initialLangCode: _langCodeOf(set),
        onDelete: word == null ? null : () => _deleteWord(word),
      ),
    );
    if (saved == null || !mounted) return;
    await _updateSet((set) => SetWordsEditor.save(set, saved));
  }

  Future<void> _pasteWords(VocabSetModel set) async {
    final pairs = await SmartPasteDialog.show(context);
    if (pairs.isEmpty || !mounted) return;

    final langCode = _langCodeOf(set);
    final words = [
      for (final pair in pairs)
        WordModel(
          id: const Uuid().v4(),
          original: pair.key,
          translation: pair.value,
          langCode: langCode,
        ),
    ];
    await _updateSet((set) => SetWordsEditor.addAll(set, words));
  }

  void _deleteWord(WordModel word) {
    final provider = context.read<VocabSetProvider>();
    final set = provider.getSetById(widget.setId);
    final index = set?.words.indexWhere((w) => w.id == word.id) ?? -1;
    if (index == -1) return;

    _updateSet((set) => SetWordsEditor.remove(set, word.id));

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(
        content: Text(l10n.wordDeleted(word.original)),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () {
            // The screen may be closed already, so only the provider is used.
            final current = provider.getSetById(word.setId);
            if (current == null) return;
            provider.updateVocabSet(SetWordsEditor.insert(current, index, word));
          },
        ),
      ));
  }

  Future<void> _share(VocabSetModel set) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await DataService.shareSingleSet(
        set,
        subject: l10n.shareSubject(set.title),
        message: l10n.shareMessage(
          set.title,
          set.words.firstOrNull?.langCode?.toUpperCase() ?? 'N/A',
          set.words.length.toString(),
        ),
      );
    } catch (e, stack) {
      debugPrint('Share error: $e\n$stack');
      messenger.showSnackBar(
        SnackBar(content: Text(l10n.shareError(e.toString()))),
      );
    }
  }

  Future<void> _delete(VocabSetModel set) async {
    final isDeleted = await DeleteSetDialog.show(context, set);
    if (isDeleted == true && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final set = context.watch<VocabSetProvider>().getSetById(widget.setId);
    if (set == null) {
      return Scaffold(body: Center(child: Text(l10n.setNotFound)));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(set.title),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus, color: AppTheme.electricGold),
            tooltip: l10n.addWord,
            onPressed: () => _openWordDialog(set),
          ),
          SetOptionsMenu(
            onPaste: () => _pasteWords(set),
            onEdit: () => EditSetTitleDialog.show(context, set),
            onShare: () => _share(set),
            onDelete: () => _delete(set),
          ),
        ],
      ),
      body: set.words.isEmpty
          ? SetEmptyState(
              onAddWord: () => _openWordDialog(set),
              onPaste: () => _pasteWords(set),
            )
          : Column(
              children: [
                SetStatsHeader(set: set),
                const Divider(color: AppTheme.borderNavy, height: 1),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: set.words.length,
                    itemBuilder: (context, index) {
                      final word = set.words[index];
                      return SetWordTile(
                        key: ValueKey(word.id),
                        word: word,
                        onTap: () => _openWordDialog(set, word: word),
                        onDelete: () => _deleteWord(word),
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar:
          set.words.isEmpty ? null : StartPracticeBar(words: set.words),
    );
  }
}
