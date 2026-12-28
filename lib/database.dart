import 'dart:typed_data';

import 'package:sqflite/sqflite.dart';

class User {
  User({required this.id, required this.username, this.avatar});

  final int id;
  final String username;
  final Uint8List? avatar;

  factory User.fromRow(Map<String, Object?> row) => User(
    id: row['id'] as int,
    username: row['username'] as String,
    avatar: row['avatar'] as Uint8List?,
  );
}

/// What the user has marked on one book.
class BookMarks {
  BookMarks({this.shelf = false, this.readlist = false, this.liked = false, this.rating = 0});

  bool shelf;
  bool readlist;
  bool liked;
  int rating; // 0 means not rated
}

/// The local database. It holds the users and, for each user, the ids of the
/// books they marked. Everything else about a book comes from the API.
class AppDatabase {
  static late Database _db;
  static User? currentUser;

  static Future<void> open() async {
    _db = await openDatabase(
      'shelfmaid.db',
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
        CREATE TABLE users(
          id INTEGER PRIMARY KEY,
          username TEXT UNIQUE,
          password TEXT,
          avatar BLOB,
          signed_in INTEGER)''');
        await db.execute('''
        CREATE TABLE user_books(
          user_id INTEGER,
          book_id TEXT,
          shelf INTEGER,
          readlist INTEGER,
          liked INTEGER,
          rating INTEGER,
          PRIMARY KEY (user_id, book_id))''');
      },
    );
    await _loadCurrentUser();
  }

  // ---------- Users ----------

  static Future<void> _loadCurrentUser() async {
    final rows = await _db.query('users', where: 'signed_in = 1');
    currentUser = rows.isEmpty ? null : User.fromRow(rows.first);
  }

  /// Returns false if the username is taken.
  static Future<bool> register(String username, String password) async {
    if (await _isTaken(username)) return false;
    await _db.insert('users', {'username': username, 'password': password, 'signed_in': 1});
    await _loadCurrentUser();
    return true;
  }

  /// Returns false if the username or the password is wrong.
  static Future<bool> signIn(String username, String password) async {
    final rows = await _db.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (rows.isEmpty) return false;
    await _db.update('users', {'signed_in': 1}, where: 'id = ?', whereArgs: [rows.first['id']]);
    await _loadCurrentUser();
    return true;
  }

  static Future<void> signOut() async {
    await _db.update('users', {'signed_in': 0});
    currentUser = null;
  }

  /// Returns false if the username is taken.
  static Future<bool> updateUsername(String username) async {
    if (username != currentUser!.username && await _isTaken(username)) return false;
    await _updateUser({'username': username});
    return true;
  }

  static Future<void> updatePassword(String password) => _updateUser({'password': password});

  static Future<void> updateAvatar(Uint8List image) => _updateUser({'avatar': image});

  static Future<void> _updateUser(Map<String, Object?> columns) async {
    await _db.update('users', columns, where: 'id = ?', whereArgs: [currentUser!.id]);
    await _loadCurrentUser();
  }

  /// The other users whose name contains the text.
  static Future<List<User>> searchUsers(String text) async {
    final rows = await _db.query(
      'users',
      where: 'username LIKE ? AND id != ?',
      whereArgs: ['%$text%', currentUser!.id],
    );
    return [for (final row in rows) User.fromRow(row)];
  }

  static Future<bool> _isTaken(String username) async {
    final rows = await _db.query('users', where: 'username = ?', whereArgs: [username]);
    return rows.isNotEmpty;
  }

  // ---------- Marked books ----------

  static Future<BookMarks> getMarks(String bookId) async {
    final rows = await _db.query(
      'user_books',
      where: 'user_id = ? AND book_id = ?',
      whereArgs: [currentUser!.id, bookId],
    );
    if (rows.isEmpty) return BookMarks();
    return BookMarks(
      shelf: rows.first['shelf'] == 1,
      readlist: rows.first['readlist'] == 1,
      liked: rows.first['liked'] == 1,
      rating: rows.first['rating'] as int,
    );
  }

  static Future<void> saveMarks(String bookId, BookMarks marks) async {
    await _db.insert('user_books', {
      'user_id': currentUser!.id,
      'book_id': bookId,
      'shelf': marks.shelf ? 1 : 0,
      'readlist': marks.readlist ? 1 : 0,
      'liked': marks.liked ? 1 : 0,
      'rating': marks.rating,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<String>> shelfIds(int userId) => _bookIds(userId, 'shelf = 1');

  static Future<List<String>> readlistIds(int userId) => _bookIds(userId, 'readlist = 1');

  static Future<List<String>> likedIds(int userId) => _bookIds(userId, 'liked = 1');

  /// Highest rating first.
  static Future<List<String>> ratedIds(int userId) =>
      _bookIds(userId, 'rating > 0', orderBy: 'rating DESC');

  static Future<List<String>> _bookIds(int userId, String condition, {String? orderBy}) async {
    final rows = await _db.query(
      'user_books',
      where: 'user_id = ? AND $condition',
      whereArgs: [userId],
      orderBy: orderBy,
    );
    return [for (final row in rows) row['book_id'] as String];
  }
}
