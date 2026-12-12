import 'package:flutter/material.dart';
import 'package:nayza_vocab/core/services/github_library_service.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:uuid/uuid.dart';

class LibraryProvider with ChangeNotifier {
  final GithubLibraryService _service;

  LibraryProvider({GithubLibraryService? service})
      : _service = service ?? GithubLibraryService();

  bool get isAvailable => true;

  List<Map<String, dynamic>> _books = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String? _selectedLang;
  String? _selectedCategory;
  final Set<String> _downloadingUnits = {};

  List<Map<String, dynamic>> get books => _books.where((book) {
        final matchesSearch = book['title']
            .toString()
            .toLowerCase()
            .contains(_searchQuery.toLowerCase());
        final matchesLang =
            _selectedLang == null || book['target_lang'] == _selectedLang;
        final matchesCategory =
            _selectedCategory == null || book['category'] == _selectedCategory;
        return matchesSearch && matchesLang && matchesCategory;
      }).toList();

  /// Looks in all loaded books, ignoring the current search and filters.
  Map<String, dynamic>? getBookById(String id) {
    return _books.where((b) => b['id'].toString() == id).firstOrNull;
  }

  List<String> get categories {
    final cats = _books
        .map((b) => b['category']?.toString())
        .where((c) => c != null && c.isNotEmpty)
        .cast<String>()
        .toSet()
        .toList();
    cats.sort();
    return cats;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get selectedLang => _selectedLang;
  String? get selectedCategory => _selectedCategory;

  bool isUnitDownloading(String unitId) => _downloadingUnits.contains(unitId);

  void _setUnitDownloading(String unitId, bool downloading) {
    if (downloading) {
      _downloadingUnits.add(unitId);
    } else {
      _downloadingUnits.remove(unitId);
    }
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setSelectedLang(String? lang) {
    _selectedLang = lang;
    notifyListeners();
  }

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  Future<void> fetchBooks() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _books = await _service.fetchCatalog();
    } catch (e, stack) {
      debugPrint('LibraryProvider: fetchBooks error: $e\n$stack');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<List<Map<String, dynamic>>> fetchUnits(String bookId) async {
    try {
      var book = getBookById(bookId);
      if (book == null) {
        await fetchBooks();
        book = getBookById(bookId);
      }
      if (book == null) return [];
      return await _service.fetchUnits(book);
    } catch (e, stack) {
      debugPrint('LibraryProvider: fetchUnits error: $e\n$stack');
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> fetchUnitWordsPreview(
    Map<String, dynamic> unitData,
  ) async {
    try {
      final words = await _service.fetchUnitWords(unitData);
      return words.take(20).toList();
    } catch (e) {
      debugPrint('LibraryProvider: preview error: $e');
      return [];
    }
  }

  Future<VocabSetModel?> downloadUnitAsSet(
    Map<String, dynamic> unitData, {
    String? targetLang,
  }) async {
    final unitId = unitData['id'].toString();
    _setUnitDownloading(unitId, true);

    try {
      final wordsList = await _service.fetchUnitWords(unitData);
      final newSetId = const Uuid().v4();
      final langCode = LanguageCodes.normalize(targetLang) ??
          targetLang ??
          LanguageCodes.fallback;

      final words = wordsList
          .map(
            (w) => WordModel(
              id: const Uuid().v4(),
              original: ((w['original'] as String?) ?? '').trim(),
              translation: ((w['translation'] as String?) ?? '').trim(),
              langCode: langCode,
              setId: newSetId,
              isDifficult: false,
              wrongAttempts: 0,
              correctAnswersCount: 0,
            ),
          )
          .toList();

      return VocabSetModel(
        id: newSetId,
        title: (unitData['title'] as String?) ?? '',
        words: words,
        createdAt: DateTime.now(),
        sourceUnitId: unitId,
      );
    } catch (e, stack) {
      debugPrint('Error downloading unit: $e\n$stack');
      return null;
    } finally {
      _setUnitDownloading(unitId, false);
    }
  }
}
