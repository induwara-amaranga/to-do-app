/// A small RFC 5545 recurrence rule (RRULE) implementation.
///
/// Only the subset that Google Calendar, Outlook (Microsoft Graph) and the
/// Android calendar provider can all represent is supported, so a rule made
/// in the app never turns into something one of the calendars cannot store:
///
///   FREQ      DAILY | WEEKLY | MONTHLY | YEARLY
///   INTERVAL  every N periods (default 1)
///   BYDAY     WEEKLY: list of weekdays (MO,WE,FR)
///             MONTHLY: one weekday with an ordinal (2TU = 2nd Tuesday,
///             -1FR = last Friday)
///   BYMONTHDAY MONTHLY: day of the month (defaults to the start's day)
///   COUNT     number of occurrences
///   UNTIL     last possible date (inclusive)
///
/// All dates here are *wall-clock* times in the user's zone (plain DateTime
/// values whose fields are the local date and time). Converting to and from
/// UTC is the caller's job; see [RepeatSeries].
library;

enum Freq { daily, weekly, monthly, yearly }

class ByDay {
  /// 1 = Monday ... 7 = Sunday, like [DateTime.weekday].
  final int weekday;

  /// For MONTHLY: 1..4 for the nth weekday, -1 for the last one. Null in
  /// WEEKLY rules.
  final int? ordinal;

  const ByDay(this.weekday, [this.ordinal]);

  static const _codes = ['MO', 'TU', 'WE', 'TH', 'FR', 'SA', 'SU'];

  static ByDay? parse(String s) {
    final m = RegExp(r'^([+-]?\d)?(MO|TU|WE|TH|FR|SA|SU)$').firstMatch(s);
    if (m == null) return null;
    final ord = m.group(1) == null ? null : int.parse(m.group(1)!);
    return ByDay(_codes.indexOf(m.group(2)!) + 1, ord);
  }

  @override
  String toString() => '${ordinal ?? ''}${_codes[weekday - 1]}';

  @override
  bool operator ==(Object other) =>
      other is ByDay && other.weekday == weekday && other.ordinal == ordinal;

  @override
  int get hashCode => Object.hash(weekday, ordinal);
}

class RRule {
  final Freq freq;
  final int interval;
  final List<ByDay> byDay;
  final int? byMonthDay;
  final int? count;

  /// Inclusive last date (time of day ignored).
  final DateTime? until;

  const RRule(
    this.freq, {
    this.interval = 1,
    this.byDay = const [],
    this.byMonthDay,
    this.count,
    this.until,
  });

  /// The rule the old `repeatType` strings meant.
  static RRule? fromRepeatType(String? repeatType) {
    switch (repeatType?.toLowerCase()) {
      case 'daily':
        return const RRule(Freq.daily);
      case 'weekly':
        return const RRule(Freq.weekly);
      case 'monthly':
        return const RRule(Freq.monthly);
      case 'yearly':
        return const RRule(Freq.yearly);
      default:
        return null;
    }
  }

  /// The closest old-style `repeatType`, for screens and filters that only
  /// know those five values.
  String get repeatType => switch (freq) {
    Freq.daily => 'daily',
    Freq.weekly => 'weekly',
    Freq.monthly => 'monthly',
    Freq.yearly => 'yearly',
  };

  /// Parses "FREQ=WEEKLY;BYDAY=MO,WE" (an optional "RRULE:" prefix is
  /// accepted). Returns null for anything outside the supported subset.
  static RRule? tryParse(String? text) {
    if (text == null) return null;
    var s = text.trim();
    if (s.isEmpty) return null;
    if (s.toUpperCase().startsWith('RRULE:')) s = s.substring(6);
    final parts = <String, String>{};
    for (final p in s.split(';')) {
      final i = p.indexOf('=');
      if (i <= 0) continue;
      parts[p.substring(0, i).toUpperCase()] = p.substring(i + 1).toUpperCase();
    }
    final freq = switch (parts['FREQ']) {
      'DAILY' => Freq.daily,
      'WEEKLY' => Freq.weekly,
      'MONTHLY' => Freq.monthly,
      'YEARLY' => Freq.yearly,
      _ => null,
    };
    if (freq == null) return null;
    final interval = int.tryParse(parts['INTERVAL'] ?? '1') ?? 1;
    final byDay = <ByDay>[];
    if (parts['BYDAY'] != null) {
      for (final d in parts['BYDAY']!.split(',')) {
        final b = ByDay.parse(d.trim());
        if (b != null) byDay.add(b);
      }
    }
    final count = int.tryParse(parts['COUNT'] ?? '');
    DateTime? until;
    final u = parts['UNTIL'];
    if (u != null && u.length >= 8) {
      final y = int.tryParse(u.substring(0, 4));
      final mo = int.tryParse(u.substring(4, 6));
      final d = int.tryParse(u.substring(6, 8));
      if (y != null && mo != null && d != null) until = DateTime(y, mo, d);
    }
    return RRule(
      freq,
      interval: interval < 1 ? 1 : interval,
      byDay: byDay,
      byMonthDay: int.tryParse(parts['BYMONTHDAY'] ?? ''),
      count: count != null && count > 0 ? count : null,
      until: count == null ? until : null,
    );
  }

  /// Canonical text, so two equal rules always compare equal as strings.
  @override
  String toString() {
    final b = StringBuffer('FREQ=${freq.name.toUpperCase()}');
    if (interval != 1) b.write(';INTERVAL=$interval');
    if (byDay.isNotEmpty) {
      final days = [...byDay]..sort((a, c) => a.weekday.compareTo(c.weekday));
      b.write(';BYDAY=${days.join(',')}');
    }
    if (byMonthDay != null) b.write(';BYMONTHDAY=$byMonthDay');
    if (count != null) b.write(';COUNT=$count');
    if (until != null) b.write(';UNTIL=${dateKey(until!)}');
    return b.toString();
  }

  /// The same rule without parts implied by [start] (a weekly rule on the
  /// start's own weekday, a monthly rule on the start's own day), so a rule
  /// that a calendar wrote back in long form still compares equal.
  RRule normalizedFor(DateTime start) {
    var days = byDay;
    var dom = byMonthDay;
    if (freq == Freq.weekly &&
        byDay.isNotEmpty &&
        byDay.every((b) => b.weekday == start.weekday)) {
      days = const [];
    }
    if (freq == Freq.monthly && byDay.isEmpty && byMonthDay == start.day) {
      dom = null;
    }
    if (freq == Freq.daily || freq == Freq.yearly) {
      days = const [];
      dom = null;
    }
    if (freq == Freq.weekly) dom = null;
    return RRule(
      freq,
      interval: interval,
      byDay: [for (final d in days) freq == Freq.weekly ? ByDay(d.weekday) : d],
      byMonthDay: dom,
      count: count,
      until: until,
    );
  }

  RRule copyWith({int? count, DateTime? until, bool clearEnd = false}) => RRule(
    freq,
    interval: interval,
    byDay: byDay,
    byMonthDay: byMonthDay,
    count: clearEnd ? null : (count ?? this.count),
    until: clearEnd ? null : (until ?? this.until),
  );

  /// Occurrences of the series that starts at [start] (wall-clock), in order.
  /// [start] is always the first occurrence, as in every calendar app.
  /// Stops after [count]/[until], at [to] if given, or after [maxResults].
  Iterable<DateTime> occurrences(
    DateTime start, {
    DateTime? to,
    int maxResults = 5000,
  }) sync* {
    var produced = 0;
    final lastDay = until == null ? null : _day(until!);
    bool done(DateTime d) =>
        (count != null && produced >= count!) ||
        (lastDay != null && _day(d).isAfter(lastDay)) ||
        (to != null && d.isAfter(to)) ||
        produced >= maxResults;

    // Guards against rules that can never produce another date (e.g. Feb 30).
    var emptyPeriods = 0;
    for (var period = 0; emptyPeriods < 200; period++) {
      final candidates = _candidates(start, period);
      if (candidates.isEmpty) {
        emptyPeriods++;
        continue;
      }
      emptyPeriods = 0;
      for (final c in candidates) {
        if (c.isBefore(start)) continue;
        if (done(c)) return;
        produced++;
        yield c;
      }
    }
  }

  /// Dates in the [period]th period after [start]'s, in order.
  List<DateTime> _candidates(DateTime start, int period) {
    final h = start.hour, mi = start.minute;
    switch (freq) {
      case Freq.daily:
        return [DateTime(start.year, start.month, start.day + period * interval, h, mi)];
      case Freq.weekly:
        final days =
            byDay.isEmpty
                ? [start.weekday]
                : (byDay.map((b) => b.weekday).toSet().toList()..sort());
        final monday = DateTime(
          start.year,
          start.month,
          start.day - (start.weekday - 1) + period * interval * 7,
        );
        return [
          for (final wd in days)
            DateTime(monday.year, monday.month, monday.day + wd - 1, h, mi),
        ];
      case Freq.monthly:
        final y = start.year, m = start.month + period * interval;
        final first = DateTime(y, m, 1);
        if (byDay.isNotEmpty && byDay.first.ordinal != null) {
          final d = nthWeekday(first.year, first.month, byDay.first.weekday,
              byDay.first.ordinal!);
          return d == null ? [] : [DateTime(d.year, d.month, d.day, h, mi)];
        }
        final dom = byMonthDay ?? start.day;
        if (dom > daysInMonth(first.year, first.month)) return [];
        return [DateTime(first.year, first.month, dom, h, mi)];
      case Freq.yearly:
        final y = start.year + period * interval;
        if (start.day > daysInMonth(y, start.month)) return [];
        return [DateTime(y, start.month, start.day, h, mi)];
    }
  }

  /// "Every 2 weeks on Mon, Wed, 10 times" style text for the UI.
  String describe(DateTime start) {
    String every(String unit, String plural) =>
        interval == 1 ? unit : 'Every $interval $plural';
    String base;
    switch (freq) {
      case Freq.daily:
        base = every('Daily', 'days');
      case Freq.weekly:
        final days =
            byDay.isEmpty
                ? [start.weekday]
                : (byDay.map((b) => b.weekday).toSet().toList()..sort());
        final isWeekdays =
            days.length == 5 && days.every((d) => d <= 5) && interval == 1;
        if (isWeekdays) {
          base = 'Every weekday';
        } else if (days.length == 7 && interval == 1) {
          base = 'Daily';
        } else {
          base =
              '${interval == 1 ? 'Weekly' : 'Every $interval weeks'} on ${days.map((d) => weekdayShort[d - 1]).join(', ')}';
        }
      case Freq.monthly:
        final pre = interval == 1 ? 'Monthly' : 'Every $interval months';
        if (byDay.isNotEmpty && byDay.first.ordinal != null) {
          final o = byDay.first.ordinal!;
          final nth = o == -1 ? 'last' : ordinalWord(o);
          base = '$pre on the $nth ${weekdayShort[byDay.first.weekday - 1]}';
        } else {
          base = '$pre on day ${byMonthDay ?? start.day}';
        }
      case Freq.yearly:
        base =
            '${interval == 1 ? 'Yearly' : 'Every $interval years'} on ${start.day} ${monthShort[start.month - 1]}';
    }
    if (count != null) return '$base, $count times';
    if (until != null) {
      return '$base, until ${until!.day} ${monthShort[until!.month - 1]} ${until!.year}';
    }
    return base;
  }

  @override
  bool operator ==(Object other) =>
      other is RRule && other.toString() == toString();

  @override
  int get hashCode => toString().hashCode;
}

// ─── Helpers ────────────────────────────────────────────────────────────────

const weekdayShort = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const monthShort = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

String ordinalWord(int n) =>
    const {1: '1st', 2: '2nd', 3: '3rd', 4: '4th'}[n] ?? '${n}th';

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// The [ordinal]th [weekday] of the month (1..4, or -1 for the last), or null
/// if the month doesn't have one (a 5th Monday, for instance).
DateTime? nthWeekday(int year, int month, int weekday, int ordinal) {
  if (ordinal == -1) {
    final last = DateTime(year, month, daysInMonth(year, month));
    return DateTime(year, month, last.day - ((last.weekday - weekday) % 7));
  }
  final first = DateTime(year, month, 1);
  final day = 1 + ((weekday - first.weekday) % 7) + (ordinal - 1) * 7;
  if (day > daysInMonth(year, month)) return null;
  return DateTime(year, month, day);
}

/// "20261205" — the identity of one occurrence (one per day at most, since
/// the finest supported frequency is daily).
String dateKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}${d.month.toString().padLeft(2, '0')}${d.day.toString().padLeft(2, '0')}';

DateTime? parseDateKey(String key) {
  if (key.length < 8) return null;
  final y = int.tryParse(key.substring(0, 4));
  final m = int.tryParse(key.substring(4, 6));
  final d = int.tryParse(key.substring(6, 8));
  if (y == null || m == null || d == null) return null;
  return DateTime(y, m, d);
}
