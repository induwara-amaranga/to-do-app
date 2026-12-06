import 'package:flutter/material.dart';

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
      title: Text("Rename File"),
      content: TextField(
        controller: TextEditingController(text: name),
        autofocus: true,
        decoration: InputDecoration(labelText: "New file name"),
        onChanged: (value) {
          name = value;
        },
      ),
      actions: [
        TextButton(
          child: Text("Cancel"),
          onPressed: () => Navigator.pop(context),
        ),
        ElevatedButton(
          child: Text("Rename"),
          onPressed: () {
            String fullName = <String>[name, '.', extension].join();
            Navigator.pop(context, fullName);
          },
        ),
      ],
    );
  }
}
