/// Git-style three-way merge for one task against one calendar.
///
/// Like git, the merge needs three versions: the *base* (what both sides had
/// after the last successful sync), the *local* (the task in the app now) and
/// the *remote* (the event in the calendar now). With the base it can tell
/// which side changed each field:
///
///   local == remote            → nothing to do
///   local == base              → only the calendar changed → take remote
///   remote == base             → only the app changed      → take local
///   otherwise                  → both changed: a conflict, settled per field
///
/// Fields are merged independently, so renaming a task in Outlook while
/// moving its time in the app merges cleanly, the way git merges edits on
/// different lines.
library;

typedef Fields = Map<String, Object?>;

/// The fields every calendar can store. Anything else (priority, category,
/// subtasks, reminders) lives only in the app and is never merged.
const syncedFields = [
  'title',
  'notes',
  'start',
  'rrule',
  'exdates',
  'completed',
];

class MergeResult {
  final Fields merged;
  final List<String> conflicts;
  const MergeResult(this.merged, this.conflicts);
}

/// Merges [local] and [remote] against [base].
///
/// A field missing from [remote] means "this calendar can't report it" (e.g.
/// Outlook cancelled occurrences); it is treated as unchanged on the remote
/// side. A null [base] means there is no common ancestor yet (first sync of
/// an existing pair): the remote is assumed unchanged, so the app wins.
MergeResult mergeFields({
  required Fields? base,
  required Fields local,
  required Fields remote,
  DateTime? localAt,
  DateTime? remoteAt,
}) {
  final out = <String, Object?>{};
  final conflicts = <String>[];
  for (final f in syncedFields) {
    final l = local[f];
    final b = base == null ? (remote.containsKey(f) ? remote[f] : l) : base[f];
    final r = remote.containsKey(f) ? remote[f] : b;
    if (l == r) {
      out[f] = l;
    } else if (l == b) {
      out[f] = r; // only the calendar changed: fast-forward
    } else if (r == b) {
      out[f] = l; // only the app changed: fast-forward
    } else {
      conflicts.add(f);
      out[f] = _resolve(f, l, r, localAt, remoteAt);
    }
  }
  return MergeResult(out, conflicts);
}

Object? _resolve(String f, Object? l, Object? r, DateTime? lAt, DateTime? rAt) {
  switch (f) {
    case 'notes':
      // Keep both, like git's conflict markers, instead of losing text.
      final ls = (l as String?) ?? '', rs = (r as String?) ?? '';
      if (ls.isEmpty) return rs;
      if (rs.isEmpty) return ls;
      return '$ls\n---\n$rs';
    case 'exdates':
      // A removed occurrence removed on either side stays removed.
      return joinKeys({...splitKeys(l as String?), ...splitKeys(r as String?)});
    case 'completed':
      return l == true || r == true; // done wins
    default:
      // Last writer wins; with no remote timestamp the app wins.
      if (rAt != null && lAt != null && rAt.isAfter(lAt)) return r;
      return l;
  }
}

/// Whether the remote must be written so that it matches [merged]. Fields a
/// calendar can't report are compared against the base instead.
bool remoteNeedsUpdate(Fields merged, Fields remote, Fields? base) {
  for (final f in syncedFields) {
    if (remote.containsKey(f)) {
      if (merged[f] != remote[f]) return true;
    } else if (base == null || merged[f] != base[f]) {
      // Unknown on the remote and changed since the last sync (or never
      // synced): push it.
      if (base != null || (merged[f] != null && merged[f] != '')) return true;
    }
  }
  return false;
}

bool fieldsEqual(Fields a, Fields? b) {
  if (b == null) return false;
  for (final f in syncedFields) {
    if (a[f] != b[f]) return false;
  }
  return true;
}

Set<String> splitKeys(String? s) =>
    (s == null || s.isEmpty) ? <String>{} : s.split(',').where((e) => e.isNotEmpty).toSet();

String joinKeys(Iterable<String> keys) => (keys.toSet().toList()..sort()).join(',');
