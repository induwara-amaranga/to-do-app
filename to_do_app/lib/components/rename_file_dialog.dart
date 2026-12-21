import 'package:flutter/material.dart';
import 'package:to_do_app/l10n/l10n.dart';

class RenameFileDialog extends StatelessWidget {
  /// The current file name, extension included; the field shows it without.
  final String newName;
  final String extension;
  const RenameFileDialog({
    super.key,
    required this.newName,
    required this.extension,
  });

  @override
  Widget build(BuildContext context) {
    var name = (newName.split('.')..removeLast()).join('.');
    return AlertDialog(
      title: Text(context.l10n.screensFileRenameTitle),
      content: TextField(
        controller: TextEditingController(text: name),
        autofocus: true,
        decoration: InputDecoration(
          labelText: context.l10n.screensFileNewName,
        ),
        onChanged: (value) {
          name = value;
        },
      ),
      actions: [
        TextButton(
          child: Text(context.l10n.cancel),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: Text(context.l10n.screensFileRename),
          onPressed: () {
            String fullName = <String>[name, '.', extension].join();
            Navigator.pop(context, fullName);
          },
        ),
      ],
    );
  }
}
