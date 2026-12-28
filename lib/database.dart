import 'dart:math';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' hide User;
import 'package:firebase_core/firebase_core.dart';

class User {
  User({required this.id, required this.username, this.avatar});

  final String id;
  final String username;
  final Uint8List? avatar;

  factory User.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) => User(
    id: doc.id,
    username: doc['username'] as String,
    avatar: (doc.data()!['avatar'] as Blob?)?.bytes,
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

class _UsernameTaken implements Exception {}

/// The online database. Firebase Authentication keeps the passwords and
/// Firestore keeps everything else:
///
///   users/{user id}                  username, usernameLower, avatar
///   users/{user id}/books/{book id}  shelf, readlist, liked, rating
///   usernames/{username}             uid, email
///
/// Everything else about a book comes from the API. firestore.rules decides who
/// can read and write what.
///
/// The methods that return a String? return an error message, or null if they
/// succeeded.
class AppDatabase {
  static FirebaseAuth get _auth => FirebaseAuth.instance;
  static FirebaseFirestore get _db => FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  /// The document that reserves a username. Capitals make no difference.
  static DocumentReference<Map<String, dynamic>> _reservation(String username) =>
      _db.collection('usernames').doc(username.toLowerCase());

  static User? currentUser;

  static Future<void> open() async {
    await Firebase.initializeApp();
    try {
      await _loadCurrentUser();
    } on FirebaseException {
      // No connection and nothing saved on the phone: show the sign-in screen.
    }
  }

  // ---------- Users ----------

  static Future<void> _loadCurrentUser() async {
    currentUser = null;
    final account = _auth.currentUser;
    if (account == null) return;
    final doc = await _users.doc(account.uid).get();
    if (doc.exists) currentUser = User.fromDoc(doc);
  }

  static Future<String?> register(String username, String password) async {
    final error = _checkUsername(username) ?? _checkPassword(password);
    if (error != null) return error;
    try {
      if ((await _reservation(username).get()).exists) return 'Username is taken';

      // Firebase needs an email, so the app makes one up. The user never sees it.
      final email = '${_randomId()}@shelfmaid.firebaseapp.com';
      final account = (await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      )).user!;
      try {
        await _db.runTransaction((transaction) async {
          final reservation = _reservation(username);
          if ((await transaction.get(reservation)).exists) throw _UsernameTaken();
          transaction.set(reservation, {'uid': account.uid, 'email': email});
          transaction.set(_users.doc(account.uid), {
            'username': username,
            'usernameLower': username.toLowerCase(),
          });
        });
      } catch (_) {
        // Do not leave behind an account without a profile.
        await account.delete();
        rethrow;
      }
      await _loadCurrentUser();
      return null;
    } on _UsernameTaken {
      return 'Username is taken';
    } on FirebaseException catch (e) {
      return _message(e);
    }
  }

  static Future<String?> signIn(String username, String password) async {
    const wrong = 'Wrong username or password';
    if (_checkUsername(username) != null || password.isEmpty) return wrong;
    try {
      final reservation = await _reservation(username).get();
      if (!reservation.exists) return wrong;
      await _auth.signInWithEmailAndPassword(
        email: reservation['email'] as String,
        password: password,
      );
      await _loadCurrentUser();
      return currentUser == null ? wrong : null;
    } on FirebaseException catch (e) {
      return _isWrongPassword(e) ? wrong : _message(e);
    }
  }

  static Future<void> signOut() async {
    await _auth.signOut();
    currentUser = null;
  }

  static Future<String?> updateUsername(String username) async {
    final error = _checkUsername(username);
    if (error != null) return error;
    try {
      final user = currentUser!;
      final oldReservation = _reservation(user.username);
      final newReservation = _reservation(username);
      await _db.runTransaction((transaction) async {
        if (newReservation.id != oldReservation.id) {
          if ((await transaction.get(newReservation)).exists) throw _UsernameTaken();
          transaction.set(newReservation, {'uid': user.id, 'email': _auth.currentUser!.email});
          transaction.delete(oldReservation);
        }
        transaction.update(_users.doc(user.id), {
          'username': username,
          'usernameLower': username.toLowerCase(),
        });
      });
      await _loadCurrentUser();
      return null;
    } on _UsernameTaken {
      return 'Username is taken';
    } on FirebaseException catch (e) {
      return _message(e);
    }
  }

  /// Firebase asks for the current password before it changes it.
  static Future<String?> updatePassword(String current, String password) async {
    final error = _checkPassword(password);
    if (error != null) return error;
    try {
      final account = _auth.currentUser!;
      await account.reauthenticateWithCredential(
        EmailAuthProvider.credential(email: account.email!, password: current),
      );
      await account.updatePassword(password);
      return null;
    } on FirebaseException catch (e) {
      return _isWrongPassword(e) ? 'Wrong current password' : _message(e);
    }
  }

  static Future<String?> updateAvatar(Uint8List image) async {
    // A Firestore document can hold up to 1 MB.
    if (image.length > 700 * 1024) return 'Image is too large';
    try {
      // A transaction fails without a connection, a plain update would wait.
      await _db.runTransaction((transaction) async {
        transaction.update(_users.doc(currentUser!.id), {'avatar': Blob(image)});
      });
      await _loadCurrentUser();
      return null;
    } on FirebaseException catch (e) {
      return _message(e);
    }
  }

  /// The other users whose name starts with the text.
  static Future<List<User>> searchUsers(String text) async {
    final start = text.toLowerCase();
    final result = await _users
        .where('usernameLower', isGreaterThanOrEqualTo: start)
        .where('usernameLower', isLessThan: '$start\uf8ff')
        .limit(20)
        .get();
    return [
      for (final doc in result.docs)
        if (doc.id != currentUser!.id) User.fromDoc(doc),
    ];
  }

  // The username is also the name of a document, which cannot contain a slash,
  // be only dots or start with two underscores.
  static String? _checkUsername(String username) {
    if (username.isEmpty) return 'Type a username';
    if (username.length > 20) return 'Up to 20 characters';
    if (username.contains('/') || username.startsWith('.') || username.startsWith('__')) {
      return 'Username not allowed';
    }
    return null;
  }

  static String? _checkPassword(String password) =>
      password.length < 6 ? 'At least 6 characters' : null;

  static bool _isWrongPassword(FirebaseException e) =>
      const {'invalid-credential', 'wrong-password', 'user-not-found'}.contains(e.code);

  static String _message(FirebaseException e) => switch (e.code) {
    'network-request-failed' || 'unavailable' || 'deadline-exceeded' => 'No connection',
    'too-many-requests' => 'Try again later',
    'weak-password' => 'Password is too weak',
    _ => 'Something went wrong',
  };

  static String _randomId() {
    final random = Random.secure();
    return [
      for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
  }

  // ---------- Marked books ----------

  static CollectionReference<Map<String, dynamic>> _books(String userId) =>
      _users.doc(userId).collection('books');

  static Future<BookMarks> getMarks(String bookId) async {
    final doc = await _books(currentUser!.id).doc(bookId).get();
    if (!doc.exists) return BookMarks();
    return BookMarks(
      shelf: doc['shelf'] as bool,
      readlist: doc['readlist'] as bool,
      liked: doc['liked'] as bool,
      rating: doc['rating'] as int,
    );
  }

  static Future<void> saveMarks(String bookId, BookMarks marks) =>
      _books(currentUser!.id).doc(bookId).set({
        'shelf': marks.shelf,
        'readlist': marks.readlist,
        'liked': marks.liked,
        'rating': marks.rating,
      });

  static Future<List<String>> shelfIds(String userId) =>
      _bookIds(_books(userId).where('shelf', isEqualTo: true));

  static Future<List<String>> readlistIds(String userId) =>
      _bookIds(_books(userId).where('readlist', isEqualTo: true));

  static Future<List<String>> likedIds(String userId) =>
      _bookIds(_books(userId).where('liked', isEqualTo: true));

  /// Highest rating first.
  static Future<List<String>> ratedIds(String userId) => _bookIds(
    _books(userId).where('rating', isGreaterThan: 0).orderBy('rating', descending: true),
  );

  static Future<List<String>> _bookIds(Query<Map<String, dynamic>> query) async {
    final result = await query.get();
    return [for (final doc in result.docs) doc.id];
  }
}
