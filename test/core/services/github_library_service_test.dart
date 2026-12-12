import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nayza_vocab/core/services/github_library_service.dart';

void main() {
  group('GithubLibraryService', () {
    test('fetches catalog, book units, category units, and words', () async {
      final client = MockClient((request) async {
        final path = request.url.path;
        if (path.endsWith('/index.json') && !path.contains('categories')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'version': 1,
              'books': [
                {
                  'id': 'b1',
                  'title': 'Mabdaul Qiroat',
                  'target_lang': 'ar',
                  'type': 'book',
                  'path': 'arabic/mabda-ul-qiroat/1/book.json',
                  'base_dir': 'arabic/mabda-ul-qiroat/1',
                },
                {
                  'id': 'en-cats',
                  'title': 'English Categories',
                  'target_lang': 'en',
                  'type': 'categories',
                  'path': 'english/categories/index.json',
                  'base_dir': 'english/categories',
                },
              ],
            })),
            200,
          );
        }
        if (path.endsWith('/arabic/mabda-ul-qiroat/1/book.json')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'units': [
                {'id': 'u1', 'index': 1, 'title': '1-dars', 'wordCount': 1, 'file': 'unit_01.json'},
              ],
            })),
            200,
          );
        }
        if (path.endsWith('/english/categories/index.json')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'categories': [
                {'index': 1, 'category': 'family', 'title_uz': 'Oila', 'wordCount': 1, 'file': 'family.json'},
              ],
            })),
            200,
          );
        }
        if (path.endsWith('/family.json')) {
          return http.Response.bytes(
            utf8.encode(jsonEncode({
              'words': [
                {'original': 'father', 'translation': 'ota'},
              ],
            })),
            200,
          );
        }
        return http.Response('Not found', 404);
      });

      final service = GithubLibraryService(
        client: client,
        baseUrl: 'https://example.com',
      );

      final books = await service.fetchCatalog();
      expect(books.length, 2);

      final bookUnits = await service.fetchUnits(books[0]);
      expect(bookUnits.single['title'], '1-dars');

      final catUnits = await service.fetchUnits(books[1]);
      expect(catUnits.single['id'], 'en-cats:family');
      expect(catUnits.single['title'], 'Oila');

      final words = await service.fetchUnitWords(catUnits.single);
      expect(words.single['original'], 'father');
      expect(words.single['translation'], 'ota');
    });
  });
}
