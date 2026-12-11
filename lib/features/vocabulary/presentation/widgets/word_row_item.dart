import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/nayza_text_field.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/word_row_controllers.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class WordRowItem extends StatelessWidget {
  final WordRowControllers controllers;
  final VoidCallback onRemove;

  /// Called when the keyboard button is pressed in the translation field.
  final VoidCallback onSubmitted;
  final bool isOriginalRtl;

  /// Marks the missing field of a half-filled row.
  final bool showErrors;

  const WordRowItem({
    super.key,
    required this.controllers,
    required this.onRemove,
    required this.onSubmitted,
    this.isOriginalRtl = false,
    this.showErrors = false,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final autovalidateMode =
        showErrors ? AutovalidateMode.always : AutovalidateMode.disabled;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: NayzaTextField(
              controller: controllers.original,
              focusNode: controllers.focusNode,
              isRtl: isOriginalRtl,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) =>
                  controllers.translationFocusNode.requestFocus(),
              label: l10n.wordPlaceholder,
              hint: l10n.wordPlaceholder,
              autovalidateMode: autovalidateMode,
              validator: (_) =>
                  controllers.isIncomplete && !controllers.hasOriginal
                      ? l10n.fieldRequired
                      : null,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: NayzaTextField(
              controller: controllers.translation,
              focusNode: controllers.translationFocusNode,
              isRtl: Directionality.of(context) == TextDirection.rtl,
              textInputAction: TextInputAction.next,
              onSubmitted: (_) => onSubmitted(),
              label: l10n.translationPlaceholder,
              hint: l10n.translationPlaceholder,
              autovalidateMode: autovalidateMode,
              validator: (_) =>
                  controllers.isIncomplete && !controllers.hasTranslation
                      ? l10n.fieldRequired
                      : null,
            ),
          ),
          IconButton(
            onPressed: onRemove,
            tooltip: l10n.delete,
            icon: const Icon(LucideIcons.trash2, color: AppTheme.error, size: 20),
          ),
        ],
      ),
    );
  }
}
