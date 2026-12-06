import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/ai_task_service.dart';

/// "Split into steps": asks the existing AI backend (the same endpoint as the
/// AI button in the task sheet) for one task broken into subtasks, and returns
/// the subtasks' names for the user to pick from.
class AiBreakdown {
  /// [generate] is injected for tests; defaults to the real backend.
  static Future<List<String>> suggestSteps(
    Task task, {
    Future<Map<String, dynamic>> Function({required String goal, required String timeframe})? generate,
  }) async {
    final note = (task.note ?? '').trim();
    final goal = 'Split this task into small, concrete steps (3 to 8 steps), '
        'each a short action: "${task.name.trim()}".'
        '${note.isEmpty ? '' : ' Details: $note'}';
    final call = generate ?? AiTaskService.generateTasks;
    final response = await call(goal: goal, timeframe: task.dueDate == null ? 'this week' : 'by ${task.dueDate}');
    return stepsFrom(response, existing: task.subtasks.map((s) => s.name));
  }

  /// The step names in a backend answer `{tasks: [{subtasks: [{name}]}]}`.
  /// Tolerates plain strings and several tasks (their names become steps when
  /// none has subtasks). Blank names, repeats and steps the task already has
  /// are dropped.
  static List<String> stepsFrom(Map<String, dynamic> response, {Iterable<String> existing = const []}) {
    final tasks = response['tasks'];
    final list = tasks is List ? tasks : (tasks is Map ? [tasks] : const []);
    String? nameOf(Object? x) {
      if (x is String) return x;
      if (x is Map) return (x['name'] ?? x['task_name'] ?? x['title'])?.toString();
      return null;
    }

    final raw = <String>[];
    for (final t in list) {
      final subs = t is Map ? t['subtasks'] : null;
      if (subs is List) raw.addAll(subs.map(nameOf).whereType<String>());
    }
    if (raw.isEmpty && list.length > 1) raw.addAll(list.map(nameOf).whereType<String>());

    final seen = {for (final e in existing) e.trim().toLowerCase()};
    final out = <String>[];
    for (final r in raw) {
      final name = r.trim();
      if (name.isEmpty) continue;
      if (seen.add(name.toLowerCase())) out.add(name);
    }
    return out;
  }
}
