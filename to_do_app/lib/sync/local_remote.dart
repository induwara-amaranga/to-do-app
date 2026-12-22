import 'package:device_calendar/device_calendar.dart' as dc;
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';

/// Android calendar adapter (device_calendar).
///
/// The provider has no custom fields, so the app's task id rides on the last
/// line of the description as "[todo:<id>]" (after an invisible zero-width
/// space) and is stripped again when reading. The plugin only lists
/// occurrences inside a window, so a series' start is reported as its
/// earliest occurrence in that window ([RemoteEvent.approximateStart]).
class LocalRemote implements CalendarRemote, WindowedRemote, ImportableRemote {
  LocalRemote({dc.DeviceCalendarPlugin? plugin, this.mayAskPermission = true})
    : _plugin = plugin ?? dc.DeviceCalendarPlugin(shouldInitTimezone: false);

  final dc.DeviceCalendarPlugin _plugin;

  /// False in background sync, where there is no screen to ask on.
  final bool mayAskPermission;
  static final _marker = RegExp(r'\s*​?\[todo:([A-Za-z0-9\-@]+)\]\s*$');

  @override
  String get key => 'local';

  @override
  Future<void> prepare() async {
    var p = await _plugin.hasPermissions();
    if (!(p.isSuccess && p.data == true) && mayAskPermission) {
      p = await _plugin.requestPermissions();
    }
    if (!(p.isSuccess && p.data == true)) {
      throw StateError('Calendar permission was not granted');
    }
  }

  static const _window = Duration(days: 730);

  /// Kept a little inside the fetched window so edge cases never count as
  /// deletions.
  @override
  bool covers(DateTime startUtc) {
    final now = DateTime.now().toUtc();
    const margin = Duration(days: 7);
    return startUtc.isAfter(now.subtract(_window - margin)) &&
        startUtc.isBefore(now.add(_window - margin));
  }

  @override
  Future<List<RemoteEvent>> listAll(String calendarId) async {
    final now = DateTime.now();
    final res = await _plugin.retrieveEvents(
      calendarId,
      dc.RetrieveEventsParams(
        startDate: now.subtract(_window),
        endDate: now.add(_window),
      ),
    );
    if (!res.isSuccess) {
      throw StateError('Could not read the calendar: ${res.errors.map((e) => e.errorMessage).join('; ')}');
    }
    // A series comes back once per occurrence, all with the same eventId.
    final first = <String, dc.Event>{};
    for (final e in res.data ?? const <dc.Event>[]) {
      final id = e.eventId;
      if (id == null || e.start == null) continue;
      final seen = first[id];
      if (seen == null || e.start!.isBefore(seen.start!)) first[id] = e;
    }
    return [for (final e in first.values) _toRemote(e)];
  }

  @override
  Future<RemoteEvent> create(String calendarId, Fields fields, String taskId) async {
    final id = await _write(calendarId, null, fields, taskId);
    await _pushExdates(calendarId, id, fields, null);
    return RemoteEvent(id: id, fields: fields, todoAppId: taskId, writerId: EventMarker.installId.isEmpty ? null : EventMarker.installId);
  }

  @override
  Future<RemoteEvent> update(
    String calendarId,
    String eventId,
    Fields fields,
    String taskId, {
    Fields? previous,
    String? etag,
  }) async {
    final id = await _write(calendarId, eventId, fields, taskId);
    await _pushExdates(calendarId, id, fields, previous);
    return RemoteEvent(id: id, fields: fields, todoAppId: taskId, writerId: EventMarker.installId.isEmpty ? null : EventMarker.installId);
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    await _plugin.deleteEvent(calendarId, eventId);
  }

  Future<String> _write(String calendarId, String? eventId, Fields f, String taskId) async {
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?)!;
    final s = tz.TZDateTime.from(start, tz.local);
    final notes = (f['notes'] as String?) ?? '';
    final event = dc.Event(
      calendarId,
      eventId: eventId,
      title: titleForCalendar(f),
      description: '${notes.isEmpty ? '' : '$notes\n'}​[todo:${EventMarker.encode(taskId)}]',
      start: s,
      end: s.add(const Duration(minutes: 30)),
      recurrenceRule: _ruleToDevice(RRule.tryParse(f['rrule'] as String?), RepeatSeries.toWall(start)),
    );
    final r = await _plugin.createOrUpdateEvent(event);
    if (r == null || !r.isSuccess || r.data == null) {
      if (eventId != null) throw RemoteGoneException('update failed for $eventId');
      throw StateError('Could not write the event: ${r?.errors.map((e) => e.errorMessage).join('; ')}');
    }
    return r.data!;
  }

  Future<void> _pushExdates(String calendarId, String eventId, Fields f, Fields? previous) async {
    if (((f['rrule'] as String?) ?? '').isEmpty) return;
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?)!;
    final wall = RepeatSeries.toWall(start);
    final added = splitKeys(f['exdates'] as String?).difference(
      splitKeys(previous?['exdates'] as String?),
    );
    for (final key in added) {
      final d = parseDateKey(key);
      if (d == null) continue;
      final occ = RepeatSeries.fromWall(DateTime(d.year, d.month, d.day, wall.hour, wall.minute));
      await _plugin.deleteEventInstance(
        calendarId,
        eventId,
        occ.millisecondsSinceEpoch,
        occ.add(const Duration(minutes: 30)).millisecondsSinceEpoch,
        false,
      );
    }
  }

  /// The occurrences from today to [_window] ahead, grouped back into their
  /// series ([groupForImport]).
  @override
  Future<List<RemoteEvent>> listForImport(
    String calendarId, {
    DateTime? nowUtc,
  }) async {
    final nowWall = RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc());
    final todayWall = DateTime(nowWall.year, nowWall.month, nowWall.day);
    final endWall = todayWall.add(_window);
    final res = await _plugin.retrieveEvents(
      calendarId,
      dc.RetrieveEventsParams(
        startDate: RepeatSeries.fromWall(todayWall),
        endDate: RepeatSeries.fromWall(endWall),
      ),
    );
    if (!res.isSuccess) {
      throw StateError('Could not read the calendar: ${res.errors.map((e) => e.errorMessage).join('; ')}');
    }
    return groupForImport(
      res.data ?? const <dc.Event>[],
      todayWall: todayWall,
      endWall: endWall,
    );
  }

  /// The Android calendar lists a series once per occurrence, all with the
  /// series' event id, and cannot say which occurrences were cancelled. So
  /// a series starts at its first occurrence in the window, and a date the
  /// rule produces but that has no occurrence was cancelled (or moved: a
  /// moved occurrence is an event of its own, imported as a one-off). A
  /// COUNT becomes an UNTIL on the last occurrence, since the occurrences
  /// before the window are unknown.
  @visibleForTesting
  static List<RemoteEvent> groupForImport(
    List<dc.Event> occurrences, {
    required DateTime todayWall,
    required DateTime endWall,
  }) {
    final byId = <String, List<dc.Event>>{};
    for (final e in occurrences) {
      if (e.eventId == null || e.start == null) continue;
      (byId[e.eventId!] ??= []).add(e);
    }
    final out = <RemoteEvent>[];
    for (final list in byId.values) {
      list.sort((a, b) => a.start!.compareTo(b.start!));
      final first = list.first;
      final (title, completed) = parseCalendarTitle(first.title);
      var notes = first.description ?? '';
      String? marker;
      final m = _marker.firstMatch(notes);
      if (m != null) {
        marker = m.group(1);
        notes = notes.substring(0, m.start);
      }
      final startUtc = _importStart(first);
      var rule = _ruleFromDevice(first.recurrenceRule);
      final exdates = <String>{};
      if (rule != null) {
        final present = {
          for (final e in list) dateKey(RepeatSeries.toWall(_importStart(e))),
        };
        final lastWall = RepeatSeries.toWall(_importStart(list.last));
        if (rule.count != null) {
          rule = RRule(
            rule.freq,
            interval: rule.interval,
            byDay: rule.byDay,
            byMonthDay: rule.byMonthDay,
            until: DateTime(lastWall.year, lastWall.month, lastWall.day),
          );
        }
        for (final o in rule.occurrences(
          RepeatSeries.toWall(startUtc),
          to: endWall,
        )) {
          if (!present.contains(dateKey(o))) exdates.add(dateKey(o));
        }
      }
      out.add(RemoteEvent(
        id: first.eventId!,
        todoAppId: EventMarker.decode(marker).taskId,
        fields: {
          'title': title,
          'notes': notes.trim(),
          'start': RepeatSeries.isoMinute(startUtc),
          'rrule': normalizedRule(rule, startUtc),
          'exdates': joinKeys(exdates),
          'completed': completed,
        },
      ));
    }
    return out;
  }

  /// An occurrence's start as a UTC instant. All-day events are stored at
  /// 00:00 UTC on their date; they start at 00:00 on that date in the
  /// user's zone instead.
  static DateTime _importStart(dc.Event e) {
    final utc = e.start!.toUtc();
    if (e.allDay == true) {
      return RepeatSeries.fromWall(DateTime(utc.year, utc.month, utc.day));
    }
    return utc;
  }

  RemoteEvent _toRemote(dc.Event e) {
    final (title, completed) = parseCalendarTitle(e.title);
    var notes = e.description ?? '';
    String? marker;
    final m = _marker.firstMatch(notes);
    if (m != null) {
      marker = m.group(1);
      notes = notes.substring(0, m.start);
    }
    final rule = _ruleFromDevice(e.recurrenceRule);
    return RemoteEvent(
      id: e.eventId!,
      todoAppId: EventMarker.decode(marker).taskId,
      writerId: EventMarker.decode(marker).writer,
      approximateStart: rule != null,
      fields: {
        'title': title,
        'notes': notes.trim(),
        'start': RepeatSeries.isoMinute(e.start!.toUtc()),
        'rrule': normalizedRule(rule, e.start!.toUtc()),
        'completed': completed,
        // 'exdates' absent: the plugin doesn't expose exceptions.
      },
    );
  }

  static const _weekNumbers = {
    1: dc.WeekNumber.First,
    2: dc.WeekNumber.Second,
    3: dc.WeekNumber.Third,
    4: dc.WeekNumber.Fourth,
    -1: dc.WeekNumber.Last,
  };

  static dc.RecurrenceRule? _ruleToDevice(RRule? r, DateTime wall) {
    if (r == null) return null;
    final freq = switch (r.freq) {
      Freq.daily => dc.RecurrenceFrequency.Daily,
      Freq.weekly => dc.RecurrenceFrequency.Weekly,
      Freq.monthly => dc.RecurrenceFrequency.Monthly,
      Freq.yearly => dc.RecurrenceFrequency.Yearly,
    };
    List<dc.DayOfWeek>? days;
    dc.WeekNumber? week;
    int? dayOfMonth;
    dc.MonthOfYear? month;
    if (r.freq == Freq.weekly) {
      final wd = r.byDay.isEmpty ? [wall.weekday] : r.byDay.map((b) => b.weekday).toList();
      days = [for (final d in wd) dc.DayOfWeek.values[d - 1]];
    } else if (r.freq == Freq.monthly) {
      if (r.byDay.isNotEmpty && r.byDay.first.ordinal != null) {
        days = [dc.DayOfWeek.values[r.byDay.first.weekday - 1]];
        week = _weekNumbers[r.byDay.first.ordinal];
      } else {
        dayOfMonth = r.byMonthDay ?? wall.day;
      }
    } else if (r.freq == Freq.yearly) {
      month = dc.MonthOfYear.values[wall.month - 1];
      dayOfMonth = wall.day;
    }
    return dc.RecurrenceRule(
      freq,
      interval: r.interval,
      totalOccurrences: r.count,
      endDate: r.count == null ? r.until : null,
      daysOfWeek: days,
      weekOfMonth: week,
      dayOfMonth: dayOfMonth,
      monthOfYear: month,
    );
  }

  static RRule? _ruleFromDevice(dc.RecurrenceRule? r) {
    if (r == null || r.recurrenceFrequency == null) return null;
    final interval = (r.interval ?? 1) < 1 ? 1 : (r.interval ?? 1);
    final until = r.endDate == null ? null : DateTime(r.endDate!.year, r.endDate!.month, r.endDate!.day);
    final days = [for (final d in r.daysOfWeek ?? const <dc.DayOfWeek>[]) d.index + 1];
    switch (r.recurrenceFrequency!) {
      case dc.RecurrenceFrequency.Daily:
        return RRule(Freq.daily, interval: interval, count: r.totalOccurrences, until: until);
      case dc.RecurrenceFrequency.Weekly:
        return RRule(
          Freq.weekly,
          interval: interval,
          byDay: [for (final d in days) ByDay(d)],
          count: r.totalOccurrences,
          until: until,
        );
      case dc.RecurrenceFrequency.Monthly:
        if (days.isNotEmpty && r.weekOfMonth != null) {
          final ord = _weekNumbers.entries.firstWhere((e) => e.value == r.weekOfMonth).key;
          return RRule(Freq.monthly,
              interval: interval, byDay: [ByDay(days.first, ord)], count: r.totalOccurrences, until: until);
        }
        return RRule(Freq.monthly,
            interval: interval, byMonthDay: r.dayOfMonth, count: r.totalOccurrences, until: until);
      case dc.RecurrenceFrequency.Yearly:
        return RRule(Freq.yearly, interval: interval, count: r.totalOccurrences, until: until);
    }
  }
}
