import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';

class SetOptionsMenu extends StatelessWidget {
  final VoidCallback onPaste;
  final VoidCallback onEdit;
  final VoidCallback onShare;
  final VoidCallback onDelete;

  const SetOptionsMenu({
    super.key,
    required this.onPaste,
    required this.onEdit,
    required this.onShare,
    required this.onDelete,
  });

  PopupMenuItem<VoidCallback> _buildItem(
    IconData icon,
    String label,
    VoidCallback action, {
    bool isDanger = false,
  }) {
    return PopupMenuItem(
      value: action,
      child: Row(
        children: [
          Icon(
            icon,
            color: isDanger ? AppTheme.error : AppTheme.electricGold,
            size: 20,
          ),
          const SizedBox(width: 12),
          Text(
            label,
            style: TextStyle(color: isDanger ? AppTheme.error : AppTheme.textMain),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopupMenuButton<VoidCallback>(
      icon: const Icon(LucideIcons.moreVertical, color: AppTheme.electricGold),
      color: AppTheme.surfaceNavy,
      onSelected: (action) => action(),
      itemBuilder: (context) => [
        _buildItem(LucideIcons.clipboardPaste, l10n.smartPasteTitle, onPaste),
        _buildItem(LucideIcons.edit3, l10n.rename, onEdit),
        _buildItem(LucideIcons.share2, l10n.share, onShare),
        _buildItem(LucideIcons.trash2, l10n.delete, onDelete, isDanger: true),
      ],
    );
  }
}
