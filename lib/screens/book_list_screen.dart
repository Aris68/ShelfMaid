import 'package:material_ui/material_ui.dart';

import '../book_api.dart';
import '../widgets.dart';
import 'book_screen.dart';

/// Shelf, Readlist, Liked and Rated.
class BookListScreen extends StatefulWidget {
  const BookListScreen(this.title, this.loadIds, {super.key});

  final String title;

  /// Reads the ids of the books from the database.
  final Future<List<String>> Function() loadIds;

  @override
  State<BookListScreen> createState() => _BookListScreenState();
}

class _BookListScreenState extends State<BookListScreen> {
  late Future<List<Book>> _books = _load();

  Future<List<Book>> _load() async => BookApi.booksByIds(await widget.loadIds());

  /// Opens a book and refreshes the list when the user comes back.
  Future<void> _openBook(Book book) async {
    await openScreen(context, BookScreen(book));
    if (mounted) {
      setState(() {
        _books = _load();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: widget.title,
      showBack: true,
      child: FutureBuilder(
        future: _books,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return LoadingText(failed: snapshot.hasError);
          return GridView.count(
            padding: const EdgeInsets.fromLTRB(33, 7, 33, 24),
            crossAxisCount: 3,
            crossAxisSpacing: 12,
            mainAxisSpacing: 16,
            childAspectRatio: 100 / 133,
            children: [
              for (final book in snapshot.data!) BookCover(book, onTap: () => _openBook(book)),
            ],
          );
        },
      ),
    );
  }
}
