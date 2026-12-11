import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/domain/services/smart_paste_parser.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/paste_preview_summary.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class SmartPasteDialog extends StatefulWidget {
  const SmartPasteDialog({super.key});

  static Future<List<MapEntry<String, String>>> show(BuildContext context) async {
    final result = await showDialog<List<MapEntry<String, String>>>(
      context: context,
      builder: (ctx) => const SmartPasteDialog(),
    );
    return result ?? const [];
  }

  @override
  State<SmartPasteDialog> createState() => _SmartPasteDialogState();
}

class _SmartPasteDialogState extends State<SmartPasteDialog> {
  final TextEditingController _textController = TextEditingController();
  SmartPasteResult _result = SmartPasteParser.parse('');

  void _onTextChanged(String text) {
    setState(() => _result = SmartPasteParser.parse(text));
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return AlertDialog(
      scrollable: true,
      backgroundColor: AppTheme.surfaceNavy,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppTheme.borderNavy),
      ),
      title: Text(
        l10n.smartPasteTitle,
        style: const TextStyle(color: AppTheme.electricGold, fontWeight: FontWeight.bold),
      ),
      content: SizedBox(
        width: double.maxFinite,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _textController,
              onChanged: _onTextChanged,
              minLines: 4,
              maxLines: 8,
              style: const TextStyle(color: AppTheme.textMain),
              decoration: InputDecoration(
                hintText: l10n.smartPasteHint,
                hintStyle: const TextStyle(color: AppTheme.textDim),
                filled: true,
                fillColor: AppTheme.surfaceNavy.withValues(alpha: 0.5),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderNavy),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.borderNavy),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppTheme.electricGold),
                ),
              ),
            ),
            if (_textController.text.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              PastePreviewSummary(result: _result),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel, style: const TextStyle(color: AppTheme.textDim)),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.electricGold,
            foregroundColor: AppTheme.surfaceNavy,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: _result.pairs.isEmpty
              ? null
              : () => Navigator.pop(context, _result.pairs),
          child: Text(l10n.addWord),
        ),
      ],
    );
  }
}
