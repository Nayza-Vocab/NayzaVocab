import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class FolderCard extends StatelessWidget {
  final FolderModel folder;
  final VoidCallback? onLongPress;

  const FolderCard({
    super.key,
    required this.folder,
    this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final setsCount = context.select<VocabSetProvider, int>(
      (provider) => provider.getSetsByFolder(folder.id).length,
    );

    final isDifficult = folder.id == 'difficult';
    final isSpecial = isDifficult || folder.id == 'uncategorized';
    final iconColor = isDifficult ? AppTheme.error : AppTheme.electricGold;
    final iconData = isDifficult ? LucideIcons.flame : LucideIcons.folder;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Material(
        color: AppTheme.surfaceNavy,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          onTap: () {
            if (isDifficult) {
              context.pushNamed('difficult-words');
              return;
            }
            context.pushNamed('folder-details', pathParameters: {'id': folder.id});
          },
          onLongPress: isSpecial ? null : onLongPress,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 14, 8, 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppTheme.borderNavy, width: 1.2),
            ),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: iconColor.withValues(alpha: 0.3)),
                  ),
                  child: Icon(iconData, color: iconColor, size: 22),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        folder.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppTheme.textMain,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.setsCountLabel(setsCount),
                        style: const TextStyle(color: AppTheme.textDim, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                if (!isSpecial && onLongPress != null)
                  IconButton(
                    icon: const Icon(LucideIcons.moreVertical, color: AppTheme.textDim, size: 20),
                    tooltip: l10n.rename,
                    onPressed: onLongPress,
                    constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                  )
                else
                  const Padding(
                    padding: EdgeInsets.all(12),
                    child: Icon(LucideIcons.chevronRight, color: AppTheme.textDim, size: 18),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
