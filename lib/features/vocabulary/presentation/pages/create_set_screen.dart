import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
import 'package:nayza_vocab/core/widgets/leave_guard.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/controllers/create_set_form.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/smart_paste_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/create_set_action_bar.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/create_set_header_fields.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/word_row_controllers.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/word_row_item.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class CreateSetScreen extends StatefulWidget {
  final String? folderId;
  const CreateSetScreen({super.key, this.folderId});

  @override
  State<CreateSetScreen> createState() => _CreateSetScreenState();
}

class _CreateSetScreenState extends State<CreateSetScreen> {
  static const double _headerHeight = 240;
  static const double _rowHeight = 72;

  final CreateSetForm _form = CreateSetForm();
  final ScrollController _scrollController = ScrollController();
  String _selectedLangCode = LanguageCodes.fallback;
  String? _selectedFolderId;
  bool _showErrors = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedFolderId = widget.folderId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _form.titleFocusNode.requestFocus();
    });
  }

  void _addRow() {
    final row = _form.addRow();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      row.focusNode.requestFocus();
      _scrollTo(double.infinity);
    });
  }

  /// "Next" on the keyboard after a translation.
  void _goToRowAfter(WordRowControllers row) {
    final nextIndex = _form.rows.indexOf(row) + 1;
    if (nextIndex >= _form.rows.length) {
      _addRow();
      return;
    }
    _form.rows[nextIndex].focusNode.requestFocus();
  }

  void _scrollTo(double offset) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      math.min(offset, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  Future<void> _handleBulkPaste() async {
    final pairs = await SmartPasteDialog.show(context);
    if (pairs.isEmpty || !mounted) return;

    _form.addPairs(pairs);
    _showMessage(AppLocalizations.of(context)!.wordCountLabel(pairs.length));
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  /// Shows the first problem and returns true when the set cannot be saved.
  /// Fields outside the screen are not built, so `Form.validate` would miss
  /// them.
  bool _reportProblem() {
    final l10n = AppLocalizations.of(context)!;

    if (_form.title.isEmpty) {
      _showMessage(l10n.nameRequiredError);
      _scrollTo(0);
      return true;
    }
    if (_form.incompleteCount > 0) {
      _showMessage(l10n.incompleteRowsWarning(_form.incompleteCount));
      _scrollTo(_headerHeight + _form.firstIncompleteIndex * _rowHeight);
      return true;
    }
    if (_form.wordCount == 0) {
      _showMessage(l10n.atLeastOneWordWarning);
      return true;
    }
    return false;
  }

  Future<void> _saveSet() async {
    if (_isSaving) return;
    setState(() => _showErrors = true);
    if (_reportProblem()) return;

    setState(() => _isSaving = true);
    try {
      await context.read<VocabSetProvider>().createVocabSet(
            _form.title,
            _form.toWords(_selectedLangCode),
            folderId: _selectedFolderId,
          );
      if (mounted) context.pop();
    } catch (e, stack) {
      debugPrint('Create set error: $e\n$stack');
      if (!mounted) return;
      setState(() => _isSaving = false);
      _showMessage(AppLocalizations.of(context)!.saveFailed);
    }
  }

  @override
  void dispose() {
    _form.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return LeaveGuard(
      shouldConfirm: () => _form.hasContent,
      message: l10n.leaveFormMessage,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.createSetTitle)),
        body: ListenableBuilder(
          listenable: _form,
          builder: (context, _) => Column(
            children: [
              Expanded(child: _buildFields()),
              const Divider(color: AppTheme.borderNavy, height: 1),
              CreateSetActionBar(
                wordCount: _form.wordCount,
                isSaving: _isSaving,
                onAddRow: _addRow,
                onBulkPaste: _handleBulkPaste,
                onSave: _saveSet,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFields() {
    final rows = _form.rows;

    return ListView.builder(
      controller: _scrollController,
      padding: const EdgeInsets.all(16),
      itemCount: rows.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) {
          return CreateSetHeaderFields(
            titleController: _form.titleController,
            titleFocusNode: _form.titleFocusNode,
            onTitleSubmitted: () => rows.first.focusNode.requestFocus(),
            showErrors: _showErrors,
            selectedLangCode: _selectedLangCode,
            onLangChanged: (v) => setState(() => _selectedLangCode = v),
            selectedFolderId: _selectedFolderId,
            onFolderChanged: (v) => setState(() => _selectedFolderId = v),
          );
        }
        final row = rows[index - 1];
        return WordRowItem(
          key: ObjectKey(row),
          controllers: row,
          isOriginalRtl: LanguageCodes.isRtl(_selectedLangCode),
          onRemove: () => _form.removeRow(row),
          onSubmitted: () => _goToRowAfter(row),
          showErrors: _showErrors,
        );
      },
    );
  }
}
