import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
import 'package:nayza_vocab/core/widgets/nayza_widgets.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/language_selector_dropdown.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:uuid/uuid.dart';

class AddEditWordDialog extends StatefulWidget {
  final WordModel? word;
  final String? setId;

  /// Language of a new word, usually the one used in the set.
  final String? initialLangCode;

  /// Shows a delete button; called after the dialog is closed.
  final VoidCallback? onDelete;

  const AddEditWordDialog({
    super.key,
    this.word,
    this.setId,
    this.initialLangCode,
    this.onDelete,
  });

  @override
  State<AddEditWordDialog> createState() => _AddEditWordDialogState();
}

class _AddEditWordDialogState extends State<AddEditWordDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _originalController;
  late final TextEditingController _translationController;
  String _selectedLangCode = LanguageCodes.fallback;

  @override
  void initState() {
    super.initState();
    _originalController = TextEditingController(text: widget.word?.original ?? '');
    _translationController = TextEditingController(text: widget.word?.translation ?? '');
    final langCode = widget.word?.langCode ?? widget.initialLangCode;
    _selectedLangCode =
        LanguageCodes.normalize(langCode) ?? langCode ?? LanguageCodes.fallback;
  }

  @override
  void dispose() {
    _originalController.dispose();
    _translationController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final existingSetId = widget.word?.setId;
    final resolvedSetId = (existingSetId != null && existingSetId.isNotEmpty)
        ? existingSetId
        : (widget.setId ?? '');

    final newWord = WordModel(
      id: widget.word?.id ?? const Uuid().v4(),
      original: _originalController.text.trim(),
      translation: _translationController.text.trim(),
      langCode: _selectedLangCode,
      isDifficult: widget.word?.isDifficult ?? false,
      wrongAttempts: widget.word?.wrongAttempts ?? 0,
      correctAnswersCount: widget.word?.correctAnswersCount ?? 0,
      lastTestedAt: widget.word?.lastTestedAt,
      setId: resolvedSetId,
    );
    Navigator.of(context).pop(newWord);
  }

  void _delete() {
    Navigator.of(context).pop();
    widget.onDelete?.call();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      scrollable: true,
      backgroundColor: AppTheme.surfaceNavy,
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.word == null ? l10n.addWord : l10n.editWord,
              style: const TextStyle(color: AppTheme.electricGold),
            ),
          ),
          if (widget.onDelete != null)
            IconButton(
              icon: const Icon(LucideIcons.trash2, color: AppTheme.error, size: 20),
              tooltip: l10n.delete,
              onPressed: _delete,
            ),
        ],
      ),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            NayzaTextField(
              controller: _originalController,
              isRtl: LanguageCodes.isRtl(_selectedLangCode),
              textInputAction: TextInputAction.next,
              label: l10n.wordPlaceholder,
              hint: l10n.wordPlaceholder,
              validator: (v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 16),
            NayzaTextField(
              controller: _translationController,
              isRtl: Directionality.of(context) == TextDirection.rtl,
              onSubmitted: (_) => _save(),
              label: l10n.translationPlaceholder,
              hint: l10n.translationPlaceholder,
              validator: (v) => (v ?? '').trim().isEmpty ? l10n.fieldRequired : null,
            ),
            const SizedBox(height: 16),
            LanguageSelectorDropdown(
              selectedLangCode: _selectedLangCode,
              onChanged: (v) => setState(() => _selectedLangCode = v),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.cancel, style: const TextStyle(color: AppTheme.textDim)),
        ),
        ElevatedButton(
          onPressed: _save,
          child: Text(l10n.save),
        ),
      ],
    );
  }
}
