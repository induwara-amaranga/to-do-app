import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';

/// Outlook adapter (Microsoft Graph). The app's task id is stored as a
/// single-value extended property on each event.
///
/// Reads ask Graph for UTC times and plain-text bodies, and follow every
/// @odata.nextLink (Graph pages /events at 10 by default, which used to hide
/// most events). Removed occurrences are pushed (by deleting the instance)
/// but Graph v1.0 does not report them back, so 'exdates' is left out of
/// what this adapter reads.
class OutlookRemote implements CalendarRemote, ImportableRemote {
  static const _graph = 'https://graph.microsoft.com/v1.0';
  static const markerPropId =
      'String {7c4f2a1e-9b3d-4e8a-a6f1-2d5c8b9e0f13} Name todoAppId';

  @override
  String get key => 'outlook';

  String get _token {
    final t = OutlookAuthService.accessToken;
    if (t == null) throw const NotSignedInException();
    return t;
  }

  Map<String, String> get _headers => {
    'Authorization': 'Bearer $_token',
    'Content-Type': 'application/json',
    'Prefer': 'outlook.timezone="UTC", outlook.body-content-type="text"',
  };

  @override
  Future<void> prepare() async {
    await OutlookAuthService.acquireTokenSilently();
    _token; // throws when signed out
  }

  void _check(http.Response r, {bool allowGone = false}) {
    if (r.statusCode >= 200 && r.statusCode < 300) return;
    if (r.statusCode == 404 || r.statusCode == 410) {
      if (allowGone) return;
      throw RemoteGoneException(r.body);
    }
    if (r.statusCode == 412) throw const RemoteConflictException();
    throw ServiceHttpException(r.statusCode, r.body);
  }

  @override
  Future<List<RemoteEvent>> listAll(String calendarId) async {
    final filter = Uri.encodeQueryComponent("id eq '$markerPropId'");
    var url =
        '$_graph/me/calendars/$calendarId/events?\$top=100'
        '&\$select=id,subject,body,start,end,recurrence,type,lastModifiedDateTime,isCancelled'
        '&\$expand=singleValueExtendedProperties(\$filter=$filter)';
    final out = <RemoteEvent>[];
    while (true) {
      final r = await http.get(Uri.parse(url), headers: _headers);
      _check(r);
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      for (final e in (data['value'] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final type = m['type'] as String?;
        if (type == 'occurrence' || type == 'exception') continue;
        if (m['isCancelled'] == true) continue;
        final re = _toRemote(m);
        if (re != null) out.add(re);
      }
      final next = data['@odata.nextLink'] as String?;
      if (next == null) break;
      url = next;
    }
    return out;
  }

  @override
  Future<RemoteEvent> create(String calendarId, Fields fields, String taskId) async {
    final r = await http.post(
      Uri.parse('$_graph/me/calendars/$calendarId/events'),
      headers: _headers,
      body: jsonEncode(_toBody(fields, taskId)),
    );
    _check(r);
    final m = jsonDecode(r.body) as Map<String, dynamic>;
    final id = m['id'] as String;
    await _pushExdates(id, fields, null);
    return RemoteEvent(
      id: id,
      etag: m['@odata.etag'] as String?,
      fields: fields,
      todoAppId: taskId,
      writerId: EventMarker.installId.isEmpty ? null : EventMarker.installId,
    );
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
    final body = _toBody(fields, taskId);
    if (body['recurrence'] == null) body['recurrence'] = null; // clear it
    final r = await http.patch(
      Uri.parse('$_graph/me/calendars/$calendarId/events/$eventId'),
      headers: {..._headers, if (etag != null) 'If-Match': etag},
      body: jsonEncode(body),
    );
    _check(r);
    final m = jsonDecode(r.body) as Map<String, dynamic>;
    await _pushExdates(eventId, fields, previous);
    return RemoteEvent(
      id: eventId,
      etag: m['@odata.etag'] as String?,
      fields: fields,
      todoAppId: taskId,
      writerId: EventMarker.installId.isEmpty ? null : EventMarker.installId,
    );
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    final r = await http.delete(
      Uri.parse('$_graph/me/calendars/$calendarId/events/$eventId'),
      headers: _headers,
    );
    _check(r, allowGone: true);
  }

  /// Graph has no EXDATE: a removed occurrence is deleted as an instance.
  Future<void> _pushExdates(String masterId, Fields fields, Fields? previous) async {
    if (((fields['rrule'] as String?) ?? '').isEmpty) return;
    final now = splitKeys(fields['exdates'] as String?);
    final before = splitKeys(previous?['exdates'] as String?);
    for (final key in now.difference(before)) {
      final day = parseDateKey(key);
      if (day == null) continue;
      final from = RepeatSeries.fromWall(day).toIso8601String();
      final to = RepeatSeries.fromWall(DateTime(day.year, day.month, day.day + 1))
          .toIso8601String();
      final r = await http.get(
        Uri.parse(
          '$_graph/me/events/$masterId/instances?startDateTime=$from&endDateTime=$to&\$select=id',
        ),
        headers: _headers,
      );
      if (r.statusCode != 200) continue;
      for (final inst in (jsonDecode(r.body)['value'] as List? ?? const [])) {
        await http.delete(
          Uri.parse('$_graph/me/events/${inst['id']}'),
          headers: _headers,
        );
      }
    }
  }

  // ─── Mapping ──────────────────────────────────────────────────────────

  /// How far ahead a series' occurrences are checked for cancelled and
  /// moved ones (Graph v1.0 doesn't report them on the series itself).
  static const importWindow = Duration(days: 366);

  /// Series masters and single events; for each series, the occurrences of
  /// the next [importWindow] are compared with what the rule produces: a
  /// missing one was cancelled, a moved one ("exception") is removed from
  /// the series and listed as a one-off event.
  @override
  Future<List<RemoteEvent>> listForImport(
    String calendarId, {
    DateTime? nowUtc,
  }) async {
    final filter = Uri.encodeQueryComponent("id eq '$markerPropId'");
    var url =
        '$_graph/me/calendars/$calendarId/events?\$top=100'
        '&\$select=id,subject,body,start,end,recurrence,type,lastModifiedDateTime,isCancelled'
        '&\$expand=singleValueExtendedProperties(\$filter=$filter)';
    final events = <RemoteEvent>[];
    while (true) {
      final r = await http.get(Uri.parse(url), headers: _headers);
      _check(r);
      final data = jsonDecode(r.body) as Map<String, dynamic>;
      for (final e in (data['value'] as List? ?? const [])) {
        final m = e as Map<String, dynamic>;
        final type = m['type'] as String?;
        if (type == 'occurrence' || type == 'exception') continue;
        if (m['isCancelled'] == true) continue;
        final re = _toRemote(m);
        if (re != null) events.add(re);
      }
      final next = data['@odata.nextLink'] as String?;
      if (next == null) break;
      url = next;
    }

    final nowWall = RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc());
    final todayWall = DateTime(nowWall.year, nowWall.month, nowWall.day);
    final fromUtc = RepeatSeries.fromWall(todayWall);
    final toWall = todayWall.add(importWindow);
    final toUtc = RepeatSeries.fromWall(toWall);
    String iso(DateTime utc) => '${utc.toIso8601String().substring(0, 19)}Z';

    final out = <RemoteEvent>[];
    for (final ev in events) {
      final rule = RRule.tryParse(ev.fields['rrule'] as String?);
      final start = RepeatSeries.parseIsoMinute(ev.fields['start'] as String?);
      if (rule == null || start == null) {
        out.add(ev);
        continue;
      }
      final present = <String>{};
      final removed = <String>{};
      var instancesUrl =
          '$_graph/me/events/${ev.id}/instances'
          '?startDateTime=${iso(fromUtc)}&endDateTime=${iso(toUtc)}'
          '&\$top=100&\$select=id,subject,body,start,type,originalStart,isCancelled';
      while (true) {
        final r = await http.get(Uri.parse(instancesUrl), headers: _headers);
        _check(r);
        final data = jsonDecode(r.body) as Map<String, dynamic>;
        for (final e in (data['value'] as List? ?? const [])) {
          final m = e as Map<String, dynamic>;
          final original =
              DateTime.tryParse(m['originalStart'] as String? ?? '')?.toUtc() ??
              _graphUtc((m['start'] as Map?)?['dateTime'] as String?);
          if (original == null) continue;
          final key = dateKey(RepeatSeries.toWall(original));
          present.add(key);
          if (m['type'] == 'exception') {
            removed.add(key);
            final moved = m['isCancelled'] == true ? null : _toRemote(m);
            if (moved != null) {
              out.add(RemoteEvent(
                id: moved.id,
                fields: {...moved.fields, 'rrule': '', 'exdates': ''},
              ));
            }
          }
        }
        final next = data['@odata.nextLink'] as String?;
        if (next == null) break;
        instancesUrl = next;
      }
      for (final o in rule.occurrences(RepeatSeries.toWall(start), to: toWall)) {
        if (o.isBefore(todayWall)) continue;
        if (!present.contains(dateKey(o))) removed.add(dateKey(o));
      }
      out.add(RemoteEvent(
        id: ev.id,
        todoAppId: ev.todoAppId,
        fields: {...ev.fields, 'exdates': joinKeys(removed)},
      ));
    }
    return out;
  }

  /// "2026-12-05T06:30:00.0000000" (UTC, no suffix) → a UTC DateTime.
  static DateTime? _graphUtc(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.length >= 19 ? raw.substring(0, 19) : raw;
    return DateTime.tryParse('${trimmed}Z');
  }

  static String _wallIso(DateTime wall) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${wall.year.toString().padLeft(4, '0')}-${two(wall.month)}-${two(wall.day)}T${two(wall.hour)}:${two(wall.minute)}:00';
  }

  static Map<String, dynamic> _toBody(Fields f, String taskId) {
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?)!;
    final zone = tz.local.name;
    // Local wall time + IANA zone, so a weekly rule keeps its local weekday.
    final wall = RepeatSeries.toWall(start);
    final wallEnd = RepeatSeries.toWall(start.add(const Duration(minutes: 30)));
    final rule = RRule.tryParse(f['rrule'] as String?);
    return {
      'subject': titleForCalendar(f),
      'body': {'contentType': 'text', 'content': (f['notes'] as String?) ?? ''},
      'start': {'dateTime': _wallIso(wall), 'timeZone': zone},
      'end': {'dateTime': _wallIso(wallEnd), 'timeZone': zone},
      'recurrence': rule == null ? null : _recurrenceOf(rule, wall, zone),
      'singleValueExtendedProperties': [
        {'id': markerPropId, 'value': EventMarker.encode(taskId)},
      ],
    };
  }

  static const _dayNames = [
    'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday',
  ];
  static const _indexNames = {1: 'first', 2: 'second', 3: 'third', 4: 'fourth', -1: 'last'};

  static Map<String, dynamic> _recurrenceOf(RRule r, DateTime wall, String zone) {
    String two(int v) => v.toString().padLeft(2, '0');
    String date(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
    final Map<String, dynamic> pattern;
    switch (r.freq) {
      case Freq.daily:
        pattern = {'type': 'daily', 'interval': r.interval};
      case Freq.weekly:
        final days = r.byDay.isEmpty ? [wall.weekday] : r.byDay.map((b) => b.weekday).toList();
        pattern = {
          'type': 'weekly',
          'interval': r.interval,
          'daysOfWeek': [for (final d in days) _dayNames[d - 1]],
          'firstDayOfWeek': 'monday',
        };
      case Freq.monthly:
        if (r.byDay.isNotEmpty && r.byDay.first.ordinal != null) {
          pattern = {
            'type': 'relativeMonthly',
            'interval': r.interval,
            'daysOfWeek': [_dayNames[r.byDay.first.weekday - 1]],
            'index': _indexNames[r.byDay.first.ordinal] ?? 'first',
          };
        } else {
          pattern = {
            'type': 'absoluteMonthly',
            'interval': r.interval,
            'dayOfMonth': r.byMonthDay ?? wall.day,
          };
        }
      case Freq.yearly:
        pattern = {
          'type': 'absoluteYearly',
          'interval': r.interval,
          'month': wall.month,
          'dayOfMonth': wall.day,
        };
    }
    final Map<String, dynamic> range = {
      // The series starts on the task's own date (it used to be "today").
      'startDate': date(wall),
      'recurrenceTimeZone': zone,
      'type': 'noEnd',
    };
    if (r.count != null) {
      range['type'] = 'numbered';
      range['numberOfOccurrences'] = r.count;
    } else if (r.until != null) {
      range['type'] = 'endDate';
      range['endDate'] = date(r.until!);
    }
    return {'pattern': pattern, 'range': range};
  }

  static RRule? _ruleOf(Map<String, dynamic>? rec) {
    if (rec == null) return null;
    final p = rec['pattern'] as Map<String, dynamic>? ?? const {};
    final range = rec['range'] as Map<String, dynamic>? ?? const {};
    final interval = (p['interval'] as num?)?.toInt() ?? 1;
    int? count;
    DateTime? until;
    if (range['type'] == 'numbered') {
      count = (range['numberOfOccurrences'] as num?)?.toInt();
    } else if (range['type'] == 'endDate') {
      until = DateTime.tryParse(range['endDate'] as String? ?? '');
    }
    List<int> days() => [
      for (final d in (p['daysOfWeek'] as List? ?? const []))
        _dayNames.indexOf(d.toString().toLowerCase()) + 1,
    ].where((d) => d > 0).toList();
    switch (p['type']) {
      case 'daily':
        return RRule(Freq.daily, interval: interval, count: count, until: until);
      case 'weekly':
        return RRule(
          Freq.weekly,
          interval: interval,
          byDay: [for (final d in days()) ByDay(d)],
          count: count,
          until: until,
        );
      case 'absoluteMonthly':
        return RRule(
          Freq.monthly,
          interval: interval,
          byMonthDay: (p['dayOfMonth'] as num?)?.toInt(),
          count: count,
          until: until,
        );
      case 'relativeMonthly':
        final d = days();
        final idx = _indexNames.entries
            .firstWhere((e) => e.value == p['index'], orElse: () => const MapEntry(1, 'first'))
            .key;
        return RRule(
          Freq.monthly,
          interval: interval,
          byDay: [if (d.isNotEmpty) ByDay(d.first, idx)],
          count: count,
          until: until,
        );
      case 'absoluteYearly':
      case 'relativeYearly':
        return RRule(Freq.yearly, interval: interval, count: count, until: until);
      default:
        return null;
    }
  }

  static RemoteEvent? _toRemote(Map<String, dynamic> m) {
    final id = m['id'] as String?;
    final startRaw = (m['start'] as Map?)?['dateTime'] as String?;
    if (id == null || startRaw == null) return null;
    // Graph returns "2026-12-05T06:30:00.0000000" (UTC because of the Prefer
    // header) with no zone suffix: read it as UTC, not as device time.
    final trimmed = startRaw.length >= 19 ? startRaw.substring(0, 19) : startRaw;
    final start = DateTime.tryParse('${trimmed}Z');
    if (start == null) return null;
    final (title, completed) = parseCalendarTitle(m['subject'] as String?);
    final rule = _ruleOf(m['recurrence'] as Map<String, dynamic>?);
    String? marker;
    for (final p in (m['singleValueExtendedProperties'] as List? ?? const [])) {
      if ((p['id'] as String?)?.toLowerCase() == markerPropId.toLowerCase()) {
        marker = p['value'] as String?;
      }
    }
    return RemoteEvent(
      id: id,
      etag: m['@odata.etag'] as String?,
      todoAppId: EventMarker.decode(marker).taskId,
      writerId: EventMarker.decode(marker).writer,
      updated: DateTime.tryParse(m['lastModifiedDateTime'] as String? ?? '')?.toUtc(),
      fields: {
        'title': title,
        'notes': (((m['body'] as Map?)?['content'] as String?) ?? '').trim(),
        'start': RepeatSeries.isoMinute(start),
        'rrule': normalizedRule(rule, start),
        'completed': completed,
        // 'exdates' deliberately absent: not reported by Graph v1.0.
      },
    );
  }
}
