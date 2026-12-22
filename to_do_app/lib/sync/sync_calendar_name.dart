/// Name of the calendar the app creates in Google, Outlook and the device
/// calendar for two-way sync.
class SyncCalendarName {
  static const name = 'TodApp';

  /// The calendar to sync with: the one named [name], or null so the caller
  /// creates it. A calendar under any other name (such as the old ToDoList)
  /// is never reused.
  static T? pick<T>(Iterable<T> calendars, String? Function(T) nameOf) {
    for (final c in calendars) {
      if (nameOf(c)?.trim().toLowerCase() == name.toLowerCase()) return c;
    }
    return null;
  }
}
