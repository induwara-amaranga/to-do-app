/// Name of the calendar the app creates in Google, Outlook and the device
/// calendar for two-way sync.
class SyncCalendarName {
  static const name = 'TodApp';

  /// What the calendar was called before; an existing one is reused so
  /// people who already sync don't get a second calendar.
  static const legacyName = 'ToDoList';

  static bool matches(String? calendarName) {
    final n = calendarName?.trim().toLowerCase();
    return n == name.toLowerCase() || n == legacyName.toLowerCase();
  }

  /// The calendar to sync with: one named [name] first, else a legacy one.
  static T? pick<T>(Iterable<T> calendars, String? Function(T) nameOf) {
    T? legacy;
    for (final c in calendars) {
      final n = nameOf(c)?.trim().toLowerCase();
      if (n == name.toLowerCase()) return c;
      if (n == legacyName.toLowerCase()) legacy ??= c;
    }
    return legacy;
  }
}
