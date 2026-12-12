import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/library_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/library_book_card.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/library_empty_state.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/library_filter_bar.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/library_shimmer_card.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class LibraryScreen extends StatefulWidget {
  final bool isTab;

  const LibraryScreen({super.key, this.isTab = false});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LibraryProvider>().fetchBooks();
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: !widget.isTab,
          title: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              l10n.onlineLibraryTitle,
              style: const TextStyle(letterSpacing: 0.4),
            ),
          ),
          centerTitle: true,
          leading: widget.isTab
              ? null
              : IconButton(
                  icon: const Icon(LucideIcons.chevronLeft),
                  onPressed: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/');
                    }
                  },
                ),
        ),
        body: Column(
          children: [
            const LibraryFilterBar(),
          Expanded(
            child: Consumer<LibraryProvider>(
              builder: (context, provider, child) {
                if (provider.isLoading) {
                  return ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: 5,
                    itemBuilder: (context, index) => const LibraryShimmerCard(),
                  );
                }

                if (provider.error != null || provider.books.isEmpty) {
                  return LibraryEmptyState(
                    icon: provider.error != null ? LucideIcons.wifiOff : LucideIcons.searchX,
                    title: provider.error != null ? l10n.connectionError : l10n.noResultsFound,
                    message: !provider.isAvailable
                        ? l10n.libraryUnavailable
                        : provider.error != null
                            ? l10n.noInternetMessage
                            : l10n.noResultsFound,
                    buttonText: provider.error != null ? l10n.tryAgain : l10n.clearFilters,
                    onRetry: () {
                      if (provider.error != null) {
                        provider.fetchBooks();
                      } else {
                        provider.setSearchQuery('');
                        provider.setSelectedLang(null);
                        provider.setSelectedCategory(null);
                      }
                    },
                  );
                }

                return RefreshIndicator(
                  onRefresh: () => provider.fetchBooks(),
                  color: AppTheme.electricGold,
                  backgroundColor: AppTheme.darkNavy,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: provider.books.length,
                    itemBuilder: (context, index) {
                      return LibraryBookCard(book: provider.books[index]);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
}
