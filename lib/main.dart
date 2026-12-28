import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'database.dart';
import 'screens/home_screen.dart';
import 'screens/sign_in_screen.dart';
import 'styles.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
  await AppDatabase.open();
  runApp(const ShelfMaidApp());
}

class ShelfMaidApp extends StatelessWidget {
  const ShelfMaidApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShelfMaid',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: const ColorScheme.dark(primary: green, surface: black),
        scaffoldBackgroundColor: black,
      ),
      // A user who has not signed out goes straight to Home.
      home: AppDatabase.currentUser == null ? const SignInScreen() : const HomeScreen(),
    );
  }
}
