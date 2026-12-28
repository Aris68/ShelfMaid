import 'package:material_ui/material_ui.dart';

import '../book_api.dart';
import '../database.dart';
import '../styles.dart';
import '../widgets.dart';

class BookScreen extends StatefulWidget {
  const BookScreen(this.book, {super.key});

  final Book book;

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late final _synopsis = BookApi.synopsis(widget.book.id);
  BookMarks _marks = BookMarks();

  // Until the saved marks arrive, a tap would replace them with empty ones.
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadMarks();
  }

  Future<void> _loadMarks() async {
    final marks = await AppDatabase.getMarks(widget.book.id);
    if (!mounted) return;
    setState(() {
      _marks = marks;
      _loaded = true;
    });
  }

  /// Changes the marks on the screen and in the database.
  void _change(VoidCallback change) {
    if (!_loaded) return;
    setState(change);
    AppDatabase.saveMarks(widget.book.id, _marks);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'ShelfMaid',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.only(top: 13, bottom: 24),
        children: [
          _bookInfo(),
          const SizedBox(height: 34),
          _stars(),
          const SizedBox(height: 23),
          _markButtons(),
          const SizedBox(height: 40),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 43),
            child: Text('Synopsis:', style: mediumText),
          ),
          const SizedBox(height: 22),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 43),
            child: FutureBuilder(
              future: _synopsis,
              builder: (context, snapshot) => snapshot.hasData
                  ? Text(snapshot.data!, style: smallText)
                  : LoadingText(failed: snapshot.hasError),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bookInfo() {
    final book = widget.book;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 43),
      child: SizedBox(
        height: 133,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 9),
                  Expanded(
                    child: Text(
                      book.title,
                      style: largeText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text('First Publish: ${book.year ?? ''}', style: smallText),
                  const SizedBox(height: 11),
                  Text(
                    book.author,
                    style: mediumText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 9),
                ],
              ),
            ),
            const SizedBox(width: 16),
            SizedBox(width: 100, child: BookCover(book)),
          ],
        ),
      ),
    );
  }

  Widget _stars() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 48),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var star = 1; star <= 5; star++)
          IconTap(
            'star',
            pixelSize: 3,
            color: star <= _marks.rating ? yellow : green,
            onTap: () => _change(() => _marks.rating = star),
          ),
      ],
    ),
  );

  Widget _markButtons() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 37),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconTap(
          'shelf',
          color: _marks.shelf ? yellow : green,
          onTap: () => _change(() => _marks.shelf = !_marks.shelf),
        ),
        IconTap(
          'like',
          color: _marks.liked ? red : green,
          onTap: () => _change(() => _marks.liked = !_marks.liked),
        ),
        IconTap(
          'readlist',
          color: _marks.readlist ? yellow : green,
          onTap: () => _change(() => _marks.readlist = !_marks.readlist),
        ),
      ],
    ),
  );
}
