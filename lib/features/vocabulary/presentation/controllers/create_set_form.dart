import 'package:flutter/widgets.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/word_row_controllers.dart';

/// Text of the new set: its name and word rows. Notifies on every change.
class CreateSetForm extends ChangeNotifier {
  static const int _initialRowCount = 3;

  final TextEditingController titleController = TextEditingController();
  final FocusNode titleFocusNode = FocusNode();
  final List<WordRowControllers> _rows = [];

  CreateSetForm() {
    titleController.addListener(notifyListeners);
    for (int i = 0; i < _initialRowCount; i++) {
      _rows.add(_listenTo(WordRowControllers()));
    }
  }

  List<WordRowControllers> get rows => List.unmodifiable(_rows);
  String get title => titleController.text.trim();
  int get wordCount => _rows.where((r) => r.isComplete).length;
  int get incompleteCount => _rows.where((r) => r.isIncomplete).length;
  int get firstIncompleteIndex => _rows.indexWhere((r) => r.isIncomplete);
  bool get hasContent => title.isNotEmpty || _rows.any((r) => !r.isEmpty);

  WordRowControllers addRow() {
    final row = _listenTo(WordRowControllers());
    _rows.add(row);
    notifyListeners();
    return row;
  }

  /// The last row stays, so that there is always a place to type.
  void removeRow(WordRowControllers row) {
    if (_rows.length <= 1 || !_rows.remove(row)) return;
    notifyListeners();
    _disposeLater(row);
  }

  /// Adds pasted words; empty rows are dropped.
  void addPairs(List<MapEntry<String, String>> pairs) {
    final emptyRows = _rows.where((r) => r.isEmpty).toList();
    _rows
      ..removeWhere((r) => r.isEmpty)
      ..addAll(
        pairs.map(
          (p) => _listenTo(
            WordRowControllers(original: p.key, translation: p.value),
          ),
        ),
      );
    notifyListeners();
    emptyRows.forEach(_disposeLater);
  }

  List<WordModel> toWords(String langCode) {
    return _rows
        .where((r) => r.isComplete)
        .map((r) => r.toWord(langCode))
        .toList();
  }

  WordRowControllers _listenTo(WordRowControllers row) {
    row.original.addListener(notifyListeners);
    row.translation.addListener(notifyListeners);
    return row;
  }

  /// The row's text fields still use the controllers until the next frame.
  void _disposeLater(WordRowControllers row) {
    WidgetsBinding.instance.addPostFrameCallback((_) => row.dispose());
  }

  @override
  void dispose() {
    titleController.dispose();
    titleFocusNode.dispose();
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }
}
