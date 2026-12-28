import 'package:material_ui/material_ui.dart';

import '../book_api.dart';
import '../database.dart';
import '../styles.dart';
import '../widgets.dart';
import 'profile_screen.dart';

class SearchResultsScreen extends StatefulWidget {
  const SearchResultsScreen({super.key});

  @override
  State<SearchResultsScreen> createState() => _SearchResultsScreenState();
}

class _SearchResultsScreenState extends State<SearchResultsScreen> {
  final _controller = TextEditingController();
  Future<List<Book>>? _books;
  List<User> _users = [];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search(String text) async {
    if (text.trim().isEmpty) return;
    setState(() => _books = BookApi.search(text.trim()));
    final users = await AppDatabase.searchUsers(text.trim());
    if (mounted) setState(() => _users = users);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'ShelfMaid',
      tab: NavTab.search,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 17, 40, 0),
            child: Stack(
              alignment: Alignment.centerRight,
              children: [
                BracketField(
                  controller: _controller,
                  hint: 'Type title',
                  rightPadding: 38,
                  style: largeText,
                  autofocus: true,
                  onSubmitted: _search,
                ),
                SizedBox(
                  width: 38,
                  height: 36,
                  child: IconTap('close', onTap: () => Navigator.pop(context)),
                ),
              ],
            ),
          ),
          if (_users.isNotEmpty) _userRows(),
          Expanded(
            child: _books == null ? const SizedBox() : BookRows(_books!, topPadding: 60, gap: 41),
          ),
        ],
      ),
    );
  }

  /// The matching users, above the books. Scrolls when there are more than three.
  Widget _userRows() => ConstrainedBox(
    constraints: const BoxConstraints(maxHeight: 156),
    child: ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(49, 24, 40, 0),
      children: [
        for (final user in _users)
          ArrowRow(user.username, onTap: () => openScreen(context, ProfileScreen(user: user))),
      ],
    ),
  );
}
