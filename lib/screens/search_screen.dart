import 'package:material_ui/material_ui.dart';

import '../styles.dart';
import '../widgets.dart';
import 'search_results_screen.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'ShelfMaid',
      tab: NavTab.search,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 49),
            child: ArrowRow(
              'Tap to search',
              onTap: () => openScreen(context, const SearchResultsScreen()),
            ),
          ),
          const Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: 96),
              child: Center(child: Text('Beyond pages...', style: mediumText)),
            ),
          ),
        ],
      ),
    );
  }
}
