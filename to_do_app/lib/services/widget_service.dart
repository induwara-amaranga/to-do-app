import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:home_widget/home_widget.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/app_localizations.dart';
import 'package:to_do_app/l10n/app_language.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/background_sync.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'package:to_do_app/utils/task_days.dart';

/// Where the app is asked to go by a home-screen widget, an app shortcut or
/// the Quick Settings tile. All of them open the app with a `todoapp://` link.
sealed class AppLink {
  const AppLink();

  /// Reads a `todoapp://` link; null for anything else.
  static AppLink? parse(Uri uri) {
    if (uri.scheme != 'todoapp') return null;
    return switch (uri.host) {
      'new' => const NewTaskLink(),
      'today' => const TodayLink(),
      'note' => const NewNoteLink(),
      'aiadd' => const AiAddLink(),
      'open' when (uri.queryParameters['id'] ?? '').isNotEmpty => OpenTaskLink(
        uri.queryParameters['id']!,
      ),
      _ => null,
    };
  }
}

/// Open the new-task sheet (Quick add widget, "+" button, shortcut, tile).
class NewTaskLink extends AppLink {
  const NewTaskLink();
}

/// Open today's plan (app shortcut).
class TodayLink extends AppLink {
  const TodayLink();
}

/// Start a new sticky note (app shortcut).
class NewNoteLink extends AppLink {
  const NewNoteLink();
}

/// Make a task from the copied text with AI (the AI add widget).
class AiAddLink extends AppLink {
  const AiAddLink();
}

/// Open one task (a task name tapped in the Today widget).
class OpenTaskLink extends AppLink {
  final String taskId;
  const OpenTaskLink(this.taskId);
}

/// A tick or untick made in the widget, waiting for the app to apply it.
class WidgetAction {
  final String taskId;

  /// The occurrence's local day, "yyyy-MM-dd".
  final String day;

  /// The state the user asked for.
  final bool done;

  const WidgetAction({
    required this.taskId,
    required this.day,
    required this.done,
  });

  Map<String, dynamic> toJson() => {'id': taskId, 'day': day, 'done': done};

  static WidgetAction? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final id = raw['id'], day = raw['day'];
    if (id is! String ||
        id.isEmpty ||
        day is! String ||
        DateTime.tryParse(day) == null) {
      return null;
    }
    return WidgetAction(taskId: id, day: day, done: raw['done'] != false);
  }
}

/// Key-value storage shared with the widget (SharedPreferences on Android).
/// An interface so tests can use a map.
abstract class WidgetStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> redraw();
}

class HomeWidgetStore implements WidgetStore {
  const HomeWidgetStore();

  @override
  Future<String?> read(String key) => HomeWidget.getWidgetData<String>(key);

  @override
  Future<void> write(String key, String value) =>
      HomeWidget.saveWidgetData<String>(key, value);

  @override
  Future<void> redraw() async {
    for (final provider in WidgetService.androidProviders) {
      await HomeWidget.updateWidget(qualifiedAndroidName: provider);
    }
  }
}

/// Home-screen widgets (Android).
///
/// - The app writes a snapshot of today's and tomorrow's tasks
///   ([snapshotKey]) after every change; the Kotlin providers draw it.
/// - A tick in the widget runs [widgetTapped] in a background isolate. That
///   isolate never opens Hive (the app may have it open): it queues the tick
///   in [queueKey], shows it in the snapshot at once and pokes the app, which
///   applies the queue ([applyPendingActions]) now if it is running, or on its
///   next start. A background calendar sync applies it too.
class WidgetService {
  static const snapshotKey = 'today_snapshot';
  static const queueKey = 'pending_actions';

  /// Done tapped on a reminder: [{"id": taskId, "due": reminder's due}].
  /// The background isolate cannot know the user's zone, so the day of a
  /// repeating task's occurrence is worked out when it is applied.
  static const doneQueueKey = 'pending_done';
  static const _pkg = 'com.southsft.todapp';
  static const todayProvider = '$_pkg.TodayWidgetProvider';
  static const quickAddProvider = '$_pkg.QuickAddWidgetProvider';
  static const androidProviders = [todayProvider, quickAddProvider];

  /// The Kotlin side has 8 rows.
  static const maxRows = 8;

  static WidgetStore store = const HomeWidgetStore();

  static bool get _supported => !kIsWeb && Platform.isAndroid;

  // ─── Snapshot ─────────────────────────────────────────────────────────

  /// Pure: tasks + settings → what the widget shows. [nowUtc] for tests.
  ///
  /// Holds today's and tomorrow's rows, each with its day's start and end
  /// instant, so after midnight the widget switches to tomorrow's rows even
  /// if the app has not run. Times are formatted here, in the app's time
  /// zone and time format: the Kotlin side does no time-zone work.
  static Map<String, dynamic> buildSnapshot(
    ToDoDataBase db, {
    DateTime? nowUtc,
  }) {
    final now = nowUtc ?? DateTime.now().toUtc();
    final s = db.settings;
    final today = TaskDays.today(nowUtc: now);
    final days = [today, DateTime(today.year, today.month, today.day + 1)];
    final strings = lookupAppLocalizations(AppLanguage.localeOf(s.language));
    final localeTag = AppLanguage.localeOf(s.language).toLanguageTag();
    // Month and day names in the app's language (English if its date data
    // isn't loaded).
    String fmt(String pattern, DateTime d) {
      try {
        return DateFormat(pattern, localeTag).format(d);
      } catch (_) {
        return DateFormat(pattern).format(d);
      }
    }

    String title(DateTime d) => fmt('EEE, d MMM', d);

    final rows = <Map<String, dynamic>>[];
    // Open tasks per day that "Show Priority Tasks Only" keeps off the
    // widget, so it never says "All done!" while some are still open.
    final hiddenOpen = <String, int>{};
    for (final day in days) {
      final dayRows =
          <({Map<String, dynamic> row, DateTime? sortAt, bool overdue})>[];
      for (final t in db.toDoList) {
        final r = _rowFor(t, day, s, strings, (d) => fmt('d MMM', d));
        if (r == null) continue;
        if (s.widgetPriorityOnly && t.priority == 'Low') {
          if (r.row['done'] != true) {
            hiddenOpen.update(_dayKey(day), (n) => n + 1, ifAbsent: () => 1);
          }
          continue;
        }
        dayRows.add(r);
      }
      dayRows.sort((a, b) {
        // Open before done; overdue first; then by time; untimed last.
        final da = a.row['done'] == true, db_ = b.row['done'] == true;
        if (da != db_) return da ? 1 : -1;
        if (a.overdue != b.overdue) return a.overdue ? -1 : 1;
        final ta = a.sortAt, tb = b.sortAt;
        if (ta == null || tb == null)
          return ta == null ? (tb == null ? 0 : 1) : -1;
        return ta.compareTo(tb);
      });
      rows.addAll(dayRows.map((r) => r.row));
    }

    return {
      'v': 1,
      'generatedAt': now.toIso8601String(),
      'style': s.widgetStyle,
      'maxRows': s.widgetTaskCount.clamp(1, maxRows),
      'showCompleted': s.widgetShowCompleted,
      'dark': s.darkMode,
      'accent':
          '#${(s.accentColor & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}',
      'labels': {
        'left': strings.widgetLeft('%d'),
        'empty': strings.widgetNothingDue,
        'allDone': strings.widgetAllDone,
        'hiddenLow': strings.widgetHiddenLow('%d'),
        'addTask': strings.addTask,
        'aiAdd': strings.aiAddLabel,
        // Toasts of the invisible AI add screen (ClipboardAddActivity).
        'aiAddInBackground': strings.aiAddInBackground,
        'aiAddNothingCopied': strings.aiAddNothingCopied,
        'tick': strings.a11yMarkDone,
        'untick': strings.a11yMarkNotDone,
      },
      'days': [
        for (final d in days)
          {
            'key': _dayKey(d),
            'title': title(d),
            'hiddenOpen': hiddenOpen[_dayKey(d)] ?? 0,
            'start': RepeatSeries.fromWall(d).millisecondsSinceEpoch,
            'end':
                RepeatSeries.fromWall(
                  DateTime(d.year, d.month, d.day + 1),
                ).millisecondsSinceEpoch,
          },
      ],
      'tasks': rows,
    };
  }

  static ({Map<String, dynamic> row, DateTime? sortAt, bool overdue})? _rowFor(
    Task t,
    DateTime day,
    AppSettings settings,
    AppLocalizations strings,
    String Function(DateTime day) shortDate,
  ) {
    final hasTime = t.dueTime != null && t.dueTime!.isNotEmpty;
    String fmtTime(DateTime wall) =>
        hasTime ? DateTimeUtilsHelper.displayTime(wall, settings) : '';

    if (RepeatSeries.ruleOf(t) != null && RepeatSeries.dueUtc(t) != null) {
      // A series ended (completed) shows only occurrences already ticked.
      final at = _occurrenceOn(t, day);
      if (at == null) return null;
      final done = RepeatSeries.isDoneOn(t, day);
      if (t.completed && !done) return null;
      return (
        row: _row(
          t,
          day,
          fmtTime(at),
          done: done,
          repeat: true,
          overdue: false,
        ),
        sortAt: hasTime ? at : null,
        overdue: false,
      );
    }

    final due = TaskDays.dueDay(t);
    if (due == null) return null;
    if (due == day) {
      final wall =
          hasTime ? RepeatSeries.toWall(RepeatSeries.dueUtc(t)!) : null;
      return (
        row: _row(
          t,
          day,
          wall == null ? '' : fmtTime(wall),
          done: t.completed,
          repeat: false,
          overdue: false,
        ),
        sortAt: wall,
        overdue: false,
      );
    }
    // Still open from an earlier day: shown first, with its date.
    if (!t.completed && due.isBefore(day)) {
      final label = '${strings.widgetOverdue} · ${shortDate(due)}';
      return (
        row: _row(t, day, label, done: false, repeat: false, overdue: true),
        sortAt: hasTime ? RepeatSeries.toWall(RepeatSeries.dueUtc(t)!) : due,
        overdue: true,
      );
    }
    return null;
  }

  static Map<String, dynamic> _row(
    Task t,
    DateTime day,
    String time, {
    required bool done,
    required bool repeat,
    required bool overdue,
  }) => {
    'id': t.id,
    'day': _dayKey(day),
    'name': t.name,
    'time': time,
    'priority': t.priority,
    'done': done,
    'repeat': repeat,
    'overdue': overdue,
  };

  /// The series' occurrence on local [day] (wall clock), or null.
  static DateTime? _occurrenceOn(Task t, DateTime day) {
    final end = DateTime(day.year, day.month, day.day, 23, 59);
    DateTime? hit;
    for (final o in RepeatSeries.wallOccurrences(t, to: end)) {
      if (o.year == day.year && o.month == day.month && o.day == day.day)
        hit = o;
    }
    return hit;
  }

  static String _dayKey(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Shows queued ticks in [snapshot] (the app may redraw before it has
  /// applied them). A one-off task's tick shows on all its rows; a repeating
  /// task's only on that day's.
  static void overlay(
    Map<String, dynamic> snapshot,
    List<WidgetAction> pending,
  ) {
    final tasks = snapshot['tasks'];
    if (tasks is! List || pending.isEmpty) return;
    for (final a in pending) {
      for (final row in tasks.whereType<Map>()) {
        if (row['id'] != a.taskId) continue;
        if (row['repeat'] == true && row['day'] != a.day) continue;
        row['done'] = a.done;
      }
    }
  }

  // ─── Refreshing ───────────────────────────────────────────────────────

  static Timer? _debounce;

  /// Call after any change: many quick changes become one redraw.
  static void refreshSoon(ToDoDataBase db) {
    if (!_supported) return;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () => refreshNow(db));
  }

  /// Writes the snapshot and redraws every widget now.
  static Future<void> refreshNow(ToDoDataBase db) async {
    if (!_supported) return;
    _debounce?.cancel();
    try {
      final lang = AppLanguage.localeOf(db.settings.language).toLanguageTag();
      await initializeDateFormatting(lang);
      final snap = buildSnapshot(db);
      overlay(snap, await readQueue());
      await store.write(snapshotKey, jsonEncode(snap));
      await store.redraw();
    } catch (e) {
      debugPrint('Widget refresh failed: $e');
    }
  }

  // ─── The tick queue ───────────────────────────────────────────────────

  static Future<List<WidgetAction>> readQueue() async {
    try {
      final raw = jsonDecode(await store.read(queueKey) ?? '[]');
      if (raw is! List) return [];
      return raw.map(WidgetAction.fromJson).whereType<WidgetAction>().toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _writeQueue(List<WidgetAction> q) =>
      store.write(queueKey, jsonEncode([for (final a in q) a.toJson()]));

  /// Adds [action] (replacing an earlier one for the same occurrence).
  /// Queues "mark done" from a reminder's Done button ([due] is the
  /// reminder payload's due date-time, UTC values).
  static Future<void> enqueueDone(String taskId, String due) async {
    final list = await _readDoneQueue();
    if (!list.any((e) => e['id'] == taskId && e['due'] == due)) {
      list.add({'id': taskId, 'due': due});
    }
    await store.write(doneQueueKey, jsonEncode(list));
  }

  static Future<List<Map<String, String>>> _readDoneQueue() async {
    try {
      final raw = jsonDecode(await store.read(doneQueueKey) ?? '[]');
      if (raw is! List) return [];
      return [
        for (final e in raw.whereType<Map>())
          if (e['id'] is String)
            {'id': e['id'] as String, 'due': '${e['due'] ?? ''}'},
      ];
    } catch (_) {
      return [];
    }
  }

  /// The Done queue as widget ticks: the occurrence's day is the reminder's
  /// due day in the user's zone (the task's current due day if unknown).
  static List<WidgetAction> _doneAsActions(
    List<Map<String, String>> done,
    ToDoDataBase db,
  ) {
    final out = <WidgetAction>[];
    for (final e in done) {
      final t = db.toDoList.where((x) => x.id == e['id']).firstOrNull;
      if (t == null) continue;
      DateTime? utc;
      final d = DateTime.tryParse(e['due'] ?? '');
      if (d != null) {
        utc = DateTime.utc(d.year, d.month, d.day, d.hour, d.minute);
      }
      utc ??= RepeatSeries.dueUtc(t);
      final wall =
          utc == null ? DateTime.now() : RepeatSeries.toWall(utc);
      out.add(
        WidgetAction(
          taskId: t.id,
          day:
              '${wall.year.toString().padLeft(4, '0')}-'
              '${wall.month.toString().padLeft(2, '0')}-'
              '${wall.day.toString().padLeft(2, '0')}',
          done: true,
        ),
      );
    }
    return out;
  }

  static Future<void> enqueue(WidgetAction action) async {
    final q = await readQueue();
    q.removeWhere((a) => a.taskId == action.taskId && a.day == action.day);
    q.add(action);
    await _writeQueue(q);
  }

  static Future<void>? _applying;

  /// Applies queued widget ticks to the tasks and saves them. Returns the
  /// tasks that changed. Repeating tasks complete just that day's
  /// occurrence. Reminders: a finished one-off task's are cancelled
  /// ([cancelReminders]); tasks whose due time moved are queued in
  /// [ToDoDataBase.remindersToReschedule] for [ReminderRescheduler].
  static Future<List<Task>> applyPendingActions(
    ToDoDataBase db, {
    Future<void> Function(Task task)? cancelReminders,
    DateTime? nowUtc,
  }) async {
    while (_applying != null) {
      await _applying;
    }
    final done = Completer<void>();
    _applying = done.future;
    try {
      final doneQueue = await _readDoneQueue();
      final queue = [
        ...await readQueue(),
        ..._doneAsActions(doneQueue, db),
      ];
      if (queue.isEmpty) {
        if (doneQueue.isNotEmpty) await store.write(doneQueueKey, '[]');
        return const [];
      }
      final cancel = cancelReminders ?? NotificationService.cancelTaskReminders;
      final changed = <Task>[];
      for (final a in queue) {
        final t = db.toDoList.where((x) => x.id == a.taskId).firstOrNull;
        if (t == null) continue; // deleted since
        final day = DateTime.parse(a.day);
        if (RepeatSeries.isRepeating(t)) {
          if (a.done == RepeatSeries.isDoneOn(t, day)) continue;
          if (a.done) {
            RepeatSeries.completeOccurrence(t, dayWall: day, nowUtc: nowUtc);
          } else {
            RepeatSeries.uncompleteOccurrence(t, day);
          }
          db.addReminderToReschedule(t.id);
        } else {
          if (a.done == t.completed) continue;
          t.completed = a.done;
          t.completedAt =
              a.done ? (nowUtc ?? DateTime.now().toUtc()).toString() : 'none';
          if (a.done) {
            try {
              await cancel(t);
            } catch (_) {}
          } else {
            db.addReminderToReschedule(t.id);
          }
        }
        changed.add(t);
      }
      if (changed.isNotEmpty) {
        await db.saveTasksAt(changed.map(db.toDoList.indexOf));
      }
      // Only what was applied: a tick queued meanwhile stays for next time.
      final left = await readQueue();
      left.removeWhere(
        (x) => queue.any(
          (a) => a.taskId == x.taskId && a.day == x.day && a.done == x.done,
        ),
      );
      await _writeQueue(left);
      if (doneQueue.isNotEmpty) {
        final leftDone = await _readDoneQueue()
          ..removeWhere(
            (x) => doneQueue.any((d) => d['id'] == x['id'] && d['due'] == x['due']),
          );
        await store.write(doneQueueKey, jsonEncode(leftDone));
      }
      return changed;
    } finally {
      _applying = null;
      done.complete();
    }
  }

  // ─── Pinning ──────────────────────────────────────────────────────────

  static Future<bool> canPin() async {
    if (!_supported) return false;
    try {
      return await HomeWidget.isRequestPinWidgetSupported() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Asks the launcher to add a widget to the home screen.
  static Future<void> requestPin({required bool quickAdd}) =>
      HomeWidget.requestPinWidget(
        qualifiedAndroidName: quickAdd ? quickAddProvider : todayProvider,
      );

  /// Registers [widgetTapped] for ticks made in the widget.
  static Future<void> registerCallback() async {
    if (!_supported) return;
    try {
      await HomeWidget.registerInteractivityCallback(widgetTapped);
    } catch (e) {
      debugPrint('Widget callback setup failed: $e');
    }
  }

  /// Port name the running app listens on (see BackgroundSync.registerApp).
  static const appPortName = 'todo_app_ui';

  /// Tells the running app, if any, to apply the queue now.
  static Future<void> pokeApp() async {
    final port = IsolateNameServer.lookupPortByName(appPortName);
    if (port == null) return;
    final reply = ReceivePort();
    try {
      port.send(['widget', reply.sendPort]);
      await reply.first.timeout(const Duration(seconds: 2));
    } catch (_) {
      // Not running (a stale name): the app applies the queue when it starts.
    } finally {
      reply.close();
    }
  }
}

/// A tick box tapped in the Today widget: `todoapp://toggle?id=..&day=..&done=true`.
/// Runs in a background isolate, possibly while the app is open, so it must
/// not touch Hive.
@pragma('vm:entry-point')
Future<void> widgetTapped(Uri? uri) {
  // Taps arrive one after another but their callbacks are async: run them in
  // turn so two quick ticks never overwrite each other's queue entry.
  final run = _tapChain.then((_) => _handleTap(uri));
  _tapChain = run.catchError((_) {});
  return run;
}

Future<void> _tapChain = Future.value();

Future<void> _handleTap(Uri? uri) async {
  WidgetsFlutterBinding.ensureInitialized();
  if (uri == null) return;
  if (uri.host == 'aiadd') {
    // From ClipboardAddActivity: the copied text, read while it had focus.
    final text = uri.queryParameters['text']?.trim() ?? '';
    if (text.isNotEmpty) await BackgroundSync.enqueueAiAdd(text);
    return;
  }
  if (uri.host != 'toggle') return;
  final action = WidgetAction.fromJson({
    'id': uri.queryParameters['id'],
    'day': uri.queryParameters['day'],
    'done': uri.queryParameters['done'] != 'false',
  });
  if (action == null) return;
  final store = WidgetService.store;
  await WidgetService.enqueue(action);
  // Show the tick at once.
  try {
    final snap = jsonDecode(
      await store.read(WidgetService.snapshotKey) ?? '{}',
    );
    if (snap is Map<String, dynamic>) {
      WidgetService.overlay(snap, [action]);
      await store.write(WidgetService.snapshotKey, jsonEncode(snap));
    }
  } catch (_) {}
  await store.redraw();
  // Applied now: by the app if it is running, otherwise by a short
  // background run (it used to wait for the next app start).
  await BackgroundSync.runWidgetQueue();
}
