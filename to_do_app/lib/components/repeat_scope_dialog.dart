import 'package:flutter/material.dart';
import 'package:to_do_app/l10n/l10n.dart';

enum RepeatScope { thisOccurrence, thisAndFollowing, all }

/// Asks which occurrences of a repeating task an action applies to, the way
/// calendar apps do. Returns null if the user cancels. [verb] is "Delete"
/// or "Edit" (shown in the app language); any other text is shown as is.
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
              (context, setState) {
                final l = context.l10n;
                final (title, action) = switch (verb) {
                  'Delete' => (l.taskEditDeleteRepeatingTask, l.taskEditDelete),
                  'Edit' => (l.taskEditEditRepeatingTask, l.edit),
                  _ => (l.taskEditRepeatingTaskTitle(verb), verb),
                };
                return AlertDialog(
                title: Text(title),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (scope, label) in [
                      (RepeatScope.thisOccurrence, l.taskEditThisOccurrence),
                      (RepeatScope.thisAndFollowing, l.taskEditThisAndFollowing),
                      (RepeatScope.all, l.taskEditAllOccurrences),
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
                    child: Text(l.cancel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.pop(context, choice),
                    child: Text(action),
                  ),
                ],
              );
              },
        ),
  );
}
