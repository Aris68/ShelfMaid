import 'package:material_ui/material_ui.dart';

import 'book_api.dart';
import 'screens/book_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/search_screen.dart';
import 'styles.dart';

/// Opens a screen on top of the current one. Completes when the user comes back.
Future<void> openScreen(BuildContext context, Widget screen) =>
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

/// Opens a screen and forgets all the previous ones.
void replaceAllScreens(BuildContext context, Widget screen) => Navigator.pushAndRemoveUntil(
  context,
  PageRouteBuilder(pageBuilder: (_, _, _) => screen),
  (route) => false,
);

enum NavTab { home, search, profile, none }

/// The layout shared by all screens: title, content and navigation bar.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.child,
    this.tab = NavTab.none,
    this.showBack = false,
    this.onSettings,
    this.showNavBar = true,
  });

  final String title;
  final Widget child;
  final NavTab tab; // the tab shown inside brackets
  final bool showBack;
  final VoidCallback? onSettings; // shows the settings icon
  final bool showNavBar;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Column(
        children: [
          SizedBox(
            height: 125,
            child: Stack(
              children: [
                Positioned(
                  top: 66,
                  left: 90,
                  right: 90,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(title, style: titleText),
                  ),
                ),
                if (showBack)
                  Positioned(
                    top: 60,
                    left: 27,
                    child: IconTap('back', onTap: () => Navigator.pop(context)),
                  ),
                if (onSettings != null)
                  Positioned(top: 60, left: 39, child: IconTap('settings', onTap: onSettings!)),
              ],
            ),
          ),
          Expanded(child: child),
          if (showNavBar) _NavBar(tab),
        ],
      ),
    );
  }
}

class _NavBar extends StatelessWidget {
  const _NavBar(this.tab);

  final NavTab tab;

  @override
  Widget build(BuildContext context) {
    // Stay above the phone's own navigation buttons.
    final systemBar = MediaQuery.viewPaddingOf(context).bottom;
    return Padding(
      padding: EdgeInsets.fromLTRB(58, 0, 58, systemBar > 38 ? systemBar : 38),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _button(context, 'home', NavTab.home, const HomeScreen()),
          _button(context, 'search', NavTab.search, const SearchScreen()),
          _button(context, 'profile', NavTab.profile, const ProfileScreen()),
        ],
      ),
    );
  }

  Widget _button(BuildContext context, String icon, NavTab buttonTab, Widget screen) {
    final button = SizedBox(
      width: 46,
      height: 36,
      child: IconTap(icon, onTap: () => replaceAllScreens(context, screen)),
    );
    return tab == buttonTab ? Brackets(child: button) : button;
  }
}

/// A pixel icon from assets/icons. One pixel of the file is [pixelSize] wide.
class PixelIcon extends StatelessWidget {
  const PixelIcon(this.name, {super.key, this.color = green, this.pixelSize = 2});

  final String name;
  final Color color;
  final double pixelSize;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/icons/$name.png',
    color: color,
    scale: 1 / pixelSize,
    filterQuality: FilterQuality.none,
  );
}

/// A pixel icon that can be tapped.
class IconTap extends StatelessWidget {
  const IconTap(
    this.name, {
    super.key,
    required this.onTap,
    this.color = green,
    this.pixelSize = 2,
  });

  final String name;
  final VoidCallback onTap;
  final Color color;
  final double pixelSize;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(
      width: 48,
      height: 48,
      child: Center(
        child: PixelIcon(name, color: color, pixelSize: pixelSize),
      ),
    ),
  );
}

/// The small arrow followed by a text.
class ArrowRow extends StatelessWidget {
  const ArrowRow(this.text, {super.key, this.style = largeText, this.onTap});

  final String text;
  final TextStyle style;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: SizedBox(
      height: 44,
      child: Row(
        children: [
          const PixelIcon('arrow'),
          const SizedBox(width: 16),
          Text(text, style: style),
        ],
      ),
    ),
  );
}

/// Draws [ ] around the child.
class Brackets extends StatelessWidget {
  const Brackets({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => CustomPaint(painter: _BracketsPainter(), child: child);
}

class _BracketsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    const line = 2.0;
    const arm = 8.0;
    final paint = Paint()..color = green;
    final right = size.width - line;
    final bottom = size.height - line;
    canvas.drawRect(Rect.fromLTWH(0, 0, line, size.height), paint);
    canvas.drawRect(const Rect.fromLTWH(0, 0, arm, line), paint);
    canvas.drawRect(Rect.fromLTWH(0, bottom, arm, line), paint);
    canvas.drawRect(Rect.fromLTWH(right, 0, line, size.height), paint);
    canvas.drawRect(Rect.fromLTWH(size.width - arm, 0, arm, line), paint);
    canvas.drawRect(Rect.fromLTWH(size.width - arm, bottom, arm, line), paint);
  }

  @override
  bool shouldRepaint(_BracketsPainter oldDelegate) => false;
}

/// A text field inside brackets.
class BracketField extends StatelessWidget {
  const BracketField({
    super.key,
    required this.controller,
    required this.hint,
    this.style = mediumText,
    this.hideText = false,
    this.autofocus = false,
    this.onSubmitted,
    this.rightPadding = 12,
  });

  final TextEditingController controller;
  final String hint;
  final TextStyle style;
  final bool hideText;
  final bool autofocus;
  final ValueChanged<String>? onSubmitted;
  final double rightPadding;

  @override
  Widget build(BuildContext context) => Brackets(
    child: Container(
      height: 36,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.only(left: 12, right: rightPadding),
      child: TextField(
        controller: controller,
        style: style,
        cursorColor: green,
        obscureText: hideText,
        autocorrect: false,
        autofocus: autofocus,
        onSubmitted: onSubmitted,
        decoration: InputDecoration.collapsed(hintText: hint, hintStyle: style),
      ),
    ),
  );
}

/// A book cover, or a grey box when there is no cover. Tapping it opens the book.
class BookCover extends StatelessWidget {
  const BookCover(this.book, {super.key, this.onTap});

  final Book? book;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final url = book?.coverUrl;
    return GestureDetector(
      onTap: onTap,
      child: AspectRatio(
        aspectRatio: 100 / 133,
        child: Container(
          color: grey,
          child: url == null
              ? null
              : Image.network(url, fit: BoxFit.cover, errorBuilder: (_, _, _) => const SizedBox()),
        ),
      ),
    );
  }
}

/// A list of books with cover, title, author and year (Home and Search).
class BookRows extends StatelessWidget {
  const BookRows(this.books, {super.key, required this.topPadding, required this.gap});

  final Future<List<Book>> books;
  final double topPadding;
  final double gap;

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: books,
    builder: (context, snapshot) {
      if (!snapshot.hasData) return LoadingText(failed: snapshot.hasError);
      return ListView.separated(
        padding: EdgeInsets.fromLTRB(48, topPadding, 24, 24),
        itemCount: snapshot.data!.length,
        separatorBuilder: (_, _) => SizedBox(height: gap),
        itemBuilder: (context, index) => _row(context, snapshot.data![index]),
      );
    },
  );

  Widget _row(BuildContext context, Book book) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: () => openScreen(context, BookScreen(book)),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(width: 100, child: BookCover(book)),
        const SizedBox(width: 32),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 15),
              Text(book.title, style: largeText, maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              Text(book.author, style: mediumText, maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 8),
              Text('First Publish: ${book.year ?? ''}', style: smallText),
            ],
          ),
        ),
      ],
    ),
  );
}

/// Shown while the API answers, or when it cannot be reached.
class LoadingText extends StatelessWidget {
  const LoadingText({super.key, required this.failed});

  final bool failed;

  @override
  Widget build(BuildContext context) =>
      Center(child: Text(failed ? 'No connection' : 'Loading...', style: smallText));
}
