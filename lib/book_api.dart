import 'dart:convert';

import 'package:http/http.dart' as http;

class Book {
  Book({required this.id, required this.title, required this.author, this.year, this.coverId});

  final String id; // for example OL27482W
  final String title;
  final String author;
  final int? year;
  final int? coverId;

  String? get coverUrl =>
      coverId == null ? null : 'https://covers.openlibrary.org/b/id/$coverId-M.jpg';

  factory Book.fromJson(Map<String, dynamic> json) {
    final authors = json['author_name'] as List?;
    return Book(
      id: (json['key'] as String).replaceFirst('/works/', ''),
      title: json['title'] as String,
      author: authors == null ? 'Unknown' : authors.first as String,
      year: json['first_publish_year'] as int?,
      coverId: json['cover_i'] as int?,
    );
  }
}

/// Book information from Open Library (https://openlibrary.org/developers/api).
/// It is free and needs no key.
class BookApi {
  static const _fields = 'key,title,author_name,first_publish_year,cover_i';

  static Future<Map<String, dynamic>> _get(String path, [Map<String, String>? query]) async {
    final response = await http.get(Uri.https('openlibrary.org', path, query));
    if (response.statusCode != 200) throw Exception('Open Library: ${response.statusCode}');
    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  static List<Book> _toBooks(List json) => [for (final book in json) Book.fromJson(book)];

  /// The books people read the most today.
  static Future<List<Book>> recommendations() async {
    final json = await _get('/trending/daily.json', {'limit': '10'});
    return _toBooks(json['works']);
  }

  static Future<List<Book>> search(String text) async {
    final json = await _get('/search.json', {'q': text, 'limit': '20', 'fields': _fields});
    return _toBooks(json['docs']);
  }

  /// The books with these ids, in the same order.
  static Future<List<Book>> booksByIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final keys = ids.map((id) => '"/works/$id"').join(' OR ');
    final json = await _get('/search.json', {
      'q': 'key:($keys)',
      'limit': '${ids.length}',
      'fields': _fields,
    });
    final books = _toBooks(json['docs']);
    books.sort((a, b) => ids.indexOf(a.id).compareTo(ids.indexOf(b.id)));
    return books;
  }

  static Future<String> synopsis(String id) async {
    final json = await _get('/works/$id.json');
    // The description is either a text or an object that contains the text.
    final description = json['description'];
    final text = description is Map ? description['value'] : description;
    return (text as String? ?? 'No synopsis').replaceAll('*', '');
  }
}
