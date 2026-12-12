import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/core/widgets/mute_button.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/folder_model.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/create_or_rename_folder_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/delete_folder_dialog.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/folder_options_sheet.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/dashboard_action_buttons.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/dashboard_recent_sets.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/dashboard_search_results.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/dashboard_stats_card.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/difficult_words_banner.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/folder_card.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  Timer? _debounce;

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _searchQuery = query);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _showFolderOptions(BuildContext context, FolderModel folder) {
    FolderOptionsSheet.show(
      context: context,
      folder: folder,
      onRename: () => CreateOrRenameFolderDialog.show(
        context,
        folderId: folder.id,
        initialTitle: folder.title,
      ),
      onDelete: () => DeleteFolderDialog.show(context, folder),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vocabSetProvider = context.watch<VocabSetProvider>();
    final l10n = AppLocalizations.of(context)!;

    final folders = vocabSetProvider.folders;
    final uncategorizedSets = vocabSetProvider.getSetsByFolder(null);
    final isSearching = _searchQuery.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          const MuteButton(),
          IconButton(
            icon: const Icon(LucideIcons.folderPlus, color: AppTheme.electricGold),
            tooltip: l10n.createFolder,
            onPressed: () => CreateOrRenameFolderDialog.show(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: l10n.searchAllHint,
                prefixIcon: const Icon(LucideIcons.search, color: AppTheme.textDim),
                suffixIcon: isSearching
                    ? IconButton(
                        icon: const Icon(LucideIcons.x, size: 20),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = '');
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
              ),
            ),
          ),
          if (isSearching)
            DashboardSearchResults(
              query: _searchQuery,
              provider: vocabSetProvider,
              onFolderOptions: (folder) => _showFolderOptions(context, folder),
            )
          else ...[
            DashboardStatsCard(provider: vocabSetProvider),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
              child: DifficultWordsBanner(provider: vocabSetProvider),
            ),
            const DashboardActionButtons(),
            DashboardRecentSets(provider: vocabSetProvider),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                l10n.myCollectionsHeader,
                style: const TextStyle(
                  color: AppTheme.textDim,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  fontSize: 13,
                ),
              ),
            ),
            if (folders.isEmpty && uncategorizedSets.isEmpty)
              Padding(
                padding: const EdgeInsets.all(32.0),
                child: Center(
                  child: Text(
                    l10n.noCollections,
                    style: const TextStyle(color: AppTheme.textDim),
                  ),
                ),
              )
            else ...[
              ...folders.map(
                (folder) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: FolderCard(
                    folder: folder,
                    onLongPress: () => _showFolderOptions(context, folder),
                  ),
                ),
              ),
              if (uncategorizedSets.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: FolderCard(
                    folder: FolderModel(
                      id: 'uncategorized',
                      title: l10n.noFolder,
                      createdAt: DateTime.now(),
                    ),
                  ),
                ),
            ],
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.pushNamed('create-set'),
        backgroundColor: AppTheme.electricGold,
        tooltip: l10n.create,
        child: const Icon(LucideIcons.plus, color: AppTheme.darkNavy),
      ),
    );
  }
}
