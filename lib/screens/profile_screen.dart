import 'package:material_ui/material_ui.dart';

import '../book_api.dart';
import '../database.dart';
import '../styles.dart';
import '../widgets.dart';
import 'book_list_screen.dart';
import 'book_screen.dart';
import 'settings_screen.dart';

// Every book on the Shelf gives 10 XP. Every 100 XP is a level, up to 10.
const xpPerBook = 10;
const xpPerLevel = 100;
const maxLevel = 10;

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, this.user});

  /// Another user, or null to show the signed-in user.
  final User? user;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  User? get _user => widget.user ?? AppDatabase.currentUser;

  int _xp = 0;
  List<Book> _favorites = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final shelf = await AppDatabase.shelfIds(_user!.id);
    if (!mounted) return;
    setState(() => _xp = shelf.length * xpPerBook);

    // The favorites are the three books with the highest rating.
    final rated = await AppDatabase.ratedIds(_user!.id);
    try {
      final favorites = await BookApi.booksByIds(rated.take(3).toList());
      if (mounted) setState(() => _favorites = favorites);
    } catch (_) {
      // No connection: the grey boxes stay.
    }
  }

  /// Opens a screen and refreshes the profile when the user comes back.
  Future<void> _open(Widget screen) async {
    await openScreen(context, screen);
    // After signing out in Settings there is no user to load.
    if (mounted && AppDatabase.currentUser != null) _load();
  }

  @override
  Widget build(BuildContext context) {
    final isMine = widget.user == null;
    return AppPage(
      title: _user?.username ?? '',
      tab: isMine ? NavTab.profile : NavTab.none,
      showBack: !isMine,
      onSettings: isMine ? () => _open(const SettingsScreen()) : null,
      child: ListView(
        padding: const EdgeInsets.only(top: 11, bottom: 24),
        children: [
          _avatarRow(),
          const SizedBox(height: 33),
          const Padding(padding: EdgeInsets.only(left: 44), child: ArrowRow('Favorites')),
          _favoritesRow(),
          const SizedBox(height: 34),
          Padding(
            padding: const EdgeInsets.only(left: 44),
            child: Column(
              children: [
                ArrowRow(
                  'Shelf',
                  onTap: () =>
                      _open(BookListScreen('Shelf', () => AppDatabase.shelfIds(_user!.id))),
                ),
                ArrowRow(
                  'Readlist',
                  onTap: () =>
                      _open(BookListScreen('Readlist', () => AppDatabase.readlistIds(_user!.id))),
                ),
                ArrowRow(
                  'Likes',
                  onTap: () =>
                      _open(BookListScreen('Liked', () => AppDatabase.likedIds(_user!.id))),
                ),
                ArrowRow(
                  'Ratings',
                  onTap: () =>
                      _open(BookListScreen('Rated', () => AppDatabase.ratedIds(_user!.id))),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _avatarRow() {
    final avatar = _user?.avatar;
    final level = (_xp ~/ xpPerLevel + 1).clamp(1, maxLevel);
    return Row(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 41),
            child: Text('LVL\n$level/$maxLevel', style: largeText, textAlign: TextAlign.right),
          ),
        ),
        CircleAvatar(
          radius: 60,
          backgroundColor: grey,
          backgroundImage: avatar == null ? null : MemoryImage(avatar),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(left: 31),
            child: Text('XP\n$_xp', style: largeText),
          ),
        ),
      ],
    );
  }

  Widget _favoritesRow() => Padding(
    padding: const EdgeInsets.fromLTRB(35, 0, 39, 0),
    child: Row(
      children: [
        for (var i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: i < _favorites.length
                ? BookCover(_favorites[i], onTap: () => _open(BookScreen(_favorites[i])))
                : const BookCover(null),
          ),
        ],
      ],
    ),
  );
}
