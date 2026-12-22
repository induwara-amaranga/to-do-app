import 'package:googleapis/calendar/v3.dart' as gcal;
import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';

/// Google Calendar adapter. The app's task id is stored in the event's
/// private extended properties, so events are matched by identity, never
/// by title.
class GoogleRemote implements CalendarRemote, ImportableRemote {
  static const markerKey = 'todoAppId';

  @override
  String get key => 'google';

  gcal.CalendarApi get _api {
    final api = GoogleAuthService.calendarApi;
    if (api == null) throw const NotSignedInException();
    return api;
  }

  @override
  Future<void> prepare() async {
    if (!await GoogleAuthService.ensureApisReady()) {
      throw GoogleAuthService.lastError ?? const NotSignedInException();
    }
  }

  @override
  Future<List<RemoteEvent>> listAll(String calendarId) async {
    final out = <RemoteEvent>[];
    String? page;
    do {
      final res = await _api.events.list(
        calendarId,
        singleEvents: false, // series masters, not one event per occurrence
        showDeleted: false,
        maxResults: 2500,
        pageToken: page,
      );
      for (final e in res.items ?? const <gcal.Event>[]) {
        // A moved/edited single occurrence of a series: part of its master.
        if (e.recurringEventId != null) continue;
        if (e.status == 'cancelled') continue;
        final r = _toRemote(e);
        if (r != null) out.add(r);
      }
      page = res.nextPageToken;
    } while (page != null);
    return out;
  }

  @override
  Future<RemoteEvent> create(String calendarId, Fields fields, String taskId) async {
    final created = await _api.events.insert(
      _toEvent(fields, taskId),
      calendarId,
      sendUpdates: 'none',
    );
    return _toRemote(created) ?? RemoteEvent(id: created.id!, fields: fields, todoAppId: taskId, writerId: EventMarker.installId.isEmpty ? null : EventMarker.installId);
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
    try {
      final e = _toEvent(fields, taskId);
      // A one-off event must have its recurrence cleared explicitly.
      e.recurrence ??= [];
      final updated = await _api.events.patch(
        e,
        calendarId,
        eventId,
        sendUpdates: 'none', // never email attendees on a task edit
      );
      return _toRemote(updated) ?? RemoteEvent(id: eventId, fields: fields, todoAppId: taskId, writerId: EventMarker.installId.isEmpty ? null : EventMarker.installId);
    } on gcal.DetailedApiRequestError catch (e) {
      if (e.status == 404 || e.status == 410) throw RemoteGoneException('$e');
      if (e.status == 412) throw const RemoteConflictException();
      rethrow;
    }
  }

  @override
  Future<void> delete(String calendarId, String eventId) async {
    try {
      await _api.events.delete(calendarId, eventId, sendUpdates: 'none');
    } on gcal.DetailedApiRequestError catch (e) {
      if (e.status == 404 || e.status == 410) return; // already gone
      rethrow;
    }
  }

  // ─── Mapping ──────────────────────────────────────────────────────────

  /// Series masters with their EXDATEs, plus the occurrences that were
  /// cancelled (added to their master's removed dates) or moved (removed
  /// from the master and listed as one-off events). Only events that end
  /// today or later; a series counts until its last occurrence.
  @override
  Future<List<RemoteEvent>> listForImport(
    String calendarId, {
    DateTime? nowUtc,
  }) async {
    final nowWall = RepeatSeries.toWall(nowUtc ?? DateTime.now().toUtc());
    final from = RepeatSeries.fromWall(
      DateTime(nowWall.year, nowWall.month, nowWall.day),
    );
    final masters = <RemoteEvent>[];
    final removed = <String, Set<String>>{};
    final moved = <RemoteEvent>[];
    String? page;
    do {
      final res = await _api.events.list(
        calendarId,
        // With both false, cancelled occurrences of a series still come back
        // (status "cancelled"), which is how removed dates are found.
        singleEvents: false,
        showDeleted: false,
        timeMin: from,
        maxResults: 2500,
        pageToken: page,
      );
      for (final e in res.items ?? const <gcal.Event>[]) {
        final master = e.recurringEventId;
        if (master != null) {
          final original = _originalKey(e.originalStartTime);
          if (original != null) {
            (removed[master] ??= <String>{}).add(original);
          }
          if (e.status != 'cancelled') {
            final r = _toRemote(e);
            if (r != null) {
              moved.add(RemoteEvent(
                id: r.id,
                fields: {...r.fields, 'rrule': '', 'exdates': ''},
                todoAppId: r.todoAppId,
              ));
            }
          }
          continue;
        }
        if (e.status == 'cancelled') continue;
        final r = _toRemote(e);
        if (r != null) masters.add(r);
      }
      page = res.nextPageToken;
    } while (page != null);

    return [
      for (final m in masters)
        (m.fields['rrule'] as String? ?? '').isEmpty || removed[m.id] == null
            ? m
            : RemoteEvent(
              id: m.id,
              todoAppId: m.todoAppId,
              fields: {
                ...m.fields,
                'exdates': joinKeys({
                  ...splitKeys(m.fields['exdates'] as String?),
                  ...removed[m.id]!,
                }),
              },
            ),
      ...moved,
    ];
  }

  /// The local date key of an occurrence's original start.
  static String? _originalKey(gcal.EventDateTime? t) {
    if (t == null) return null;
    if (t.dateTime != null) {
      return dateKey(RepeatSeries.toWall(t.dateTime!.toUtc()));
    }
    final d = t.date;
    return d == null ? null : dateKey(DateTime(d.year, d.month, d.day));
  }

  static gcal.Event _toEvent(Fields f, String taskId) {
    final start = RepeatSeries.parseIsoMinute(f['start'] as String?)!;
    final zone = tz.local.name;
    final rrule = (f['rrule'] as String?) ?? '';
    final recurrence = <String>[];
    if (rrule.isNotEmpty) {
      recurrence.add('RRULE:$rrule');
      final ex = splitKeys(f['exdates'] as String?);
      if (ex.isNotEmpty) {
        // Excluded occurrences as local wall times in the event's zone.
        final wall = RepeatSeries.toWall(start);
        String two(int v) => v.toString().padLeft(2, '0');
        final times = (ex.toList()..sort())
            .map((k) => '${k}T${two(wall.hour)}${two(wall.minute)}00')
            .join(',');
        recurrence.add('EXDATE;TZID=$zone:$times');
      }
    }
    return gcal.Event(
      summary: titleForCalendar(f),
      description: (f['notes'] as String?) ?? '',
      start: gcal.EventDateTime(dateTime: start, timeZone: zone),
      end: gcal.EventDateTime(
        dateTime: start.add(const Duration(minutes: 30)),
        timeZone: zone,
      ),
      recurrence: recurrence.isEmpty ? null : recurrence,
      extendedProperties: gcal.EventExtendedProperties(
        private: {markerKey: EventMarker.encode(taskId)},
      ),
    );
  }

  static RemoteEvent? _toRemote(gcal.Event e) {
    final id = e.id;
    if (id == null) return null;
    DateTime? start = e.start?.dateTime?.toUtc();
    if (start == null && e.start?.date != null) {
      // All-day event: its date at 00:00 in the user's zone.
      final d = e.start!.date!;
      start = RepeatSeries.fromWall(DateTime(d.year, d.month, d.day));
    }
    if (start == null) return null;
    final (title, completed) = parseCalendarTitle(e.summary);
    String rrule = '';
    final ex = <String>{};
    for (final line in e.recurrence ?? const <String>[]) {
      final upper = line.toUpperCase();
      if (upper.startsWith('RRULE:')) {
        rrule = normalizedRule(RRule.tryParse(line), start);
      } else if (upper.startsWith('EXDATE')) {
        ex.addAll(_exdateKeys(line));
      }
    }
    final marker = EventMarker.decode(e.extendedProperties?.private?[markerKey]);
    return RemoteEvent(
      id: id,
      etag: e.etag,
      todoAppId: marker.taskId,
      writerId: marker.writer,
      updated: e.updated?.toUtc(),
      fields: {
        'title': title,
        'notes': (e.description ?? '').trim(),
        'start': RepeatSeries.isoMinute(start),
        'rrule': rrule,
        'exdates': rrule.isEmpty ? '' : joinKeys(ex),
        'completed': completed,
      },
    );
  }

  /// "EXDATE;TZID=Asia/Colombo:20261214T063000,20261221T063000",
  /// "EXDATE:20261214T010000Z" or "EXDATE;VALUE=DATE:20261214" → local date
  /// keys.
  static Iterable<String> _exdateKeys(String line) sync* {
    final i = line.indexOf(':');
    if (i < 0) return;
    for (final v in line.substring(i + 1).split(',')) {
      final s = v.trim();
      if (s.length < 8) continue;
      if (s.endsWith('Z') && s.length >= 15) {
        final utc = DateTime.tryParse(
          '${s.substring(0, 4)}-${s.substring(4, 6)}-${s.substring(6, 8)}T'
          '${s.substring(9, 11)}:${s.substring(11, 13)}:00Z',
        );
        if (utc != null) yield dateKey(RepeatSeries.toWall(utc));
      } else {
        yield s.substring(0, 8);
      }
    }
  }
}
