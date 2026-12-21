import 'package:to_do_app/l10n/l10n.dart';

enum GroupingMode { Default, day, month, year }

/// The mode called [name] (as stored in settings), or [GroupingMode.Default].
GroupingMode groupingModeFromName(String? name) {
  for (final m in GroupingMode.values) {
    if (m.name == name) return m;
  }
  return GroupingMode.Default;
}

extension GroupingModeLabel on GroupingMode {
  /// The name shown in the options sheet, in the language of [l]. The enum's
  /// own [name] is what settings store, and never changes.
  String label(AppLocalizations l) => switch (this) {
    GroupingMode.Default => l.taskListGroupDefault,
    GroupingMode.day => l.taskListGroupByDay,
    GroupingMode.month => l.taskListGroupByMonth,
    GroupingMode.year => l.taskListGroupByYear,
  };
}
