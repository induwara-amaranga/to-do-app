import 'package:to_do_app/sync/recurrence.dart';

/// What [QuickAddParser] understood in a line like "Gym every Mon and Wed 7pm".
class QuickAddResult {
  /// The text with the date, time and repeat words taken out.
  final String title;

  /// The (first) due day, a local date at midnight.
  final DateTime? date;

  /// Time of day, local. Both null when no time was given.
  final int? hour;
  final int? minute;

  /// The repeat rule, if the text asked for one.
  final RRule? rule;

  const QuickAddResult({
    required this.title,
    this.date,
    this.hour,
    this.minute,
    this.rule,
  });

  /// Whether anything besides the title was found.
  bool get understood => date != null || hour != null || rule != null;

  @override
  String toString() =>
      'QuickAddResult($title, $date, ${hour == null ? '-' : '$hour:$minute'}, $rule)';
}

/// A small local parser for quick add: no network, English only. It finds
/// a date ("tomorrow", "fri", "next monday", "dec 24", "in 3 days"), a time
/// ("7pm", "at 19:30", "noon", "tonight") and a repeat ("every day",
/// "every Mon and Wed", "every 2 weeks", "weekdays", "monthly on the 15th")
/// and returns the rest as the title. Text it doesn't understand stays in the
/// title; the AI button is the fallback for those.
class QuickAddParser {
  static const _dayWords = {
    'monday': 1, 'mon': 1, 'tuesday': 2, 'tues': 2, 'tue': 2,
    'wednesday': 3, 'wed': 3, 'thursday': 4, 'thurs': 4, 'thur': 4, 'thu': 4,
    'friday': 5, 'fri': 5, 'saturday': 6, 'sat': 6, 'sunday': 7, 'sun': 7,
  };
  static const _fullDays = {
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday',
  };
  static const _monthWords = {
    'january': 1, 'jan': 1, 'february': 2, 'feb': 2, 'march': 3, 'mar': 3,
    'april': 4, 'apr': 4, 'may': 5, 'june': 6, 'jun': 6, 'july': 7, 'jul': 7,
    'august': 8, 'aug': 8, 'september': 9, 'sept': 9, 'sep': 9,
    'october': 10, 'oct': 10, 'november': 11, 'nov': 11, 'december': 12, 'dec': 12,
  };
  static const _numberWords = {
    'a': 1, 'an': 1, 'one': 1, 'two': 2, 'three': 3, 'four': 4, 'five': 5,
    'six': 6, 'seven': 7, 'eight': 8, 'nine': 9, 'ten': 10,
  };

  // Longest names first, so "monday" wins over "mon".
  static final _day = '(?:${(_dayWords.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})s?';
  static final _month = '(?:${(_monthWords.keys.toList()..sort((a, b) => b.length - a.length)).join('|')})';
  static final _dayList = '$_day(?:\\s*(?:,|&|\\band\\b)\\s*(?:and\\s+)?$_day)*';
  static const _ord = r'(\d{1,2})(?:st|nd|rd|th)?';
  static const _unit = r'(day|days|week|weeks|month|months|year|years)';

  static QuickAddResult parse(String input, {DateTime? now}) {
    final clock = now ?? DateTime.now();
    final today = DateTime(clock.year, clock.month, clock.day);
    final text = input;
    // Matched parts are blanked out here so later patterns can't reuse them.
    var mask = text; // every pattern ignores case

    RegExpMatch? take(String pattern) {
      final m = RegExp(pattern, caseSensitive: false).firstMatch(mask);
      if (m == null) return null;
      mask = mask.replaceRange(m.start, m.end, ' ' * (m.end - m.start));
      return m;
    }

    int? hour, minute;
    DateTime? date;
    RRule? rule;

    void setTime(int h, int m) {
      hour ??= h;
      minute ??= m;
    }

    // ── Repeat ──────────────────────────────────────────────────────────
    RegExpMatch? m;
    if ((m = take(r'\b(?:every|each)\s+(other\s+)?(?:(\d+|two|three|four|five|six)\s+)?' '$_unit' r'\b')) != null) {
      final n = m!.group(2) == null ? 1 : (int.tryParse(m.group(2)!) ?? _numberWords[m.group(2)!.toLowerCase()] ?? 1);
      rule = RRule(_freqOf(m.group(3)!), interval: m.group(1) != null ? 2 : n);
    } else if ((m = take(r'\b(?:every\s+)?week\s?days\b|\bevery\s+weekday\b')) != null) {
      rule = const RRule(Freq.weekly, byDay: [ByDay(1), ByDay(2), ByDay(3), ByDay(4), ByDay(5)]);
    } else if ((m = take(r'\b(?:every\s+)?weekends?\b')) != null) {
      rule = const RRule(Freq.weekly, byDay: [ByDay(6), ByDay(7)]);
    } else if ((m = take('\\b(?:every|each)\\s+(other\\s+)?($_dayList)\\b')) != null) {
      rule = RRule(Freq.weekly, interval: m!.group(1) != null ? 2 : 1, byDay: _days(m.group(2)!));
    } else if ((m = take(r'\b(?:every|each)\s+(morning|afternoon|evening|night)\b')) != null) {
      rule = const RRule(Freq.daily);
      final (h, mm) = _partOfDay(m!.group(1)!);
      setTime(h, mm);
    } else if ((m = take(r'\b(daily|everyday|nightly|weekly|fortnightly|biweekly|monthly|yearly|annually)\b')) != null) {
      rule = switch (m!.group(1)!.toLowerCase()) {
        'weekly' => const RRule(Freq.weekly),
        'fortnightly' || 'biweekly' => const RRule(Freq.weekly, interval: 2),
        'monthly' => const RRule(Freq.monthly),
        'yearly' || 'annually' => const RRule(Freq.yearly),
        'nightly' => const RRule(Freq.daily),
        _ => const RRule(Freq.daily),
      };
      if (m.group(1)!.toLowerCase() == 'nightly') setTime(21, 0);
    } else if ((m = take('\\b(?:on\\s+)?((?:mondays|tuesdays|wednesdays|thursdays|fridays|saturdays|sundays)(?:\\s*(?:,|&|\\band\\b)\\s*(?:and\\s+)?$_day)*)\\b')) != null) {
      // "Gym mondays and thursdays": a plural day means every week.
      rule = RRule(Freq.weekly, byDay: _days(m!.group(1)!));
    }

    // "every month on the 15th" / "monthly on the 1st"
    int? monthDay;
    if (rule != null && rule.freq == Freq.monthly) {
      // A day number needs its suffix ("15th"), so "Pay 3 bills" stays a title.
      final d = take(r'\b(?:on\s+)?(?:the\s+)?(\d{1,2})(?:st|nd|rd|th)\b(?:\s+of\s+(?:the|each|every)\s+month\b)?');
      final n = d == null ? null : int.tryParse(d.group(1)!);
      if (n != null && n >= 1 && n <= 31) {
        monthDay = n;
        rule = RRule(Freq.monthly, interval: rule.interval, byMonthDay: n);
      }
    }

    // ── Time ────────────────────────────────────────────────────────────
    if ((m = take(r'(?:\b(?:at|by|@)\s*)?\b(\d{1,2})(?::|\.)?(\d{2})?\s*(am|pm|a\.m\.|p\.m\.)(?=\s|$|[,.!?])')) != null) {
      var h = int.parse(m!.group(1)!);
      final mm = int.tryParse(m.group(2) ?? '') ?? 0;
      final pm = m.group(3)!.toLowerCase().startsWith('p');
      if (h == 12) h = 0;
      if (pm) h += 12;
      if (h < 24 && mm < 60) setTime(h, mm);
    } else if ((m = take(r'(?:\b(?:at|by)\s+|@\s*)?\b([01]?\d|2[0-3]):([0-5]\d)\b')) != null) {
      setTime(int.parse(m!.group(1)!), int.parse(m.group(2)!));
    } else if ((m = take(r'(?:\b(?:at|by)\s+|@\s*)(\d{1,2})\b(?!\s*(?:st|nd|rd|th|days?|weeks?|months?|years?|%))')) != null) {
      // "at 7": no am/pm. 1–6 are read as afternoon, 7–11 as morning.
      var h = int.parse(m!.group(1)!);
      if (h >= 1 && h <= 6) h += 12;
      if (h < 24) setTime(h, 0);
    } else if ((m = take(r'\b(?:at\s+)?(noon|midday|midnight)\b')) != null) {
      final w = m!.group(1)!.toLowerCase();
      w == 'midnight' ? setTime(23, 59) : setTime(12, 0);
    }

    // ── Date ────────────────────────────────────────────────────────────
    if ((m = take(r'\btonight\b')) != null) {
      date = today;
      setTime(20, 0);
    }
    if (date == null && (m = take(r'\b(?:the\s+)?day\s+after\s+tomorrow\b')) != null) {
      date = today.add(const Duration(days: 2));
    }
    if (date == null && (m = take(r'\b(?:on\s+|by\s+|due\s+)?(today)\b')) != null) {
      date = today;
    }
    if (date == null && (m = take(r'\b(?:on\s+|by\s+|due\s+)?(tomorrow|tomorow|tmrw|tmr|tmrow)\b')) != null) {
      date = today.add(const Duration(days: 1));
    }
    if (date == null &&
        (m = take(r'\bin\s+(\d+|a|an|one|two|three|four|five|six|seven|eight|nine|ten)\s+' '$_unit' r'\b')) != null) {
      final n = int.tryParse(m!.group(1)!) ?? _numberWords[m.group(1)!.toLowerCase()] ?? 1;
      date = _addUnit(today, _freqOf(m.group(2)!), n);
    }
    if (date == null && (m = take(r'\bnext\s+(week|month|year)\b')) != null) {
      date = _addUnit(today, _freqOf(m!.group(1)!), 1);
    }
    if (date == null && (m = take(r'\b(\d{4})-(\d{2})-(\d{2})\b')) != null) {
      date = _validDate(int.parse(m!.group(1)!), int.parse(m.group(2)!), int.parse(m.group(3)!));
    }
    if (date == null &&
        (m = take('\\b(?:on\\s+|by\\s+|due\\s+)?($_month)\\.?\\s+$_ord(?:,?\\s+(\\d{4}))?\\b')) != null) {
      date = _monthDate(today, m!.group(1)!, int.parse(m.group(2)!), m.group(3));
    }
    if (date == null &&
        (m = take('\\b(?:on\\s+|by\\s+|due\\s+)?(?:the\\s+)?$_ord\\s+(?:of\\s+)?($_month)\\b\\.?(?:,?\\s+(\\d{4}))?')) != null) {
      date = _monthDate(today, m!.group(2)!, int.parse(m.group(1)!), m.group(3));
    }
    if (date == null && (m = take('\\b(?:(?:on|by|due)\\s+)?(this|next|on|by)\\s+($_day)\\b')) != null) {
      final wd = _dayWords[_singular(m!.group(2)!)]!;
      final word = m.group(1)!.toLowerCase();
      date = _nextWeekday(today, wd, includeToday: word == 'this');
    }
    if (date == null && (m = take('\\b(${_fullDays.join('|')})\\b')) != null) {
      date = _nextWeekday(today, _dayWords[m!.group(1)!.toLowerCase()]!, includeToday: false);
    }
    if (date == null && rule == null && (m = take(r'\b(?:on\s+)?the\s+(\d{1,2})(?:st|nd|rd|th)\b')) != null) {
      final n = int.parse(m!.group(1)!);
      if (n >= 1 && n <= 31) date = _nextMonthDay(today, n);
    }
    if ((m = take(r'\b(?:in\s+the\s+|this\s+)?(morning|afternoon|evening)\b')) != null) {
      final (h, mm) = _partOfDay(m!.group(1)!);
      setTime(h, mm);
    } else if ((m = take(r'\bat\s+night\b')) != null) {
      setTime(21, 0);
    }

    // ── Fill in what follows from the rest ──────────────────────────────
    bool passed(DateTime day) =>
        hour != null &&
        day == today &&
        DateTime(day.year, day.month, day.day, hour!, minute ?? 0).isBefore(clock);

    final r = rule;
    if (date == null && r != null) {
      if (r.freq == Freq.weekly && r.byDay.isNotEmpty) {
        // The first listed day from today on.
        for (var i = 0; i < 8 && date == null; i++) {
          final d = today.add(Duration(days: i));
          if (r.byDay.any((b) => b.weekday == d.weekday) && !passed(d)) date = d;
        }
      } else if (monthDay != null) {
        date = _nextMonthDay(today, monthDay, includeToday: !passed(today));
      } else {
        date = passed(today) ? today.add(const Duration(days: 1)) : today;
      }
    }
    if (date == null && hour != null) {
      date = passed(today) ? today.add(const Duration(days: 1)) : today;
    }

    return QuickAddResult(
      title: _cleanTitle(mask, text),
      date: date,
      hour: hour,
      minute: hour == null ? null : (minute ?? 0),
      rule: rule,
    );
  }

  // ─── Helpers ──────────────────────────────────────────────────────────

  static const _connectors = {
    'at', 'on', 'by', 'every', 'each', 'in', 'the', 'and', 'due', 'from', 'of', '@', '&', '-', ',',
  };

  /// [original]'s characters wherever [mask] wasn't blanked, tidied up.
  static String _cleanTitle(String mask, String original) {
    final b = StringBuffer();
    for (var i = 0; i < original.length; i++) {
      b.write(mask.codeUnitAt(i) == 32 && original.codeUnitAt(i) != 32 ? ' ' : original[i]);
    }
    var words = b.toString().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    bool dangling(String w) => _connectors.contains(w.toLowerCase().replaceAll(RegExp(r'[,.]$'), ''));
    while (words.isNotEmpty && dangling(words.last)) {
      words.removeLast();
    }
    while (words.length > 1 && dangling(words.first) && words.first.toLowerCase() != 'the') {
      words.removeAt(0);
    }
    var title = words.join(' ').replaceAll(RegExp(r'\s+([,.!?])'), r'$1').trim();
    title = title.replaceAll(RegExp(r'[,\-–]+$'), '').trim();
    return title;
  }

  static Freq _freqOf(String unit) => switch (unit.toLowerCase()) {
    'day' || 'days' => Freq.daily,
    'week' || 'weeks' => Freq.weekly,
    'month' || 'months' => Freq.monthly,
    _ => Freq.yearly,
  };

  static String _singular(String day) {
    final d = day.toLowerCase();
    return _dayWords.containsKey(d) ? d : d.substring(0, d.length - 1);
  }

  static List<ByDay> _days(String list) {
    final found = <int>{};
    for (final w in RegExp(_day, caseSensitive: false).allMatches(list)) {
      final wd = _dayWords[_singular(w.group(0)!)];
      if (wd != null) found.add(wd);
    }
    return [for (final d in found.toList()..sort()) ByDay(d)];
  }

  static (int, int) _partOfDay(String word) => switch (word.toLowerCase()) {
    'morning' => (9, 0),
    'afternoon' => (15, 0),
    'evening' => (18, 0),
    _ => (21, 0),
  };

  static DateTime _addUnit(DateTime day, Freq unit, int n) => switch (unit) {
    Freq.daily => day.add(Duration(days: n)),
    Freq.weekly => day.add(Duration(days: 7 * n)),
    Freq.monthly => _clampDate(day.year, day.month + n, day.day),
    Freq.yearly => _clampDate(day.year + n, day.month, day.day),
  };

  /// [day] in month [month] of [year], moved back to the month's last day
  /// when the month is shorter (Jan 31 + 1 month = Feb 28).
  static DateTime _clampDate(int year, int month, int day) {
    final first = DateTime(year, month, 1);
    final last = DateTime(first.year, first.month + 1, 0).day;
    return DateTime(first.year, first.month, day > last ? last : day);
  }

  static DateTime? _validDate(int y, int m, int d) {
    final v = DateTime(y, m, d);
    return v.year == y && v.month == m && v.day == d ? v : null;
  }

  /// "dec 24": this year, or next year if that day has passed.
  static DateTime? _monthDate(DateTime today, String monthWord, int day, String? year) {
    final month = _monthWords[monthWord.toLowerCase()];
    if (month == null) return null;
    final y = int.tryParse(year ?? '');
    if (y != null) return _validDate(y, month, day);
    final thisYear = _validDate(today.year, month, day);
    if (thisYear != null && !thisYear.isBefore(today)) return thisYear;
    return _validDate(today.year + 1, month, day);
  }

  static DateTime _nextWeekday(DateTime today, int weekday, {required bool includeToday}) {
    var ahead = (weekday - today.weekday) % 7;
    if (ahead == 0 && !includeToday) ahead = 7;
    return today.add(Duration(days: ahead));
  }

  /// The next date (from today on) that falls on day [n] of a month.
  static DateTime _nextMonthDay(DateTime today, int n, {bool includeToday = true}) {
    for (var i = 0; i < 24; i++) {
      final first = DateTime(today.year, today.month + i, 1);
      final d = _validDate(first.year, first.month, n);
      if (d == null) continue;
      if (d.isAfter(today) || (includeToday && d == today)) return d;
    }
    return today;
  }
}
