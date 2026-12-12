import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/library_provider.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class LibraryFilterBar extends StatefulWidget {
  const LibraryFilterBar({super.key});

  @override
  State<LibraryFilterBar> createState() => _LibraryFilterBarState();
}

class _LibraryFilterBarState extends State<LibraryFilterBar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(
      text: context.read<LibraryProvider>().searchQuery,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _buildLangChip(BuildContext context, String? value, String label) {
    final provider = context.read<LibraryProvider>();
    final isSelected = provider.selectedLang == value;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        selected: isSelected,
        showCheckmark: false,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        onSelected: (_) => provider.setSelectedLang(value),
        selectedColor: AppTheme.electricGold.withValues(alpha: 0.2),
        backgroundColor: AppTheme.darkNavy,
        labelStyle: TextStyle(color: isSelected ? AppTheme.electricGold : AppTheme.textDim),
        side: BorderSide(color: isSelected ? AppTheme.electricGold : AppTheme.borderNavy),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LibraryProvider>();
    final l10n = AppLocalizations.of(context)!;

    if (provider.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
      _searchController.clear();
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceNavy.withValues(alpha: 0.5),
        border: const Border(bottom: BorderSide(color: AppTheme.borderNavy)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _searchController,
            onChanged: provider.setSearchQuery,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: l10n.searchHint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              prefixIcon: const Icon(LucideIcons.search, size: 18),
              prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 38),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(LucideIcons.x, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        provider.setSearchQuery('');
                      },
                    )
                  : null,
              filled: true,
              fillColor: AppTheme.darkNavy,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildLangChip(context, null, l10n.all),
                _buildLangChip(context, 'en', l10n.englishLang),
                _buildLangChip(context, 'ru', l10n.russianLang),
                _buildLangChip(context, 'ar', l10n.arabicLang),
                _buildLangChip(context, 'de', l10n.germanLang),
                _buildLangChip(context, 'ko', l10n.koreanLang),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
