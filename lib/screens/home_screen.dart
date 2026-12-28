import 'package:material_ui/material_ui.dart';

import '../book_api.dart';
import '../widgets.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _books = BookApi.recommendations();

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'ShelfMaid',
      tab: NavTab.home,
      child: Column(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(49, 11, 0, 0),
            child: ArrowRow('Recommendations'),
          ),
          Expanded(child: BookRows(_books, topPadding: 28, gap: 31)),
        ],
      ),
    );
  }
}
