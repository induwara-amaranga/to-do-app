import 'package:to_do_app/models/task.dart';
import 'package:uuid/uuid.dart';

/// A reusable task (a packing list, a weekly review): everything about a
/// task except when it is due. Creating from it makes a fresh task with the
/// same name, note, category, priority, reminder, repeat and subtasks (all
/// unticked).
class TaskTemplate {
  final String id;

  /// What the template is called in the picker.
  final String label;
  final String taskName;
  final String note;
  final String category;
  final String priority;
  final int reminderAmount;
  final String reminderType;
  final String repeatType;
  final String? rrule;
  final List<String> subtasks;

  const TaskTemplate({
    required this.id,
    required this.label,
    required this.taskName,
    this.note = '',
    this.category = 'None',
    this.priority = 'Medium',
    this.reminderAmount = -1,
    this.reminderType = 'none',
    this.repeatType = 'none',
    this.rrule,
    this.subtasks = const [],
  });

  factory TaskTemplate.fromTask(Task t, {String? label}) => TaskTemplate(
    id: const Uuid().v4(),
    label: (label == null || label.trim().isEmpty) ? t.name : label.trim(),
    taskName: t.name,
    note: t.note ?? '',
    category: t.category,
    priority: t.priority,
    reminderAmount: t.reminderAmount,
    reminderType: t.reminderType ?? 'none',
    repeatType: t.repeatType ?? 'none',
    rrule: t.rrule,
    subtasks: [for (final s in t.subtasks) if (s.name.trim().isNotEmpty) s.name],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'label': label,
    'taskName': taskName,
    'note': note,
    'category': category,
    'priority': priority,
    'reminderAmount': reminderAmount,
    'reminderType': reminderType,
    'repeatType': repeatType,
    'rrule': rrule,
    'subtasks': subtasks,
  };

  static TaskTemplate? fromMap(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'] as String?;
    final name = raw['taskName'] as String?;
    if (id == null || name == null) return null;
    return TaskTemplate(
      id: id,
      label: (raw['label'] as String?) ?? name,
      taskName: name,
      note: (raw['note'] as String?) ?? '',
      category: (raw['category'] as String?) ?? 'None',
      priority: (raw['priority'] as String?) ?? 'Medium',
      reminderAmount: (raw['reminderAmount'] as int?) ?? -1,
      reminderType: (raw['reminderType'] as String?) ?? 'none',
      repeatType: (raw['repeatType'] as String?) ?? 'none',
      rrule: raw['rrule'] as String?,
      subtasks: (raw['subtasks'] as List? ?? const []).whereType<String>().toList(),
    );
  }

  /// The fields of a new task made from this template, in the shape the task
  /// sheet's onSave produces. [dueDate]/[dueTime] are the stored (UTC) values.
  Map<String, dynamic> toTaskDetails({required String dueDate, required String dueTime}) => {
    'createdAt': DateTime.now().toUtc().toString(),
    'isStarred': 'false',
    'taskName': taskName,
    'taskNote': note,
    'dueDate': dueDate,
    'dueTime': dueTime,
    'taskCategory': category,
    'taskPriority': priority,
    'repeatType': repeatType,
    'rrule': rrule,
    'remainderAmount': reminderAmount,
    'remainderType': reminderType,
    'subTasks': [
      for (final s in subtasks) {'name': s, 'dueDate': null, 'dueTime': null, 'completed': false},
    ],
  };
}
