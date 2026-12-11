import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/widgets/nayza_text_field.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/folder_selector_dropdown.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/language_selector_dropdown.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class CreateSetHeaderFields extends StatelessWidget {
  final TextEditingController titleController;
  final FocusNode titleFocusNode;
  final VoidCallback onTitleSubmitted;
  final bool showErrors;
  final String selectedLangCode;
  final ValueChanged<String> onLangChanged;
  final String? selectedFolderId;
  final ValueChanged<String?> onFolderChanged;

  const CreateSetHeaderFields({
    super.key,
    required this.titleController,
    required this.titleFocusNode,
    required this.onTitleSubmitted,
    required this.showErrors,
    required this.selectedLangCode,
    required this.onLangChanged,
    required this.selectedFolderId,
    required this.onFolderChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        children: [
          NayzaTextField(
            controller: titleController,
            focusNode: titleFocusNode,
            label: l10n.collectionNameLabel,
            hint: l10n.collectionNameHint,
            textInputAction: TextInputAction.next,
            onSubmitted: (_) => onTitleSubmitted(),
            autovalidateMode: showErrors
                ? AutovalidateMode.always
                : AutovalidateMode.disabled,
            validator: (v) =>
                (v ?? '').trim().isEmpty ? l10n.nameRequiredError : null,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: LanguageSelectorDropdown(
                  selectedLangCode: selectedLangCode,
                  onChanged: onLangChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FolderSelectorDropdown(
                  selectedFolderId: selectedFolderId,
                  onChanged: onFolderChanged,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
