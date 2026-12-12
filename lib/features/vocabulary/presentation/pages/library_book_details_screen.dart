import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:nayza_vocab/core/theme/app_theme.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/controllers/library_installer.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/dialogs/library_unit_preview_sheet.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/library_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/provider/vocab_set_provider.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/book_details_header.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/library_empty_state.dart';
import 'package:nayza_vocab/features/vocabulary/presentation/widgets/library_unit_item.dart';
import 'package:nayza_vocab/l10n/generated/app_localizations.dart';
import 'package:provider/provider.dart';

class BookDetailsScreen extends StatefulWidget {
  final String bookId;
  const BookDetailsScreen({super.key, required this.bookId});

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  List<Map<String, dynamic>> _units = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUnits();
  }

  Future<void> _loadUnits() async {
    final library = context.read<LibraryProvider>();
    final units = await library.fetchUnits(widget.bookId);
    // Books are missing when the page is opened by a direct link.
    if (library.getBookById(widget.bookId) == null) await library.fetchBooks();
    if (!mounted) return;
    setState(() {
      _units = units;
      _isLoading = false;
    });
  }

  void _retry() {
    setState(() => _isLoading = true);
    _loadUnits();
  }

  Future<void> _download(
    LibraryInstaller installer,
    List<Map<String, dynamic>> units,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final missing = units.where((u) => !installer.isInstalled(u)).toList();

    if (missing.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.installed)));
      return;
    }

    messenger.showSnackBar(SnackBar(content: Text(l10n.downloading)));
    final saved = await installer.install(missing);
    final isComplete = saved == missing.length;

    messenger
      ..clearSnackBars()
      ..showSnackBar(SnackBar(
        content: Text(_resultMessage(l10n, saved, missing.length)),
        backgroundColor: isComplete ? AppTheme.success.withValues(alpha: 0.9) : null,
      ));
  }

  String _resultMessage(AppLocalizations l10n, int saved, int total) {
    if (saved == 0) return l10n.noInternetMessage;
    if (saved < total) return l10n.downloadPartial(saved, total);
    return l10n.importSuccess(saved);
  }

  @override
  Widget build(BuildContext context) {
    final book = context.watch<LibraryProvider>().getBookById(widget.bookId);
    final bookTitle = book?['title'] as String? ?? '';

    return PopScope(
      canPop: context.canPop(),
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.goNamed('online-library');
          }
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            bookTitle.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          leading: IconButton(
            icon: const Icon(LucideIcons.chevronLeft),
            onPressed: () {
              if (context.canPop()) {
                context.pop();
              } else {
                context.goNamed('online-library');
              }
            },
          ),
        ),
        body: _buildBody(book, bookTitle),
      ),
    );
  }

  Widget _buildBody(Map<String, dynamic>? book, String bookTitle) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppTheme.electricGold));
    }
    if (book == null || _units.isEmpty) {
      final l10n = AppLocalizations.of(context)!;
      return LibraryEmptyState(
        icon: LucideIcons.wifiOff,
        title: l10n.connectionError,
        message: l10n.noInternetMessage,
        buttonText: l10n.tryAgain,
        onRetry: _retry,
      );
    }

    final vocab = context.watch<VocabSetProvider>();
    final installer = LibraryInstaller(
      library: context.read<LibraryProvider>(),
      vocab: vocab,
      bookTitle: bookTitle,
      targetLang: book['target_lang'] as String?,
    );

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: BookDetailsHeader(
            book: book,
            unitsCount: _units.length,
            onDownloadAll: () => _download(installer, _units),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.all(16),
          sliver: SliverList.builder(
            itemCount: _units.length,
            itemBuilder: (context, index) {
              final unit = _units[index];
              final unitId = unit['id']?.toString();
              final installed = installer.isInstalled(unit);
              return LibraryUnitItem(
                unit: unit,
                isInstalled: installed,
                onDownload: () => _download(installer, [unit]),
                onTap: () {
                  if (installed && unitId != null) {
                    final match = vocab.vocabSets.where((s) => s.sourceUnitId == unitId).firstOrNull;
                    if (match != null) {
                      context.pushNamed('set-details', pathParameters: {'id': match.id});
                      return;
                    }
                  }
                  LibraryUnitPreviewSheet.show(
                    context,
                    unit: unit,
                    onDownload: () => _download(installer, [unit]),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
