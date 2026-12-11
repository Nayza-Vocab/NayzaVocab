import 'package:flutter/material.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:uuid/uuid.dart';

class WordRowControllers {
  final TextEditingController original;
  final TextEditingController translation;
  final FocusNode focusNode = FocusNode();
  final FocusNode translationFocusNode = FocusNode();

  WordRowControllers({String original = '', String translation = ''})
      : original = TextEditingController(text: original),
        translation = TextEditingController(text: translation);

  bool get hasOriginal => original.text.trim().isNotEmpty;
  bool get hasTranslation => translation.text.trim().isNotEmpty;
  bool get isEmpty => !hasOriginal && !hasTranslation;

  bool get isComplete => hasOriginal && hasTranslation;

  /// Only one of the two fields is filled in.
  bool get isIncomplete => hasOriginal != hasTranslation;

  WordModel toWord(String langCode) {
    return WordModel(
      id: const Uuid().v4(),
      original: original.text.trim(),
      translation: translation.text.trim(),
      langCode: langCode,
    );
  }

  void dispose() {
    original.dispose();
    translation.dispose();
    focusNode.dispose();
    translationFocusNode.dispose();
  }
}
