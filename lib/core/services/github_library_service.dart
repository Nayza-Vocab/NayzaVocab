import 'dart:convert';

import 'package:http/http.dart' as http;

/// Fetches books, units, and word lists from the public GitHub repository
/// (`Nayza-Vocab/Books`) using plain HTTP GET requests.
class GithubLibraryService {
  static const String defaultBaseUrl =
      'https://raw.githubusercontent.com/Nayza-Vocab/Books/main';
  static const Duration _timeout = Duration(seconds: 12);

  final http.Client _client;
  final String baseUrl;

  GithubLibraryService({
    http.Client? client,
    this.baseUrl = defaultBaseUrl,
  }) : _client = client ?? http.Client();

  Future<Map<String, dynamic>> _getJson(String relativePath) async {
    final clean = relativePath.startsWith('/')
        ? relativePath.substring(1)
        : relativePath;
    final uri = Uri.parse('$baseUrl/$clean');
    final response = await _client.get(uri).timeout(_timeout);
    if (response.statusCode != 200) {
      throw Exception('HTTP ${response.statusCode} for $clean');
    }
    return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  }

  Future<List<Map<String, dynamic>>> fetchCatalog() async {
    final json = await _getJson('index.json');
    final raw = json['books'] as List<dynamic>? ?? const [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<List<Map<String, dynamic>>> fetchUnits(
    Map<String, dynamic> book,
  ) async {
    final path = book['path'] as String? ?? '';
    final baseDir = book['base_dir'] as String? ?? '';
    if (path.isEmpty) return const [];

    final json = await _getJson(path);
    final isCategories = book['type'] == 'categories';
    final raw = (isCategories ? json['categories'] : json['units'])
            as List<dynamic>? ??
        const [];

    return raw.map((item) {
      final map = Map<String, dynamic>.from(item as Map);
      if (isCategories) {
        final slug = map['category']?.toString() ?? '';
        return <String, dynamic>{
          'id': '${book['id']}:$slug',
          'index': map['index'] ?? 0,
          'title': map['title_uz'] ?? map['title'] ?? slug,
          'wordCount': map['wordCount'] ?? 0,
          'file': map['file'] ?? '',
          'base_dir': baseDir,
        };
      }
      return <String, dynamic>{
        ...map,
        'base_dir': baseDir,
      };
    }).toList();
  }

  Future<List<Map<String, dynamic>>> fetchUnitWords(
    Map<String, dynamic> unit,
  ) async {
    final baseDir = unit['base_dir'] as String? ?? '';
    final file = unit['file'] as String? ?? '';
    if (file.isEmpty) return const [];

    final relativePath = baseDir.isEmpty ? file : '$baseDir/$file';
    final json = await _getJson(relativePath);
    final raw = json['words'] as List<dynamic>? ?? const [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }
}
