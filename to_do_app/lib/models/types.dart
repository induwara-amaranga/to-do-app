import 'package:to_do_app/l10n/l10n.dart';

List<String> repeatTypes = ["none", "daily", "weekly", "monthly", "yearly"];
List<String> priorityTypes = ["Low", "Medium", "High"];
List<String> remainderTypes = ["minutes", "hours", "days", "weeks", "none"];

/// Display labels for values that are stored or compared in English
/// (priorities "High"/"Medium"/"Low", the task-filter statuses). The stored
/// value never changes; only what is shown follows the app language.
class TaskListLabels {
  /// A priority value ("High", "Medium", "Low") in the app language. Any
  /// other value (user data) is returned unchanged.
  static String priority(AppLocalizations l, String value) =>
      switch (value.toLowerCase()) {
        'high' => l.priorityHigh,
        'medium' => l.priorityMedium,
        'low' => l.priorityLow,
        _ => value,
      };

  /// A task-filter option: a priority, a status ("Completed", "Pending",
  /// "Missed") or a category name (user data, unchanged).
  static String filterOption(AppLocalizations l, String value) =>
      switch (value) {
        'Completed' => l.taskListCompleted,
        'Pending' => l.taskListPending,
        'Missed' => l.taskListMissed,
        'High' || 'Medium' || 'Low' => priority(l, value),
        _ => value,
      };
}
