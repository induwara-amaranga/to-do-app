import 'package:timezone/timezone.dart' as tz;
import 'package:to_do_app/sync/merge.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';

/// Reads the events of an .ics file (RFC 5545) into the same [RemoteEvent]
/// shape the calendar adapters produce, for [CalendarImport]:
///
/// - each VEVENT is one event; a repeating one keeps its RRULE and EXDATEs;
/// - an override (a VEVENT with RECURRENCE-ID) removes that occurrence from
///   its series and, unless cancelled, becomes a one-off event of its own;
/// - DTSTART in UTC ("...Z"), with a TZID, floating (user's zone) or a date
///   (all-day: 00:00 in the user's zone) all become a UTC instant.
///
/// Rules outside what the app supports (e.g. FREQ=HOURLY) are dropped and
/// the event is read as a one-off on its DTSTART.
class IcsReader {
  static List<RemoteEvent> parse(String content) {
    final events = <_Vevent>[];
    _Vevent? current;
    var depth = 0; // nested blocks inside a VEVENT (VALARM)
    for (final line in _unfold(content)) {
      final p = _Prop.parse(line);
      if (p == null) continue;
      if (p.name == 'BEGIN') {
        if (current != null) {
          depth++;
        } else if (p.value.toUpperCase() == 'VEVENT') {
          current = _Vevent();
        }
        continue;
      }
      if (p.name == 'END') {
        if (current == null) continue;
        if (depth > 0) {
          depth--;
        } else if (p.value.toUpperCase() == 'VEVENT') {
          events.add(current);
          current = null;
        }
        continue;
      }
      if (current != null && depth == 0) current.props.add(p);
    }

    final masters = <String, _Vevent>{};
    final overrides = <_Vevent>[];
    var n = 0;
    for (final e in events) {
      e.uid = e.first('UID')?.value.trim() ?? 'no-uid-${n++}';
      if (e.first('RECURRENCE-ID') != null) {
        overrides.add(e);
      } else {
        masters[e.uid] = e;
      }
    }

    final removed = <String, Set<String>>{};
    final out = <RemoteEvent>[];
    for (final o in overrides) {
      final rid = o.first('RECURRENCE-ID')!;
      final original = _instant(rid);
      if (original != null) {
        (removed[o.uid] ??= {}).add(dateKey(RepeatSeries.toWall(original)));
      }
      if (o.cancelled) continue;
      final f = _fields(o, oneOff: true);
      if (f != null) out.add(RemoteEvent(id: '${o.uid}@${rid.value}', fields: f));
    }
    for (final m in masters.values) {
      if (m.cancelled) continue;
      final f = _fields(m, oneOff: false, extraRemoved: removed[m.uid]);
      if (f != null) out.insert(0, RemoteEvent(id: m.uid, fields: f));
    }
    return out;
  }

  static Fields? _fields(
    _Vevent e, {
    required bool oneOff,
    Set<String>? extraRemoved,
  }) {
    final dtstart = e.first('DTSTART');
    final start = dtstart == null ? null : _instant(dtstart);
    if (start == null) return null;
    final rule = oneOff ? null : RRule.tryParse(e.first('RRULE')?.value);
    final ex = <String>{...?extraRemoved};
    if (rule != null) {
      for (final p in e.all('EXDATE')) {
        for (final v in p.value.split(',')) {
          final at = _instant(_Prop(p.name, p.params, v.trim()));
          if (at != null) ex.add(dateKey(RepeatSeries.toWall(at)));
        }
      }
    }
    return {
      'title': _text(e.first('SUMMARY')?.value ?? '').trim(),
      'notes': _text(e.first('DESCRIPTION')?.value ?? '').trim(),
      'start': RepeatSeries.isoMinute(start),
      'rrule': normalizedRule(rule, start),
      'exdates': rule == null ? '' : joinKeys(ex),
      'completed': false,
    };
  }

  /// A DTSTART / EXDATE / RECURRENCE-ID value as a UTC instant.
  static DateTime? _instant(_Prop p) {
    final v = p.value.trim();
    final m = RegExp(
      r'^(\d{4})(\d{2})(\d{2})(?:T(\d{2})(\d{2})(\d{2})?(Z)?)?$',
    ).firstMatch(v);
    if (m == null) return null;
    int g(int i) => int.parse(m.group(i) ?? '0');
    final y = g(1), mo = g(2), d = g(3);
    if (m.group(4) == null || p.params['VALUE']?.toUpperCase() == 'DATE') {
      return RepeatSeries.fromWall(DateTime(y, mo, d)); // all day
    }
    final h = g(4), mi = g(5), s = g(6);
    if (m.group(7) != null) return DateTime.utc(y, mo, d, h, mi, s);
    final zone = p.params['TZID'];
    if (zone != null) {
      try {
        final name = zone.replaceAll('"', '').trim();
        return tz.TZDateTime(tz.getLocation(name), y, mo, d, h, mi, s).toUtc();
      } catch (_) {
        // A zone name the database doesn't know (e.g. Windows names):
        // read the time in the user's zone, like a floating time.
      }
    }
    return RepeatSeries.fromWall(DateTime(y, mo, d, h, mi, s));
  }

  static String _text(String v) => v.replaceAllMapped(
    RegExp(r'\\([nN,;\\])'),
    (m) => switch (m.group(1)!) {
      'n' || 'N' => '\n',
      final c => c,
    },
  );

  /// Lines with folded continuations (a leading space or tab) joined.
  static Iterable<String> _unfold(String content) sync* {
    final lines = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');
    final buf = StringBuffer();
    for (final line in lines) {
      if (line.startsWith(' ') || line.startsWith('\t')) {
        buf.write(line.substring(1));
        continue;
      }
      if (buf.isNotEmpty) yield buf.toString();
      buf.clear();
      buf.write(line);
    }
    if (buf.isNotEmpty) yield buf.toString();
  }
}

class _Vevent {
  final props = <_Prop>[];
  String uid = '';

  _Prop? first(String name) {
    for (final p in props) {
      if (p.name == name) return p;
    }
    return null;
  }

  Iterable<_Prop> all(String name) => props.where((p) => p.name == name);

  bool get cancelled => first('STATUS')?.value.trim().toUpperCase() == 'CANCELLED';
}

/// One content line: NAME;PARAM=VALUE;...:value
class _Prop {
  final String name;
  final Map<String, String> params;
  final String value;

  const _Prop(this.name, this.params, this.value);

  static _Prop? parse(String line) {
    // The value starts at the first ':' outside a quoted parameter value.
    var quoted = false;
    var colon = -1;
    for (var i = 0; i < line.length; i++) {
      final c = line[i];
      if (c == '"') quoted = !quoted;
      if (c == ':' && !quoted) {
        colon = i;
        break;
      }
    }
    if (colon <= 0) return null;
    final head = line.substring(0, colon).split(';');
    final params = <String, String>{};
    for (final p in head.skip(1)) {
      final i = p.indexOf('=');
      if (i > 0) params[p.substring(0, i).toUpperCase()] = p.substring(i + 1);
    }
    return _Prop(head.first.toUpperCase(), params, line.substring(colon + 1));
  }
}
