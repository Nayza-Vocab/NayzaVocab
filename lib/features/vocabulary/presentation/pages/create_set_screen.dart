import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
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
  static const double _estimatedRowHeight = 72;

  final _formKey = GlobalKey<FormState>();
  final TextEditingController _titleController = TextEditingController();
  final FocusNode _titleFocusNode = FocusNode();
  final List<WordRowControllers> _rowControllers = [];
  String _selectedLangCode = LanguageCodes.fallback;
  bool _showErrors = false;
  String? _selectedFolderId;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _selectedFolderId = widget.folderId;
    for (int i = 0; i < 3; i++) {
      _addRow(shouldFocus: false);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _titleFocusNode.requestFocus());
  }

  void _addRow({bool shouldFocus = true}) {
    setState(() {
      final newController = WordRowControllers();
      _rowControllers.add(newController);
      if (!shouldFocus) return;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        newController.focusNode.requestFocus();
        _scrollTo(double.infinity);
      });
    });
  }

  void _scrollTo(double offset) {
    if (!_scrollController.hasClients) return;
    _scrollController.animateTo(
      math.min(offset, _scrollController.position.maxScrollExtent),
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void _removeRow(int index) {
    if (_rowControllers.length <= 1) return;
    final controllers = _rowControllers[index];
    setState(() => _rowControllers.removeAt(index));
    WidgetsBinding.instance.addPostFrameCallback((_) => controllers.dispose());
  }

  Future<void> _handleBulkPaste() async {
    final pairs = await SmartPasteDialog.show(context);
    if (pairs.isEmpty || !mounted) return;

    final newRows = pairs
        .map((p) => WordRowControllers(original: p.key, translation: p.value))
        .toList();

    setState(() {
      _rowControllers.removeWhere((rc) {
        if (!rc.isEmpty) return false;
        WidgetsBinding.instance.addPostFrameCallback((_) => rc.dispose());
        return true;
      });
      _rowControllers.addAll(newRows);
    });

    _showMessage(
      AppLocalizations.of(context)!.wordCountLabel(pairs.length),
      color: AppTheme.success,
    );
  }

  void _showMessage(String text, {Color? color}) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text), backgroundColor: color));
  }

  /// Rows outside the screen are not built, so the form cannot validate them.
  bool _reportIncompleteRows() {
    final count = _rowControllers.where((rc) => rc.isIncomplete).length;
    if (count == 0) return false;

    setState(() => _showErrors = true);
    _showMessage(AppLocalizations.of(context)!.incompleteRowsWarning(count));

    final firstIndex = _rowControllers.indexWhere((rc) => rc.isIncomplete);
    _scrollTo(firstIndex * _estimatedRowHeight);
    return true;
  }

  Future<void> _saveSet() async {
    final isFormValid = _formKey.currentState!.validate();
    if (_reportIncompleteRows() || !isFormValid) return;

    final words = _rowControllers
        .where((rc) => !rc.isEmpty)
        .map((rc) => rc.toWord(_selectedLangCode))
        .toList();

    if (words.isEmpty) {
      _showMessage(AppLocalizations.of(context)!.atLeastOneWordWarning);
      return;
    }

    await context.read<VocabSetProvider>().createVocabSet(
          _titleController.text.trim(),
          words,
          folderId: _selectedFolderId,
        );

    if (mounted) context.pop();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _titleFocusNode.dispose();
    _scrollController.dispose();
    for (final rc in _rowControllers) {
      rc.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createSetTitle),
        actions: [
          IconButton(
            onPressed: _saveSet,
            icon: const Icon(LucideIcons.check),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: Column(
          children: [
            CreateSetHeaderFields(
              titleController: _titleController,
              titleFocusNode: _titleFocusNode,
              selectedLangCode: _selectedLangCode,
              onLangChanged: (v) => setState(() => _selectedLangCode = v),
              selectedFolderId: _selectedFolderId,
              onFolderChanged: (v) => setState(() => _selectedFolderId = v),
            ),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _rowControllers.length,
                itemBuilder: (context, index) {
                  return WordRowItem(
                    controllers: _rowControllers[index],
                    onRemove: () => _removeRow(index),
                    showErrors: _showErrors,
                  );
                },
              ),
            ),
            CreateSetActionBar(
              onAddRow: _addRow,
              onBulkPaste: _handleBulkPaste,
            ),
          ],
        ),
      ),
    );
  }
}
