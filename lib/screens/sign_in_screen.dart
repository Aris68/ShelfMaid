import 'package:material_ui/material_ui.dart';

import '../database.dart';
import '../popups.dart';
import '../widgets.dart';
import 'home_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();

  // Errors are shown in place of the hints.
  String _usernameHint = 'Username';
  String _passwordHint = 'Password';

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    final correct = await AppDatabase.signIn(_username.text.trim(), _password.text.trim());
    if (!mounted) return;
    if (correct) {
      replaceAllScreens(context, const HomeScreen());
    } else {
      _password.clear();
      setState(() => _passwordHint = 'Wrong username or password');
    }
  }

  Future<void> _register() async {
    final username = _username.text.trim();
    final password = _password.text.trim();
    if (username.isEmpty || password.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Popup(
        title: 'Create a new account with these credentials?',
        action: 'Create account',
        onAction: () => Navigator.pop(context, true),
      ),
    );
    if (confirmed != true) return;

    final registered = await AppDatabase.register(username, password);
    if (!mounted) return;
    if (registered) {
      replaceAllScreens(context, const HomeScreen());
    } else {
      _username.clear();
      setState(() => _usernameHint = 'Username is taken');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'ShelfMaid',
      showNavBar: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 17, 40, 24),
        children: [
          BracketField(controller: _username, hint: _usernameHint),
          const SizedBox(height: 24),
          BracketField(controller: _password, hint: _passwordHint, hideText: true),
          const SizedBox(height: 24),
          ArrowRow('Sign In', onTap: _signIn),
          ArrowRow('Register', onTap: _register),
        ],
      ),
    );
  }
}
