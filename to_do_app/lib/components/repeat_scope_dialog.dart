import 'package:flutter/material.dart';

enum RepeatScope { thisOccurrence, thisAndFollowing, all }

/// Asks which occurrences of a repeating task an action applies to, the way
/// calendar apps do. Returns null if the user cancels.
Future<RepeatScope?> showRepeatScopeDialog(
  BuildContext context, {
  required String verb,
}) {
  var choice = RepeatScope.thisOccurrence;
  return showDialog<RepeatScope>(
    context: context,
    builder:
        (context) => StatefulBuilder(
          builder:
              (context, setState) => AlertDialog(
                title: Text('$verb repeating task'),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (scope, label) in const [
                      (RepeatScope.thisOccurrence, 'This occurrence'),
                      (RepeatScope.thisAndFollowing, 'This and following'),
                      (RepeatScope.all, 'All occurrences'),
                    ])
                      RadioListTile<RepeatScope>(
                        contentPadding: EdgeInsets.zero,
                        value: scope,
                        groupValue: choice,
                        title: Text(label),
                        onChanged: (v) => setState(() => choice = v!),
                      ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, choice),
                    child: Text(verb),
                  ),
                ],
              ),
        ),
  );
}
