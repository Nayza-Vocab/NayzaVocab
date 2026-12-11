import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:nayza_vocab/core/utils/language_codes.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/vocab_set_model.dart';
import 'package:nayza_vocab/features/vocabulary/data/models/word_model.dart';
import 'package:uuid/uuid.dart';

class LibraryProvider with ChangeNotifier {
  final SupabaseClient? _supabase = _findClient();

  /// Null when Supabase is not configured (no .env) or failed to start.
  static SupabaseClient? _findClient() {
    try {
      return Supabase.instance.client;
    } catch (e) {
      debugPrint('LibraryProvider: Supabase is not available: $e');
      return null;
    }
  }

  bool get isAvailable => _supabase != null;

  List<Map<String, dynamic>> _books = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String? _selectedLang;
  String? _selectedCategory;
  
  // Yuklanayotgan unitlar ID-larini saqlaymiz
  final Set<String> _downloadingUnits = {};

  List<Map<String, dynamic>> get books => _books.where((book) {
    final matchesSearch = book['title'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
    final matchesLang = _selectedLang == null || book['target_lang'] == _selectedLang;
    final matchesCategory = _selectedCategory == null || book['category'] == _selectedCategory;
    return matchesSearch && matchesLang && matchesCategory;
  }).toList();

  /// Looks in all loaded books, ignoring the current search and filters.
  Map<String, dynamic>? getBookById(String id) {
    return _books.where((b) => b['id'].toString() == id).firstOrNull;
  }

  List<String> get categories {
    final cats = _books.map((b) => b['category']?.toString()).whereType<String>().toSet().toList();
    return cats;
  }

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get searchQuery => _searchQuery;
  String? get selectedLang => _selectedLang;
  String? get selectedCategory => _selectedCategory;
  bool isUnitDownloading(String unitId) => _downloadingUnits.contains(unitId);

  void setSelectedCategory(String? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void _setUnitDownloading(String unitId, bool value) {
    if (value) {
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

  Future<void> fetchBooks() async {
    final client = _supabase;
    if (client == null) {
      _error = 'Supabase is not configured';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await client
          .from('books')
          .select('*, units(id)')
          .order('created_at', ascending: false);
      
      _books = List<Map<String, dynamic>>.from(response).map((book) {
        int count = 0;
        if (book['units'] != null && book['units'] is List) {
          count = (book['units'] as List).length;
        }
        return {
          ...book,
          'unitsCount': count,
        };
      }).toList();
    } catch (e, stack) {
      debugPrint('LibraryProvider: fetchBooks error: $e\n$stack');
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Kitobga tegishli unitlarni olish va so'zlar sonini hisoblash
  Future<List<Map<String, dynamic>>> fetchUnits(String bookId) async {
    final client = _supabase;
    if (client == null) return [];

    try {
      // 'count' bilan birga select qilyapmiz (Relationship mavjud bo'lishi kerak)
      final response = await client
          .from('units')
          .select('*, words(count)')
          .eq('book_id', bookId)
          .order('index', ascending: true);
      
      return List<Map<String, dynamic>>.from(response).map((unit) {
        // Supabase words count formatini to'g'irlaymiz
        final count = (unit['words'] as List).isNotEmpty 
            ? (unit['words'][0]['count'] ?? 0) 
            : 0;
        return {
          ...unit,
          'wordCount': count,
        };
      }).toList();
    } catch (e, stack) {
      debugPrint('LibraryProvider: fetchUnits error: $e\n$stack');
      return [];
    }
  }

  /// Unit ichidagi so'zlarni yuklab olish va VocabSetModel-ga o'tkazish
  Future<VocabSetModel?> downloadUnitAsSet(
    Map<String, dynamic> unitData, {
    String? targetLang,
  }) async {
    final client = _supabase;
    if (client == null) return null;

    final unitId = unitData['id'].toString();
    _setUnitDownloading(unitId, true);
    
    try {
      final wordsResponse = await client
          .from('words')
          .select()
          .eq('unit_id', unitId);
      
      final wordsList = List<Map<String, dynamic>>.from(wordsResponse);
      final newSetId = const Uuid().v4();
      final langCode = LanguageCodes.normalize(targetLang) ??
          targetLang ??
          LanguageCodes.fallback;

      final words = wordsList.map((w) => WordModel(
        id: const Uuid().v4(),
        original: ((w['original'] as String?) ?? '').trim(),
        translation: ((w['translation'] as String?) ?? '').trim(),
        langCode: langCode,
        setId: newSetId,
        isDifficult: false,
        wrongAttempts: 0,
        correctAnswersCount: 0,
      )).toList();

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
