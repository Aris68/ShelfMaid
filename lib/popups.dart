import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import 'database.dart';
import 'styles.dart';
import 'widgets.dart';

/// The green frame shared by all popups: title, field, action and Cancel.
class Popup extends StatelessWidget {
  const Popup({
    super.key,
    required this.title,
    required this.action,
    required this.onAction,
    this.field,
  });

  final String title;
  final String action;
  final VoidCallback onAction;
  final Widget? field;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: black,
      insetPadding: const EdgeInsets.symmetric(horizontal: 18),
      shape: const RoundedRectangleBorder(side: BorderSide(color: green, width: 2)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 21, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: largeText),
            if (field != null) ...[const SizedBox(height: 24), field!, const SizedBox(height: 10)],
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.only(left: 9),
              child: ArrowRow(action, style: mediumText, onTap: onAction),
            ),
            SizedBox(height: field == null ? 12 : 19),
            Padding(
              padding: const EdgeInsets.only(left: 9),
              child: ArrowRow('Cancel', style: mediumText, onTap: () => Navigator.pop(context)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Edit Username and Edit Password.
class EditTextPopup extends StatefulWidget {
  const EditTextPopup({
    super.key,
    required this.title,
    required this.hint,
    required this.onSave,
    this.hideText = false,
  });

  final String title;
  final String hint;
  final bool hideText;

  /// Saves the new value. Returns an error message, or null if it was saved.
  final Future<String?> Function(String value) onSave;

  @override
  State<EditTextPopup> createState() => _EditTextPopupState();
}

class _EditTextPopupState extends State<EditTextPopup> {
  final _controller = TextEditingController();
  late String _hint = widget.hint;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final value = _controller.text.trim();
    if (value.isEmpty) return;
    final error = await widget.onSave(value);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context);
    } else {
      // Show the error in place of the hint.
      _controller.clear();
      setState(() => _hint = error);
    }
  }

  @override
  Widget build(BuildContext context) => Popup(
    title: widget.title,
    action: 'Save Changes',
    onAction: _save,
    field: BracketField(controller: _controller, hint: _hint, hideText: widget.hideText),
  );
}

/// The field of the Edit Avatar popup, which asks for an image instead of a text.
class _ImageField extends StatelessWidget {
  const _ImageField({required this.text, required this.onTap});

  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Brackets(
      child: Container(
        height: 36,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Text(text, style: mediumText),
      ),
    ),
  );
}

class EditAvatarPopup extends StatefulWidget {
  const EditAvatarPopup({super.key});

  @override
  State<EditAvatarPopup> createState() => _EditAvatarPopupState();
}

class _EditAvatarPopupState extends State<EditAvatarPopup> {
  XFile? _image;

  Future<void> _choose() async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 512);
    if (image != null && mounted) setState(() => _image = image);
  }

  Future<void> _save() async {
    if (_image == null) return;
    await AppDatabase.updateAvatar(await _image!.readAsBytes());
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Popup(
    title: 'Edit Avatar',
    action: 'Save Changes',
    onAction: _save,
    field: _ImageField(text: _image == null ? 'Choose image' : 'Image chosen', onTap: _choose),
  );
}
