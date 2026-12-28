import 'package:material_ui/material_ui.dart';

import '../database.dart';
import '../popups.dart';
import '../widgets.dart';
import 'sign_in_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showPopup(BuildContext context, Widget popup) =>
      showDialog<void>(context: context, builder: (_) => popup);

  Future<void> _signOut(BuildContext context) async {
    await AppDatabase.signOut();
    if (context.mounted) replaceAllScreens(context, const SignInScreen());
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      title: 'Settings',
      showBack: true,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(44, 39, 44, 24),
        children: [
          ArrowRow(
            'Username',
            onTap: () => _showPopup(
              context,
              EditTextPopup(
                title: 'Edit Username',
                hint: 'New username',
                onSave: (value) async =>
                    await AppDatabase.updateUsername(value) ? null : 'Username is taken',
              ),
            ),
          ),
          ArrowRow(
            'Password',
            onTap: () => _showPopup(
              context,
              EditTextPopup(
                title: 'Edit Password',
                hint: 'New password',
                hideText: true,
                onSave: (value) async {
                  await AppDatabase.updatePassword(value);
                  return null;
                },
              ),
            ),
          ),
          ArrowRow('Avatar', onTap: () => _showPopup(context, const EditAvatarPopup())),
          const SizedBox(height: 4),
          ArrowRow(
            'Sign Out',
            onTap: () => _showPopup(
              context,
              Popup(title: 'Sign out?', action: 'Sign out', onAction: () => _signOut(context)),
            ),
          ),
        ],
      ),
    );
  }
}
