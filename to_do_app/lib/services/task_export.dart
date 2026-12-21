import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';

enum ExportFormat { csv, ics }

/// What [TaskExport.build] made: the file text and how many tasks it holds.
class ExportResult {
  final String text;
  final int count;

  /// Tasks left out (ICS: tasks without a date have no place in a calendar).
  final int skipped;
  const ExportResult(this.text, this.count, {this.skipped = 0});
}

/// Exports tasks as CSV (spreadsheets) or ICS (any calendar app). The
/// builders are pure, so they are unit-tested; [share] writes the file and
/// opens the share sheet.
class TaskExport {
  static ExportResult build(
    ExportFormat format,
    List<Task> tasks, {
    DateTime? nowUtc,
  }) => switch (format) {
    ExportFormat.csv => ExportResult(toCsv(tasks), tasks.length),
    ExportFormat.ics => _ics(tasks, nowUtc ?? DateTime.now().toUtc()),
  };

  // ─── CSV ──────────────────────────────────────────────────────────────

  static const csvHeader = [
    'Name',
    'Completed',
    'Due date',
    'Due time',
    'Category',
    'Priority',
    'Starred',
    'Repeat',
    'Reminder',
    'Note',
    'Subtasks',
    'Created',
    'Completed at',
  ];

  /// One row per task, dates and times in the user's time zone. Starts with
  /// a byte-order mark so Excel reads non-English text correctly.
  static String toCsv(List<Task> tasks) {
    final rows = <List<String>>[csvHeader];
    for (final t in tasks) {
      final due = RepeatSeries.dueUtc(t);
      final wall = due == null ? null : RepeatSeries.toWall(due);
      final hasTime = t.dueTime != null && t.dueTime!.isNotEmpty;
      rows.add([
        t.name,
        t.completed ? 'Yes' : 'No',
        wall == null ? '' : _date(wall),
        wall == null || !hasTime ? '' : _time(wall),
        t.category,
        t.priority,
        t.isStarred ? 'Yes' : 'No',
        RepeatSeries.ruleOf(t)?.toString() ?? '',
        _reminder(t),
        t.note ?? '',
        [
          for (final s in t.subtasks) '${s.completed ? '[x]' : '[ ]'} ${s.name}',
        ].join('; '),
        _instant(t.createdAt),
        _instant(t.completedAt),
      ]);
    }
    return '﻿${rows.map((r) => r.map(_csvCell).join(',')).join('\r\n')}\r\n';
  }

  static String _csvCell(String v) {
    // A cell starting with = + - @ would run as a formula in a spreadsheet.
    if (v.isNotEmpty && '=+-@'.contains(v[0])) v = "'$v";
    if (v.contains(RegExp(r'[",\r\n]'))) return '"${v.replaceAll('"', '""')}"';
    return v;
  }

  static String _reminder(Task t) {
    final type = t.reminderType;
    if (type == null || type == 'none' || t.reminderAmount < 0) return '';
    if (t.reminderAmount == 0) return 'At due time';
    final unit =
        t.reminderAmount == 1 && type.endsWith('s')
            ? type.substring(0, type.length - 1)
            : type;
    return '${t.reminderAmount} $unit before';
  }

  /// A stored UTC timestamp as local "yyyy-MM-dd HH:mm", or ''.
  static String _instant(String? raw) {
    if (raw == null || raw == 'none') return '';
    final at = DateTime.tryParse(raw);
    if (at == null) return '';
    // Stored values are UTC, some without the trailing Z.
    final utc = at.isUtc
        ? at
        : DateTime.utc(at.year, at.month, at.day, at.hour, at.minute, at.second);
    final wall = RepeatSeries.toWall(utc);
    return '${_date(wall)} ${_time(wall)}';
  }

  static String _two(int v) => v.toString().padLeft(2, '0');
  static String _date(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${_two(d.month)}-${_two(d.day)}';
  static String _time(DateTime d) => '${_two(d.hour)}:${_two(d.minute)}';

  // ─── ICS ──────────────────────────────────────────────────────────────

  /// Same length the app gives events in synced calendars.
  static const _eventLength = Duration(minutes: 30);

  static ExportResult _ics(List<Task> tasks, DateTime nowUtc) {
    final out = <String>[
      'BEGIN:VCALENDAR',
      'VERSION:2.0',
      'PRODID:-//To-Do App//Task export//EN',
      'CALSCALE:GREGORIAN',
      'METHOD:PUBLISH',
    ];
    var count = 0, skipped = 0;
    for (final t in tasks) {
      final f = TaskFields.of(t);
      final start = RepeatSeries.parseIsoMinute(f['start'] as String?);
      if (start == null || t.name.trim().isEmpty) {
        skipped++;
        continue;
      }
      count++;
      out.add('BEGIN:VEVENT');
      out.add('UID:${t.id}@todo-app');
      out.add('DTSTAMP:${_icsUtc(nowUtc)}');
      out.add('DTSTART:${_icsUtc(start)}');
      out.add('DTEND:${_icsUtc(start.add(_eventLength))}');
      out.add('SUMMARY:${_icsText(t.name.trim())}');
      final desc = [
        if ((t.note ?? '').trim().isNotEmpty) t.note!.trim(),
        for (final s in t.subtasks) '${s.completed ? '[x]' : '[ ]'} ${s.name}',
        if (t.completed) 'Completed',
      ].join('\n');
      if (desc.isNotEmpty) out.add('DESCRIPTION:${_icsText(desc)}');
      if (t.category.isNotEmpty && t.category != 'None') {
        out.add('CATEGORIES:${_icsText(t.category)}');
      }
      out.add('PRIORITY:${switch (t.priority) {
        'High' => 1,
        'Low' => 9,
        _ => 5,
      }}');
      final rule = f['rrule'] as String? ?? '';
      if (rule.isNotEmpty) {
        out.add('RRULE:${_untilAsUtc(rule)}');
        final ex = _exdates(t, start);
        if (ex.isNotEmpty) out.add('EXDATE:${ex.join(',')}');
      }
      out.add('END:VEVENT');
    }
    out.add('END:VCALENDAR');
    return ExportResult(
      '${out.map(_fold).join('\r\n')}\r\n',
      count,
      skipped: skipped,
    );
  }

  /// The app writes UNTIL as a local date; with a UTC DTSTART the standard
  /// wants a UTC date-time, so it becomes the end of that local day.
  static String _untilAsUtc(String rule) =>
      rule.replaceFirstMapped(RegExp(r'UNTIL=(\d{4})(\d{2})(\d{2})(?=;|$)'), (m) {
        final end = RepeatSeries.fromWall(DateTime(
          int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!), 23, 59));
        return 'UNTIL=${_icsUtc(end)}';
      });

  /// Removed occurrences: local-date keys "yyyyMMdd" at the series' local
  /// start time, as UTC instants.
  static List<String> _exdates(Task t, DateTime startUtc) {
    final startWall = RepeatSeries.toWall(startUtc);
    final out = <String>[];
    for (final key in t.exDates) {
      if (key.length != 8) continue;
      final y = int.tryParse(key.substring(0, 4));
      final m = int.tryParse(key.substring(4, 6));
      final d = int.tryParse(key.substring(6, 8));
      if (y == null || m == null || d == null) continue;
      out.add(_icsUtc(RepeatSeries.fromWall(
        DateTime(y, m, d, startWall.hour, startWall.minute),
      )));
    }
    return out;
  }

  static String _icsUtc(DateTime t) {
    final u = t.toUtc();
    return '${u.year.toString().padLeft(4, '0')}${_two(u.month)}${_two(u.day)}'
        'T${_two(u.hour)}${_two(u.minute)}00Z';
  }

  static String _icsText(String v) => v
      .replaceAll('\\', '\\\\')
      .replaceAll(';', '\\;')
      .replaceAll(',', '\\,')
      .replaceAll(RegExp(r'\r\n|\r|\n'), '\\n');

  /// RFC 5545 line folding: lines longer than 75 bytes continue on the next
  /// line after a space. Never splits a character.
  static String _fold(String line) {
    if (utf8.encode(line).length <= 75) return line;
    final parts = <String>[];
    final buf = StringBuffer();
    var bytes = 0;
    for (final r in line.runes) {
      final ch = String.fromCharCode(r);
      final n = utf8.encode(ch).length;
      final limit = parts.isEmpty ? 75 : 74; // continuation lines start with a space
      if (bytes + n > limit) {
        parts.add(buf.toString());
        buf.clear();
        bytes = 0;
      }
      buf.write(ch);
      bytes += n;
    }
    parts.add(buf.toString());
    return parts.join('\r\n ');
  }

  // ─── Sharing ──────────────────────────────────────────────────────────

  /// Writes the export to a temporary file and opens the share sheet (save
  /// to Files, Drive, e-mail...). Returns what was exported.
  static Future<ExportResult> share(ExportFormat format, List<Task> tasks) async {
    final result = build(format, tasks);
    final dir = await getTemporaryDirectory();
    final now = DateTime.now();
    final ext = format == ExportFormat.csv ? 'csv' : 'ics';
    final file = File('${dir.path}/tasks-${_date(now)}.$ext');
    await file.writeAsString(result.text, flush: true);
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile(
            file.path,
            mimeType: format == ExportFormat.csv ? 'text/csv' : 'text/calendar',
          ),
        ],
        subject: AppStrings.current.navTasks,
      ),
    );
    return result;
  }
}
