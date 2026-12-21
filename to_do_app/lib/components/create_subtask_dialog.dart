import 'package:flutter/material.dart';
import 'package:to_do_app/l10n/l10n.dart';

class AddSubTaskDialog extends StatefulWidget {
  final Function(Map<String, dynamic>) onAdd;
  final DateTime dueDate;
  final DateTime dueTime;
  const AddSubTaskDialog({
    super.key,
    required this.onAdd,
    required this.dueDate,
    required this.dueTime,
  });

  @override
  State<AddSubTaskDialog> createState() => _AddSubTaskDialogState();
}

class _AddSubTaskDialogState extends State<AddSubTaskDialog> {
  final TextEditingController _nameController = TextEditingController();
  DateTime? _subDueDate;
  DateTime? _subDueTime;
  @override
  initState() {
    super.initState();
    _subDueDate = widget.dueDate;
    _subDueTime = widget.dueTime;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.taskEditAddSubtaskTitle),
      content: Column(
        //mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: InputDecoration(labelText: l.taskEditSubtaskName),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () async {
              final picked = await showDatePicker(
                context: context,
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
                initialDate: _subDueDate ?? DateTime.now(),
              );
              if (picked != null) setState(() => _subDueDate = picked);
            },
            icon: const Icon(Icons.calendar_today),
            label: Text(l.taskEditSelectDueDate),
          ),
          TextButton.icon(
            onPressed: () async {
              final picked = await showTimePicker(
                context: context,
                initialTime:
                    _subDueTime == null
                        ? TimeOfDay.now()
                        : TimeOfDay.fromDateTime(_subDueTime!),
              );
              if (picked != null) {
                final now = DateTime.now();
                setState(() {
                  _subDueTime = DateTime(
                    now.year,
                    now.month,
                    now.day,
                    picked.hour,
                    picked.minute,
                  );
                });
              }
            },
            icon: const Icon(Icons.access_time),
            label: Text(l.taskEditSelectDueTime),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        ElevatedButton(
          onPressed: () {
            if (_nameController.text.isNotEmpty) {
              widget.onAdd({
                "name": _nameController.text,
                "dueDate": _subDueDate?.toIso8601String(),
                "dueTime": _subDueTime?.toIso8601String(),
                "completed": false,
              });
              Navigator.pop(context);
            }
          },
          child: Text(l.taskEditAdd),
        ),
      ],
    );
  }
}
