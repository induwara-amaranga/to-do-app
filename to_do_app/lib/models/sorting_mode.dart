import 'package:to_do_app/l10n/l10n.dart';

enum SortingMode {
  aToz,
  zToa,
  createdDateIncreasing,
  createdDateDecreasing,
  dueDateIncreasing,
  dueDateDecreasing,
  starredFirst,
  nonStarredFirst,
  manual,
}

extension SortingModeExtension on SortingMode {
  /// The name shown in the app language (from [AppStrings.current]). The
  /// enum's own [name] is what settings store, and never changes.
  String get displayName => label(AppStrings.current);

  /// The name shown in the options sheet, in the language of [l].
  String label(AppLocalizations l) {
    switch (this) {
      case SortingMode.aToz:
        return l.taskListSortAToZ;
      case SortingMode.zToa:
        return l.taskListSortZToA;
      case SortingMode.createdDateIncreasing:
        return l.taskListSortCreatedAsc;
      case SortingMode.createdDateDecreasing:
        return l.taskListSortCreatedDesc;
      case SortingMode.dueDateIncreasing:
        return l.taskListSortDueAsc;
      case SortingMode.dueDateDecreasing:
        return l.taskListSortDueDesc;
      case SortingMode.starredFirst:
        return l.taskListSortStarredFirst;
      case SortingMode.nonStarredFirst:
        return l.taskListSortNonStarredFirst;
      case SortingMode.manual:
        return l.taskListSortManual;
    }
  }
}

/// The mode called [name] (as stored in settings), or [fallback] if unknown.
SortingMode sortingModeFromName(
  String? name, {
  SortingMode fallback = SortingMode.createdDateDecreasing,
}) {
  for (final m in SortingMode.values) {
    if (m.name == name) return m;
  }
  return fallback;
}
