import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:hive/hive.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:to_do_app/models/calendar_event.dart';
import 'package:to_do_app/models/deleted_task.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/models/task_template.dart';
import 'package:to_do_app/models/sticky_note.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:uuid/uuid.dart';

const int kCurrentSchemaVersion = 4;

/// Typed persistence layer.
/// - On disk:
///     • [Task] (typeId 0)            in box `tasks`
///     • [CalendarEvent] (typeId 2)   in boxes `localCalTasks`, `googleCalTasks`, `outlookCalTasks`
///     • [SubTask] (typeId 1)         embedded inside Task / CalendarEvent
/// - In memory: kept as `List<Task>` / `List<CalendarEvent>` directly — the
///   same objects Hive stores, no positional-list conversion at either
///   boundary.
///
/// Calendar events are intentionally a *separate* model from Task because
/// their positional schema differs (single-String eventId at index 16 vs.
/// list-of-IDs for tasks). Conflating them caused round-trip data loss in
/// schema v2.
class ToDoDataBase {
  static const _boxTasks = 'tasks';
  static const _boxLocalCal = 'localCalTasks';
  static const _boxGoogleCal = 'googleCalTasks';
  static const _boxOutlookCal = 'outlookCalTasks';
  static const _boxMeta = 'meta';
  static const _boxLegacy = 'mybox';
  static const _boxLinks = 'syncLinks';
  static const _boxBin = 'deletedTasks';

  /// How long deleted tasks stay in the Recently deleted bin.
  static const binDays = 30;

  List<Task> toDoList = [];
  List<CalendarEvent> localCalTasks = [];
  List<CalendarEvent> googleCalTasks = [];
  List<CalendarEvent> outlookCalTasks = [];
  List<String> categories = [];
  List<String> hidingCategories = [];

  Map<String, Set<String>> viewOnlyCalendars = {
    'local': <String>{},
    'google': <String>{},
    'outlook': <String>{},
  };

  Map<String, dynamic> syncToCalendars = {
    'local': 'none',
    'google': 'none',
    'outlook': 'none',
  };

  AppSettings settings = const AppSettings();

  /// One-way calendars (separate from two-way sync), see [OneWayCalendar].
  List<OneWayCalendar> oneWayCalendars = [];

  /// Sync links: one per (calendar, task), keyed "remote|taskId". Each holds
  /// the event id and the merge base of the last successful sync.
  Map<String, SyncLink> links = {};

  /// Tasks deleted in the UI whose Undo window is still open. The sync engine
  /// leaves their calendar events alone until the delete is final.
  final Set<String> pendingDeleteIds = {};

  /// Notification ids of repeat copies merged away by the v4 migration,
  /// cancelled once the notification plugin is ready.
  List<int> notificationsToCancel = [];

  /// Bumped by every write to the task or calendar boxes. Screens and caches
  /// compare it with the value they last saw to know their data went stale
  /// (e.g. a page left on the back stack while another page edited tasks).
  int get dataRevision => _dataRevision;
  set dataRevision(int v) {
    _dataRevision = v;
    onChanged?.call();
  }

  int _dataRevision = 0;

  /// Called after every task or calendar write and every settings save. The
  /// app uses it to redraw the home-screen widgets.
  void Function()? onChanged;

  Box<Task> get _tasksBox => Hive.box<Task>(_boxTasks);
  Box<CalendarEvent> get _localCalBox => Hive.box<CalendarEvent>(_boxLocalCal);
  Box<CalendarEvent> get _googleCalBox =>
      Hive.box<CalendarEvent>(_boxGoogleCal);
  Box<CalendarEvent> get _outlookCalBox =>
      Hive.box<CalendarEvent>(_boxOutlookCal);
  Box get _metaBox => Hive.box(_boxMeta);
  Box get _linksBox => Hive.box(_boxLinks);
  Box get _binBox => Hive.box(_boxBin);

  String get boxPath => _metaBox.path ?? '';

  bool get isFreshInstall =>
      _metaBox.get('schemaVersion') == null && _tasksBox.isEmpty;

  Future<void> openBoxes() async {
    // Register all adapters first so any subsequent openBox call can decode.
    if (!Hive.isAdapterRegistered(0)) Hive.registerAdapter(TaskAdapter());
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(SubTaskAdapter());
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(CalendarEventAdapter());
    }

    // Open meta first so we can read schemaVersion before opening typed boxes.
    await Hive.openBox(_boxMeta);

    // Pre-flight: schemas <3 stored cal tasks as Task (typeId 0). We've moved
    // them to CalendarEvent (typeId 2), so the on-disk types are incompatible.
    // Delete the old boxes so the next openBox creates them fresh.
    // Data is recoverable from the legacy `mybox` migration (if present) or
    // by re-running calendar sync.
    final stored = (_metaBox.get('schemaVersion') as int?) ?? 1;
    if (stored < 3) {
      await Hive.deleteBoxFromDisk(_boxLocalCal);
      await Hive.deleteBoxFromDisk(_boxGoogleCal);
      await Hive.deleteBoxFromDisk(_boxOutlookCal);
    }

    // The pre-typed-model box is only needed for the one-time migration, so
    // don't open (or create) it on every launch.
    final needsLegacy =
        stored < 2 &&
        !Hive.isBoxOpen(_boxLegacy) &&
        await Hive.boxExists(_boxLegacy);

    await Future.wait([
      Hive.openBox<Task>(_boxTasks),
      Hive.openBox<CalendarEvent>(_boxLocalCal),
      Hive.openBox<CalendarEvent>(_boxGoogleCal),
      Hive.openBox<CalendarEvent>(_boxOutlookCal),
      Hive.openBox('fileMetaBox'),
      Hive.openBox(_boxLinks),
      Hive.openBox(_boxBin),
      if (needsLegacy) Hive.openBox(_boxLegacy),
    ]);
    await _migrateTaskKeys();
  }

  void createInitialData() {
    toDoList = [];
    localCalTasks = [];
    googleCalTasks = [];
    outlookCalTasks = [];
    categories = ['None', 'Work', 'Personal', 'Study', 'Others'];
  }

  // ─── Save ───────────────────────────────────────────────────────────────

  // ─── Task storage ───────────────────────────────────────────────────────
  //
  // Tasks are stored under their own `id` and each carries an `order` number;
  // [toDoList] is the box sorted by `order`. Nothing depends on a task's
  // position in the box, so every edit below is a single-record write:
  //   * edit / toggle  -> put(id)
  //   * append         -> put(id) with order = last + 1
  //   * delete         -> delete(id)
  //   * undo-delete / drag-reorder -> put(id) with an order halfway between
  //     its new neighbours (fractional, so there is always room)
  // Only when a gap is exhausted (or orders were left inconsistent by code
  // that edits [toDoList] directly) does a write fall back to renumbering the
  // whole box, which is also what [saveToDoList] does.

  static const _uuid = Uuid();

  /// Gives every task a unique, non-empty id and `order = position`.
  void _normalizeTasks(List<Task> rows) {
    final seen = <String>{};
    for (var i = 0; i < rows.length; i++) {
      final t = rows[i];
      if (t.id.isEmpty || !seen.add(t.id)) {
        t.id = _uuid.v4();
        seen.add(t.id);
      }
      t.order = i.toDouble();
    }
  }

  Future<void> _replaceTaskBox(Box<Task> box, List<Task> rows) async {
    dataRevision++;
    _normalizeTasks(rows);
    await box.clear();
    await box.putAll({for (final t in rows) t.id: t});
  }

  /// Early versions stored tasks under auto-increment int keys, where list
  /// position was the key. Re-keys them by id once, keeping their order.
  Future<void> _migrateTaskKeys() async {
    final box = _tasksBox;
    if (!box.keys.any((k) => k is! String)) return;
    await _replaceTaskBox(box, box.values.toList());
  }

  /// True if `toDoList[index].order` already sits strictly between its
  /// neighbours' orders.
  bool _orderFits(int index) {
    final o = toDoList[index].order;
    if (index > 0 && o <= toDoList[index - 1].order) return false;
    if (index < toDoList.length - 1 && o >= toDoList[index + 1].order) {
      return false;
    }
    return true;
  }

  /// Sets `toDoList[index].order` to fall between its neighbours. Returns
  /// false when there is no room (the caller then renumbers everything).
  bool _assignOrderAt(int index) {
    final prev = index > 0 ? toDoList[index - 1].order : null;
    final next = index < toDoList.length - 1 ? toDoList[index + 1].order : null;
    final double o;
    if (prev == null && next == null) {
      o = 0;
    } else if (prev == null) {
      o = next! - 1;
    } else if (next == null) {
      o = prev + 1;
    } else {
      if (prev >= next) return false;
      o = (prev + next) / 2;
      if (!(o > prev && o < next)) return false;
    }
    toDoList[index].order = o;
    return true;
  }

  /// Writes `toDoList[index]` alone, first giving it an order that fits (or
  /// renumbering the box if none does).
  Future<void> _putTaskAt(int index) async {
    dataRevision++;
    final task = toDoList[index];
    if (task.id.isEmpty) task.id = _uuid.v4();
    task.updatedAt = DateTime.now().toUtc().toIso8601String();
    // No box: widget tests that render screens over an in-memory list.
    if (!Hive.isBoxOpen(_boxTasks)) return;
    if (!_orderFits(index) && !_assignOrderAt(index)) return saveToDoList();
    await _tasksBox.put(task.id, task);
  }

  /// Replaces the whole task box with [toDoList], in list order. Use for bulk
  /// changes; single edits have the cheaper helpers below.
  Future<void> saveToDoList() => _replaceTaskBox(_tasksBox, toDoList);

  /// Persists just `toDoList[index]` — use for edits that don't change the
  /// list's length or order (completion toggle, field edit, id backfill).
  Future<void> saveTaskAt(int index) async {
    if (index < 0 || index >= toDoList.length) return;
    await _putTaskAt(index);
  }

  /// Appends [task] to both the in-memory list and the box.
  Future<void> appendTask(Task task) async {
    toDoList.add(task);
    await _putTaskAt(toDoList.length - 1);
  }

  /// Writes the tasks at [indexes] in one batch — for code that edited
  /// several existing tasks in place (calendar imports).
  Future<void> saveTasksAt(Iterable<int> indexes) async {
    final rows = <String, Task>{};
    for (final i in indexes) {
      if (i < 0 || i >= toDoList.length) continue;
      final t = toDoList[i];
      if (t.id.isEmpty) t.id = _uuid.v4();
      t.updatedAt = DateTime.now().toUtc().toIso8601String();
      if (!_orderFits(i) && !_assignOrderAt(i)) return saveToDoList();
      rows[t.id] = t;
    }
    if (rows.isEmpty) return;
    dataRevision++;
    await _tasksBox.putAll(rows);
  }

  /// Writes the tasks from index [start] to the end of [toDoList] — for code
  /// that has just appended several to the list directly.
  Future<void> saveTasksFrom(int start) async {
    if (start >= toDoList.length) return;
    dataRevision++;
    final fresh = <String, Task>{};
    for (var i = start; i < toDoList.length; i++) {
      final t = toDoList[i];
      if (t.id.isEmpty) t.id = _uuid.v4();
      // The tail is the end of the list, so each task simply follows the one
      // before it.
      t.order = i > 0 ? toDoList[i - 1].order + 1 : 0;
      fresh[t.id] = t;
    }
    await _tasksBox.putAll(fresh);
  }

  /// Removes the task at [index] from both the in-memory list and the box.
  Future<void> removeTaskAt(int index) async {
    if (index < 0 || index >= toDoList.length) return;
    dataRevision++;
    final task = toDoList.removeAt(index);
    await _tasksBox.delete(task.id);
  }

  /// Removes every task in [doomed] from the list and the box in one batch.
  Future<void> removeTasks(Iterable<Task> doomed) async {
    final set = Set<Task>.identity()..addAll(doomed);
    if (set.isEmpty) return;
    dataRevision++;
    toDoList.removeWhere(set.contains);
    await _tasksBox.deleteAll(set.map((t) => t.id));
  }

  /// Puts [task] back at [index] (clamped), e.g. when a delete is undone.
  Future<void> insertTaskAt(int index, Task task) async {
    final at = index.clamp(0, toDoList.length);
    toDoList.insert(at, task);
    await _putTaskAt(at);
  }

  /// Moves the task at [from] so it ends up at index [to].
  Future<void> moveTask(int from, int to) async {
    if (from < 0 || from >= toDoList.length || from == to) return;
    final task = toDoList.removeAt(from);
    final at = to.clamp(0, toDoList.length);
    toDoList.insert(at, task);
    await _putTaskAt(at);
  }

  /// Saves the task box plus the category metadata, leaving the three
  /// calendar boxes untouched. For mutations that only concern to-dos.
  Future<void> saveTasksAndCategories() async {
    await saveToDoList();
    saveCategories();
    saveHidingCategories();
  }

  Future<void> _replaceCalBox(
    Box<CalendarEvent> box,
    List<CalendarEvent> rows,
  ) async {
    dataRevision++;
    await box.clear();
    await box.addAll(rows);
  }

  Future<void> saveLocalCalTasks() {
    return _replaceCalBox(_localCalBox, localCalTasks);
  }

  Future<void> saveGoogleCalTasks() =>
      _replaceCalBox(_googleCalBox, googleCalTasks);
  Future<void> saveOutlookCalTasks() =>
      _replaceCalBox(_outlookCalBox, outlookCalTasks);

  void saveCategories() => _metaBox.put('categories', categories);

  void saveHidingCategories() =>
      _metaBox.put('hidingCategories', hidingCategories);
  void saveSettings() {
    _metaBox.put('settings', settings.toMap());
    onChanged?.call();
  }

  void saveSyncToCalendars() =>
      _metaBox.put('syncToCalendars', syncToCalendars);

  void saveViewOnlyCalendars() {
    _metaBox.put('viewOnlyCalendars', {
      'local': viewOnlyCalendars['local']!.toList(),
      'google': viewOnlyCalendars['google']!.toList(),
      'outlook': viewOnlyCalendars['outlook']!.toList(),
    });
  }

  /// This installation's id, made once and kept in the meta box. Written
  /// into every calendar event (see [EventMarker]).
  String get installId {
    final existing = _metaBox.get('installId');
    if (existing is String && existing.isNotEmpty) return existing;
    final id = const Uuid().v4().substring(0, 8);
    _metaBox.put('installId', id);
    return id;
  }

  /// Daily automatic Google Drive backup (Settings on the sign-in page).
  bool get autoBackup => _metaBox.get('autoBackup') == true;
  set autoBackup(bool on) => _metaBox.put('autoBackup', on);

  /// When the last Drive backup finished (UTC), or null if never.
  DateTime? get lastBackupAt =>
      DateTime.tryParse((_metaBox.get('lastBackupAt') as String?) ?? '');
  set lastBackupAt(DateTime? t) =>
      _metaBox.put('lastBackupAt', t?.toUtc().toIso8601String());

  // ─── Sync status (Sync status screen) ───────────────────────────────

  /// Per calendar: last successful sync and last error.
  Map<String, SyncStatus> get syncStatuses {
    final raw = _metaBox.get('syncStatus');
    if (raw is! Map) return {};
    return {
      for (final e in raw.entries)
        e.key.toString(): SyncStatus.fromMap(e.key.toString(), e.value),
    };
  }

  /// Whether any calendar's last sync failed (the dot on the Settings row).
  /// False when the data isn't open (some widget tests).
  bool get hasSyncProblems =>
      Hive.isBoxOpen(_boxMeta) && syncStatuses.values.any((s) => s.hasError);

  void saveSyncStatuses(Map<String, SyncStatus> statuses) => _metaBox.put(
    'syncStatus',
    {for (final s in statuses.values) s.key: s.toMap()},
  );

  /// Conflicts settled by recent syncs, newest first.
  List<SyncConflict> get syncConflicts {
    final raw = _metaBox.get('syncConflicts');
    return raw is List
        ? raw.map(SyncConflict.fromMap).whereType<SyncConflict>().toList()
        : [];
  }

  static const _maxConflicts = 30;

  void addSyncConflicts(Iterable<SyncConflict> added) {
    if (added.isEmpty) return;
    final all = [...added, ...syncConflicts].take(_maxConflicts);
    _metaBox.put('syncConflicts', [for (final c in all) c.toMap()]);
  }

  void clearSyncConflicts() => _metaBox.delete('syncConflicts');

  /// Hourly calendar sync while the app is closed. On by default.
  bool get backgroundSync => _metaBox.get('backgroundSync') != false;
  set backgroundSync(bool on) => _metaBox.put('backgroundSync', on);

  /// Ask for the phone's fingerprint, face or screen lock when the app
  /// opens (Settings › Data & privacy › App lock).
  bool get appLock =>
      Hive.isBoxOpen(_boxMeta) && _metaBox.get('appLock') == true;
  set appLock(bool on) => _metaBox.put('appLock', on);

  // ─── Recently deleted ────────────────────────────────────────────────
  //
  // Deleted tasks are copied into the `deletedTasks` box (keyed by task id)
  // and kept for [binDays] days. Restoring puts the task back with the same
  // id, so the sync engine matches its calendar events by id again (or
  // writes new ones) instead of creating duplicates.

  /// The bin, newest first. Empty when the data isn't open (widget tests).
  List<DeletedTask> get deletedTasks {
    if (!Hive.isBoxOpen(_boxBin)) return [];
    final all =
        _binBox.values
            .map(DeletedTask.fromMap)
            .whereType<DeletedTask>()
            .toList()
          ..sort((a, b) => b.deletedAt.compareTo(a.deletedAt));
    return all;
  }

  /// Puts copies of [tasks] in the bin. [from] says where the delete came
  /// from ('app' or the calendar that deleted it). A task already in the
  /// bin is replaced by the newer copy.
  Future<void> addToBin(
    Iterable<Task> tasks, {
    String from = 'app',
    DateTime? nowUtc,
  }) async {
    final at = (nowUtc ?? DateTime.now()).toUtc();
    final rows = {
      for (final t in tasks)
        if (t.id.isNotEmpty)
          t.id: DeletedTask(task: t, deletedAt: at, from: from).toMap(),
    };
    if (rows.isEmpty || !Hive.isBoxOpen(_boxBin)) return;
    await _binBox.putAll(rows);
  }

  /// Deletes these bin entries for good.
  Future<void> removeFromBin(Iterable<String> taskIds) async {
    if (!Hive.isBoxOpen(_boxBin)) return;
    await _binBox.deleteAll(taskIds.toList());
  }

  Future<void> emptyBin() async {
    if (Hive.isBoxOpen(_boxBin)) await _binBox.clear();
  }

  /// Removes entries older than [binDays] days. Returns how many.
  Future<int> purgeBin({DateTime? nowUtc}) async {
    if (!Hive.isBoxOpen(_boxBin)) return 0;
    final cutoff = (nowUtc ?? DateTime.now()).toUtc().subtract(
      const Duration(days: binDays),
    );
    final doomed = <dynamic>[];
    for (final key in _binBox.keys) {
      final d = DeletedTask.fromMap(_binBox.get(key));
      if (d == null || d.deletedAt.isBefore(cutoff)) doomed.add(key);
    }
    await _binBox.deleteAll(doomed);
    return doomed.length;
  }

  /// Moves a task from the bin back to the end of the list, with its own
  /// id. Returns the restored task, or null if it isn't in the bin. If a
  /// task with that id is already in the list (a calendar brought it back),
  /// the bin entry is just dropped and that task is returned.
  ///
  /// Links left from before the delete (a sync that hasn't run since) are
  /// forgotten: the engine then matches the task's events by the id stored
  /// in them, or writes new ones, and the restored task counts as the
  /// newest change.
  Future<Task?> restoreFromBin(String taskId) async {
    final entry = DeletedTask.fromMap(_binBox.get(taskId));
    if (entry == null) return null;
    await _binBox.delete(taskId);
    final existing = toDoList.where((t) => t.id == taskId).firstOrNull;
    if (existing != null) return existing;
    final task =
        entry.task
          ..notificationIds = []
          ..remoteEventIds = ['', '', ''];
    pendingDeleteIds.remove(taskId);
    final stale = links.values.where((l) => l.taskId == taskId).toList();
    for (final l in stale) {
      await removeLink(l);
    }
    await appendTask(task); // also stamps updatedAt
    return task;
  }

  // ─── Task templates ──────────────────────────────────────────────────

  /// Saved templates, newest first. Empty when the data isn't open (some
  /// widget tests).
  List<TaskTemplate> get taskTemplates {
    if (!Hive.isBoxOpen(_boxMeta)) return [];
    final raw = _metaBox.get('taskTemplates');
    return raw is List
        ? raw.map(TaskTemplate.fromMap).whereType<TaskTemplate>().toList()
        : [];
  }

  void saveTaskTemplates(List<TaskTemplate> templates) =>
      _metaBox.put('taskTemplates', [for (final t in templates) t.toMap()]);

  void addTaskTemplate(TaskTemplate t) =>
      saveTaskTemplates([t, ...taskTemplates]);

  void removeTaskTemplate(String id) =>
      saveTaskTemplates(taskTemplates.where((t) => t.id != id).toList());

  // ─── Notification prompt ─────────────────────────────────────────────

  bool _notificationPromptDeclinedMemory = false;

  /// The user answered "Not Now" (or the system prompt with Deny) when a
  /// task's reminder asked for notification permission. Adding or editing
  /// tasks then stops asking; turning on a notification feature in Settings
  /// still asks.
  bool get notificationPromptDeclined =>
      Hive.isBoxOpen(_boxMeta)
          ? _metaBox.get('notificationPromptDeclined') == true
          : _notificationPromptDeclinedMemory;

  set notificationPromptDeclined(bool value) {
    _notificationPromptDeclinedMemory = value;
    if (Hive.isBoxOpen(_boxMeta)) {
      _metaBox.put('notificationPromptDeclined', value);
    }
  }

  /// Set once every reminder has been scheduled again after the
  /// exact-alarm fix (reminders made before it may never have been set).
  bool get remindersRebuilt =>
      Hive.isBoxOpen(_boxMeta) && _metaBox.get('remindersRebuiltV1') == true;

  set remindersRebuilt(bool value) {
    if (Hive.isBoxOpen(_boxMeta)) _metaBox.put('remindersRebuiltV1', value);
  }

  // ─── Sticky notes ────────────────────────────────────────────────────

  /// Kept in memory as well, so screens and widget tests without an open
  /// Hive box still work; written to the meta box when it is open.
  List<StickyNote>? _stickyNotes;

  /// Bumped on every change, so the pinned-notes strip on the task list and
  /// the notes page rebuild.
  final ValueNotifier<int> stickyNotesRevision = ValueNotifier(0);

  /// All notes, newest first.
  List<StickyNote> get stickyNotes {
    // Read from disk the first time the box is open. A list built before
    // that (no box: widget tests) must not stand in for what is stored, or
    // the next save would overwrite the saved notes.
    if (!_stickyNotesFromDisk && Hive.isBoxOpen(_boxMeta)) {
      final raw = _metaBox.get('stickyNotes');
      _stickyNotes =
          raw is List
              ? raw.map(StickyNote.fromMap).whereType<StickyNote>().toList()
              : [];
      _stickyNotesFromDisk = true;
    }
    return List.unmodifiable(_stickyNotes ??= []);
  }

  bool _stickyNotesFromDisk = false;

  List<StickyNote> get pinnedStickyNotes =>
      stickyNotes.where((n) => n.pinned && !n.isEmpty).toList();

  void _saveStickyNotes(List<StickyNote> notes) {
    _stickyNotes = notes;
    if (Hive.isBoxOpen(_boxMeta)) {
      _metaBox.put('stickyNotes', [for (final n in notes) n.toMap()]);
    }
    stickyNotesRevision.value++;
  }

  /// Adds [note] first, or replaces the note with the same id in place.
  void putStickyNote(StickyNote note) {
    final notes = [...stickyNotes];
    final i = notes.indexWhere((n) => n.id == note.id);
    if (i < 0) {
      notes.insert(0, note);
    } else {
      notes[i] = note;
    }
    _saveStickyNotes(notes);
  }

  /// Removes the note; returns its position so an Undo can put it back.
  int removeStickyNote(String id) {
    final notes = [...stickyNotes];
    final i = notes.indexWhere((n) => n.id == id);
    if (i >= 0) {
      notes.removeAt(i);
      _saveStickyNotes(notes);
    }
    return i;
  }

  /// Puts a removed note back at [index] (Undo).
  void restoreStickyNote(StickyNote note, int index) {
    final notes = [...stickyNotes]..removeWhere((n) => n.id == note.id);
    notes.insert(index.clamp(0, notes.length), note);
    _saveStickyNotes(notes);
  }

  // ─── Imported calendar events ────────────────────────────────────────

  /// Events copied into the task list by "Import events" or an .ics file:
  /// `source|calendarId|eventId` → the task made from it. Importing
  /// again skips an event whose task still exists.
  Map<String, String> get importedEvents {
    final raw = _metaBox.get('importedEvents');
    if (raw is! Map) return {};
    return {
      for (final e in raw.entries)
        if (e.key is String && e.value is String)
          e.key as String: e.value as String,
    };
  }

  Future<void> saveImportedEvents(Map<String, String> events) =>
      _metaBox.put('importedEvents', events);

  // ─── Reminders a sync moved ──────────────────────────────────────────

  /// Ids of tasks whose reminders a sync cancelled because a calendar moved
  /// the task. Their reminders are scheduled again for the new time as soon
  /// as the app can (after the sync, or on the next resume).
  Set<String> get remindersToReschedule {
    final raw = _metaBox.get('remindersToReschedule');
    return raw is List ? raw.whereType<String>().toSet() : {};
  }

  void addReminderToReschedule(String taskId) {
    final ids = remindersToReschedule;
    if (ids.add(taskId)) _metaBox.put('remindersToReschedule', ids.toList());
  }

  void removeRemindersToReschedule(Iterable<String> taskIds) {
    final ids = remindersToReschedule..removeAll(taskIds);
    if (ids.isEmpty) {
      _metaBox.delete('remindersToReschedule');
    } else {
      _metaBox.put('remindersToReschedule', ids.toList());
    }
  }

  void saveOneWayCalendars() => _metaBox.put('oneWayCalendars', [
    for (final c in oneWayCalendars) c.toMap(),
  ]);

  void loadOneWayCalendars() {
    final data = _metaBox.get('oneWayCalendars');
    oneWayCalendars =
        data is List
            ? data
                .map(OneWayCalendar.fromMap)
                .whereType<OneWayCalendar>()
                .toList()
            : [];
  }

  /// Adds or replaces (same provider and calendar) a one-way calendar.
  Future<void> setOneWayCalendar(OneWayCalendar c) async {
    final old = oneWayCalendars.where(
      (o) => o.remote == c.remote && o.calendarId == c.calendarId,
    );
    for (final o in old.toList()) {
      await removeOneWayCalendar(o);
    }
    oneWayCalendars.add(c);
    saveOneWayCalendars();
  }

  /// Stops copying to/from [c]. Events and tasks already copied are kept.
  Future<void> removeOneWayCalendar(OneWayCalendar c) async {
    oneWayCalendars.removeWhere((o) => o.linkKey == c.linkKey);
    saveOneWayCalendars();
    await removeLinksFor(c.linkKey);
  }

  // ─── Sync links ─────────────────────────────────────────────────────────

  Iterable<SyncLink> linksFor(String remote) =>
      links.values.where((l) => l.remote == remote);

  SyncLink? linkOf(String remote, String taskId) =>
      links[SyncLink.keyOf(remote, taskId)];

  Future<void> saveLink(SyncLink link) async {
    links[link.key] = link;
    await _linksBox.put(link.key, link.toMap());
  }

  Future<void> removeLink(SyncLink link) async {
    links.remove(link.key);
    await _linksBox.delete(link.key);
  }

  /// Forgets every link to [remote] (sync switched off). The events stay in
  /// the calendar and are matched again by their stored task id if sync is
  /// switched back on, so nothing is duplicated.
  Future<void> removeLinksFor(String remote) async {
    final doomed = linksFor(remote).toList();
    for (final l in doomed) {
      links.remove(l.key);
    }
    await _linksBox.deleteAll(doomed.map((l) => l.key));
  }

  void loadLinks() {
    links = {};
    for (final raw in _linksBox.values) {
      final l = SyncLink.fromMap(raw);
      if (l != null) links[l.key] = l;
    }
  }

  /// Ids of calendar events that ARE tasks (linked), so screens never show a
  /// task a second time as a "calendar event".
  Set<String> get linkedEventIds => {for (final l in links.values) l.eventId};

  /// Whether a cached calendar event is someone else's event, not the
  /// calendar copy of one of the app's own tasks.
  bool isForeignEvent(CalendarEvent e) {
    final syncCal = syncToCalendars[_remoteOfSource(e.source)];
    if (syncCal != null && syncCal != 'none' && e.calendarId == syncCal) {
      return false;
    }
    final ids = _linkedIdsCache ??= linkedEventIds;
    return !ids.contains(e.remoteEventId) && !ids.contains(e.eventId);
  }

  Set<String>? _linkedIdsCache;
  int _linkedIdsRevision = -1;

  /// Call before a batch of [isForeignEvent] checks.
  void refreshLinkedIds() {
    if (_linkedIdsRevision == links.length + dataRevision) return;
    _linkedIdsRevision = links.length + dataRevision;
    _linkedIdsCache = linkedEventIds;
  }

  static String _remoteOfSource(String source) => switch (source) {
    'google' => 'google',
    'outlook' => 'outlook',
    _ => 'local',
  };

  // ─── Clear ──────────────────────────────────────────────────────────────

  Future<void> clearToDoList() async {
    dataRevision++;
    toDoList = [];
    await _tasksBox.clear();
  }

  Future<void> clearLocalCalTasks() async {
    dataRevision++;
    localCalTasks = [];
    await _localCalBox.clear();
  }

  Future<void> clearGoogleCalTasks() async {
    dataRevision++;
    googleCalTasks = [];
    await _googleCalBox.clear();
  }

  Future<void> clearOutlookCalTasks() async {
    dataRevision++;
    outlookCalTasks = [];
    await _outlookCalBox.clear();
  }

  Future<void> clearAllCalTasks() async {
    await clearLocalCalTasks();
    await clearGoogleCalTasks();
    await clearOutlookCalTasks();
  }

  // ─── Load ───────────────────────────────────────────────────────────────

  /// The box contents in the user's order (stable for equal `order`s).
  List<Task> _readTaskBox(Box<Task> box) {
    final keyed = [for (final t in box.values.indexed) (task: t.$2, pos: t.$1)];
    keyed.sort((a, b) {
      final c = a.task.order.compareTo(b.task.order);
      return c != 0 ? c : a.pos.compareTo(b.pos);
    });
    return [for (final e in keyed) e.task];
  }

  List<CalendarEvent> _readCalBox(Box<CalendarEvent> box) =>
      box.values.toList();

  void loadToDoList() => toDoList = _readTaskBox(_tasksBox);
  void loadLocalCalTasks() {
    localCalTasks = _readCalBox(_localCalBox);
  }

  void loadGoogleCalTasks() => googleCalTasks = _readCalBox(_googleCalBox);
  void loadOutlookCalTasks() => outlookCalTasks = _readCalBox(_outlookCalBox);

  void loadCategories() {
    final data = _metaBox.get('categories');
    if (data is List) categories = data.cast<String>();
  }

  void loadHidingCategories() {
    final data = _metaBox.get('hidingCategories');
    if (data is List) hidingCategories = data.cast<String>();
  }

  void loadSettings() {
    final data = _metaBox.get('settings');
    if (data is Map) {
      settings = AppSettings.fromMap(data);
    }
  }

  void loadSyncToCalendars() {
    final data = _metaBox.get('syncToCalendars');
    if (data is Map) {
      syncToCalendars = Map<String, dynamic>.from(data.cast<String, dynamic>());
    }
  }

  void loadViewOnlyCalendars() {
    final data = _metaBox.get('viewOnlyCalendars');
    if (data is Map) {
      viewOnlyCalendars = {
        'local': ((data['local'] as List?) ?? const []).cast<String>().toSet(),
        'google':
            ((data['google'] as List?) ?? const []).cast<String>().toSet(),
        'outlook':
            ((data['outlook'] as List?) ?? const []).cast<String>().toSet(),
      };
    }
  }

  void loadData() {
    dataRevision++;
    loadToDoList();
    loadLocalCalTasks();
    loadGoogleCalTasks();
    loadOutlookCalTasks();
    loadCategories();
    loadHidingCategories();
    loadSettings();
    loadSyncToCalendars();
    loadViewOnlyCalendars();
    loadOneWayCalendars();
    loadLinks();
    final pending = _metaBox.get('notificationsToCancel');
    if (pending is List)
      notificationsToCancel = pending.whereType<int>().toList();
  }

  void clearNotificationsToCancel() {
    notificationsToCancel = [];
    _metaBox.delete('notificationsToCancel');
  }

  Future<void> updateDataBase() async {
    await saveToDoList();
    await saveLocalCalTasks();
    await saveGoogleCalTasks();
    await saveOutlookCalTasks();
    saveCategories();
    saveHidingCategories();
    saveSettings();
    saveSyncToCalendars();
    saveViewOnlyCalendars();
  }

  // ─── Migration ──────────────────────────────────────────────────────────

  /// Whether the data on disk exists and needs no migration. Background
  /// work checks this first and leaves migrations to the app itself.
  static Future<bool> diskSchemaIsCurrent() async {
    final meta = await Hive.openBox(_boxMeta);
    return meta.get('schemaVersion') == kCurrentSchemaVersion;
  }

  /// Brings stored data up to [kCurrentSchemaVersion]. Await it before the
  /// first screen so the v4 rewrite is on disk.
  Future<void> runMigrations() async {
    final stored = (_metaBox.get('schemaVersion') as int?) ?? 1;
    if (stored < kCurrentSchemaVersion) {
      if (stored < 2) _migrateLegacyMyBox();
      // v2 → v3 work was done in openBoxes() (cal boxes were deleted there).
      // Its in-memory changes happen at once; the box writes are awaited
      // below, after the version is stamped (callers that don't await still
      // see a migrated, current database).
      final v4 = stored < 4 ? migrateToSeriesAndLinks() : null;
      _metaBox.put('schemaVersion', kCurrentSchemaVersion);
      await v4;
    }
  }

  /// v3 → v4.
  ///
  /// 1. Repeating tasks become ONE series each. Older versions appended a
  ///    copy per occurrence (source "repeat"); copies are folded back into
  ///    their series: a completed copy becomes a done date, then it is
  ///    removed. The series' due date is the earliest copy still open, or
  ///    the next occurrence after the last one.
  /// 2. The positional remoteEventIds [local, google, outlook] become sync
  ///    links with no merge base yet, so the first sync treats the app as
  ///    right and matches every event by id instead of re-inserting it.
  ///
  /// Works on the in-memory lists (already loaded, or just filled by the
  /// legacy migration) and writes only the records it changes.
  Future<void> migrateToSeriesAndLinks({DateTime? nowUtc}) async {
    if (links.isEmpty) loadLinks();

    final repeating = toDoList.where(
      (t) =>
          RRule.fromRepeatType(t.repeatType) != null ||
          RRule.tryParse(t.rrule) != null,
    );
    final groups = <String, List<Task>>{};
    for (final t in repeating) {
      final rule = RepeatSeries.ruleOf(t)!;
      groups
          .putIfAbsent('${t.name.trim()}|$rule|${t.dueTime}', () => [])
          .add(t);
    }

    final doomed = <Task>{};
    final changed = <Task>{};
    final cancel = <int>[];
    for (final members in groups.values) {
      members.sort((a, b) {
        final da = RepeatSeries.dueUtc(a), dbb = RepeatSeries.dueUtc(b);
        if (da == null || dbb == null) return 0;
        return da.compareTo(dbb);
      });
      // The parent is the original (non-copy) task, else the earliest copy.
      final parent = members.firstWhere(
        (t) => t.source != 'repeat',
        orElse: () => members.first,
      );
      final parentDue = RepeatSeries.dueUtc(parent);
      if (parentDue == null) continue;
      final earliest = RepeatSeries.dueUtc(members.first) ?? parentDue;
      parent.rrule = RepeatSeries.ruleOf(parent)!.toString();
      parent.seriesStart ??= RepeatSeries.isoMinute(
        earliest.isBefore(parentDue) ? earliest : parentDue,
      );

      Task? firstOpen;
      DateTime? lastDue;
      for (final m in members) {
        final due = RepeatSeries.dueUtc(m);
        if (due == null) continue;
        final key = dateKey(RepeatSeries.toWall(due));
        if (m.completed) {
          if (!parent.doneDates.contains(key)) parent.doneDates.add(key);
        } else {
          firstOpen ??= m;
        }
        if (lastDue == null || due.isAfter(lastDue)) lastDue = due;
        if (!identical(m, parent)) doomed.add(m);
      }

      if (firstOpen != null) {
        parent.dueDate = firstOpen.dueDate;
        parent.dueTime = firstOpen.dueTime;
        if (!identical(firstOpen, parent)) {
          // Its reminder is for exactly this occurrence: keep it.
          cancel.addAll(parent.notificationIds);
          parent.notificationIds = List.of(firstOpen.notificationIds);
          firstOpen.notificationIds = [];
        }
      } else if (lastDue != null) {
        final next = RepeatSeries.nextPendingAfter(
          parent,
          RepeatSeries.toWall(lastDue),
        );
        if (next != null) {
          final u = RepeatSeries.fromWall(next);
          String two(int v) => v.toString().padLeft(2, '0');
          parent.dueDate = '${u.year}-${two(u.month)}-${two(u.day)}';
          parent.dueTime = '${two(u.hour)}:${two(u.minute)}';
        }
      }
      parent.completed = false;
      parent.completedAt = 'none';
      if (parent.source == 'repeat') parent.source = 'manual';
      changed.add(parent);
      for (final m in members) {
        if (!identical(m, parent)) cancel.addAll(m.notificationIds);
      }
    }
    toDoList.removeWhere(doomed.contains);
    if (cancel.isNotEmpty) {
      notificationsToCancel = [...notificationsToCancel, ...cancel];
      _metaBox.put('notificationsToCancel', notificationsToCancel);
    }

    const slots = ['local', 'google', 'outlook'];
    final newLinks = <SyncLink>[];
    for (final t in toDoList) {
      for (var i = 0; i < slots.length; i++) {
        final cal = syncToCalendars[slots[i]];
        if (cal == null || cal == 'none') continue;
        final id = t.remoteEventIds.length > i ? t.remoteEventIds[i] : null;
        if (id is! String || id.isEmpty) continue;
        if (linkOf(slots[i], t.id) != null) continue;
        final link = SyncLink(
          remote: slots[i],
          taskId: t.id,
          calendarId: cal.toString(),
          eventId: id,
        );
        newLinks.add(link);
      }
    }
    for (final l in newLinks) {
      links[l.key] = l;
    }
    if (doomed.isNotEmpty || changed.isNotEmpty) {
      dataRevision++;
      await _tasksBox.deleteAll(doomed.map((t) => t.id));
      await _tasksBox.putAll({for (final t in changed) t.id: t});
    }
    await _linksBox.putAll({for (final l in newLinks) l.key: l.toMap()});
  }

  void _migrateLegacyMyBox() {
    if (!Hive.isBoxOpen('mybox')) return;
    final legacy = Hive.box('mybox');
    if (legacy.isEmpty) return;

    List<List<dynamic>> readRows(String key) {
      final raw = legacy.get(key);
      if (raw is! List) return [];
      return raw.whereType<List>().map((e) => List<dynamic>.from(e)).toList();
    }

    final legacyToDo = readRows('TODOLIST');
    final legacyLocal = readRows('LOCAL_CAL_TASKS');
    final legacyGoogle = readRows('GOOGLE_CAL_TASKS');
    final legacyOutlook = readRows('OUTLOOK_CAL_TASKS');

    if (legacyToDo.isNotEmpty) {
      toDoList = legacyToDo.map(Task.fromList).toList();
      saveToDoList();
    }
    if (legacyLocal.isNotEmpty) {
      localCalTasks = legacyLocal.map(CalendarEvent.fromList).toList();
      saveLocalCalTasks();
    }
    if (legacyGoogle.isNotEmpty) {
      googleCalTasks = legacyGoogle.map(CalendarEvent.fromList).toList();
      saveGoogleCalTasks();
    }
    if (legacyOutlook.isNotEmpty) {
      outlookCalTasks = legacyOutlook.map(CalendarEvent.fromList).toList();
      saveOutlookCalTasks();
    }

    final cats = legacy.get('CATEGORIES');
    if (cats is List) {
      categories = cats.cast<String>();
      saveCategories();
    }

    final s = legacy.get('SETTINGS');
    if (s is Map) {
      settings = AppSettings.fromMap(s);
      saveSettings();
    }

    final sync = legacy.get('SYNC_TO_CALENDARS');
    if (sync is Map) {
      syncToCalendars = Map<String, dynamic>.from(sync.cast<String, dynamic>());
      saveSyncToCalendars();
    }

    final view = legacy.get('VIEW_ONLY_CALENDARS');
    if (view is Map) {
      viewOnlyCalendars = {
        'local': ((view['local'] as List?) ?? const []).cast<String>().toSet(),
        'google':
            ((view['google'] as List?) ?? const []).cast<String>().toSet(),
        'outlook':
            ((view['outlook'] as List?) ?? const []).cast<String>().toSet(),
      };
      saveViewOnlyCalendars();
    }

    legacy.clear();
  }
}
