import 'dart:async';
import 'package:to_do_app/components/sync_tile.dart';
import 'package:to_do_app/models/calendar_event.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/models/types.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';
import 'package:to_do_app/providers/data_provider.dart';
import 'package:flutter/material.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/components/drawer.dart';
import 'package:to_do_app/components/task_page_appbar.dart';
import 'package:to_do_app/components/task_page_bottom_nav_bar.dart';
import 'package:to_do_app/components/task_tile.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/providers/grouping_provider.dart';
import 'package:to_do_app/providers/sorting_provider.dart';
import 'package:to_do_app/providers/searching_provider.dart';
import 'package:to_do_app/services/cordinate_calendars.dart';
import 'package:to_do_app/services/drive_backup.dart';
import 'package:to_do_app/services/sync_problem.dart';
import 'package:to_do_app/components/sync_problem_dialog.dart';
import 'package:to_do_app/services/google_calendar_service.dart';
import 'package:to_do_app/services/google_sign.dart';
import 'package:to_do_app/services/local_calendar_service.dart';
import 'package:to_do_app/services/group_tasks_service.dart';
import 'package:to_do_app/models/grouping_mode.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/services/reminder_rescheduler.dart';
import 'package:to_do_app/services/overdue_service.dart';
import 'package:to_do_app/services/ai_breakdown.dart';
import 'package:to_do_app/components/split_steps_sheet.dart';
import 'package:to_do_app/components/template_picker.dart';
import 'package:to_do_app/models/task_template.dart';
import 'package:to_do_app/pages/daily_plan_page.dart';
import 'package:to_do_app/services/outlook_calendar_service.dart';
import 'package:to_do_app/services/outlook_sign.dart';
import 'package:to_do_app/services/app_startup.dart';
import 'package:to_do_app/services/past_task_cleanup.dart';
import 'package:to_do_app/components/repeat_scope_dialog.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:to_do_app/services/search_tasks.dart';
import 'package:to_do_app/services/sort_tasks_service.dart';
import 'package:to_do_app/models/sorting_mode.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'package:uuid/uuid.dart';

import 'package:to_do_app/themes/app_colors.dart';

import 'package:to_do_app/components/calendar_events_header.dart';

class TaskPage extends StatefulWidget {
  final ToDoDataBase db;
  final bool updateMissedTasks;
  final String? filePath;
  const TaskPage({
    super.key,
    required this.filePath,
    required this.updateMissedTasks,
    required this.db,
  });

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  List<Task> toDoList = [];
  late Map<String, List<Task>> hotTasks;

  // null = no warning; non-null = warning color to display
  Color? warningColor;

  final uuid = Uuid();
  late TabController _tabController;
  // Hides the completed-tasks FAB while a completion animation plays. A
  // notifier so only the FAB rebuilds, not the whole page.
  final ValueNotifier<bool> _isDuringAnimation = ValueNotifier(false);

  final bool _isStarred = false;
  String _selectedCategory = "None";
  List<String> _hidingCategories = []; // kept in sync with db.hidingCategories

  final _taskNameController = TextEditingController();
  final _taskNoteController = TextEditingController();
  final _remainderAmountController = TextEditingController();

  late ToDoDataBase db;

  // ── Tabs ──────────────────────────────────────────────────────────────────

  /// Tab identities, in display order. Kept separate from the labels so the
  /// tab content never has to parse a name back out of "Work  3".
  List<String> _tabNames() => [
    'All',
    ...db.categories.where(
      (c) => c != 'None' && !_hidingCategories.contains(c),
    ),
    'High',
    'Medium',
    'Low',
  ];

  List<Tab> _taskCategoryTabs() {
    // One pass over the list for every badge. This used to filter the whole
    // list per tab — and the pinned SliverAppBar rebuilds its tab bar on
    // every scroll frame while it collapses.
    int allPending = 0;
    final pendingByCategory = <String, int>{};
    final pendingByPriority = <String, int>{};
    for (final t in db.toDoList) {
      if (t.completed) continue;
      allPending++;
      pendingByCategory[t.category] = (pendingByCategory[t.category] ?? 0) + 1;
      pendingByPriority[t.priority] = (pendingByPriority[t.priority] ?? 0) + 1;
    }

    String label(String name) {
      final int n =
          name == 'All'
              ? allPending
              : db.categories.contains(name)
              ? pendingByCategory[name] ?? 0
              : pendingByPriority[name] ?? 0;
      return n > 0 ? '$name  $n' : name;
    }

    return [for (final name in _tabNames()) Tab(text: label(name))];
  }

  // ── Category management ───────────────────────────────────────────────────

  void changeCategories(
    List<String> newCategories,
    List<String> hidingCategories,
    Map<String, String> edittingCategories,
  ) {
    db.categories = newCategories;
    _hidingCategories = hidingCategories;
    db.hidingCategories = hidingCategories;
    db.saveHidingCategories();
    _tabController.dispose();
    _tabController = TabController(
      length: _taskCategoryTabs().length,
      vsync: this,
    );
    _uiRevision++;
    setState(() {
      for (int i = 0; i < db.toDoList.length; i++) {
        final task = db.toDoList[i];
        String currentCategory = task.category;
        if (edittingCategories.containsKey(currentCategory)) {
          db.toDoList[i].category = edittingCategories[currentCategory]!;
          currentCategory = db.toDoList[i].category;
        }
      }
      if (hidingCategories.contains(_selectedCategory)) {
        _selectedCategory = "None";
      } else if (edittingCategories.containsKey(_selectedCategory)) {
        _selectedCategory = edittingCategories[_selectedCategory]!;
      }
    });
    // Only tasks + category metadata changed — leave the calendar boxes alone.
    db.saveTasksAndCategories();
  }

  // ── Tab result cache ──────────────────────────────────────────────────────
  //
  // Each tab's search -> sort -> group result is reused until something it
  // depends on changes: the data (db.dataRevision covers every box write, and
  // _uiRevision covers in-page edits that precede their save), the grouping,
  // sorting or search query, the completed toggle, or the calendar day (the
  // default grouping is relative to today).
  int _uiRevision = 0;

  /// How many times a tab's list was actually recomputed (for tests).
  @visibleForTesting
  int debugTabComputations = 0;
  final Map<String, ({Object key, Map<String, List<Task>> grouped})> _tabCache =
      {};

  Object _tabCacheKey() {
    final n = DateTime.now();
    return (
      db.dataRevision,
      _uiRevision,
      grouping,
      sorting,
      query,
      showCompletedTasks,
      '${n.year}-${n.month}-${n.day}',
    );
  }

  // ── Task CRUD ─────────────────────────────────────────────────────────────

  /// Refreshes everything that shows tasks (tab labels, the lists, the
  /// urgent-task banner) after the data changed, without rebuilding the rest
  /// of the page. The pieces that depend on tasks select
  /// [DataProvider.taskRevision]; this bumps it.
  void _tasksChanged() {
    _uiRevision++;
    toDoList = db.toDoList;
    hotTasks = getUpcomingTasksWithinHotPeriod(toDoList);
    if (mounted) context.read<DataProvider>().markTasksChanged();
  }

  void checkBoxChanged(bool? value, int index) async {
    final task = db.toDoList[index];
    if (value == true && RepeatSeries.isRepeating(task) && !task.completed) {
      // A repeating task is one series: tick off this occurrence and roll
      // the same task forward. No copy is made.
      final moved = RepeatSeries.completeOccurrence(task);
      _tasksChanged();
      await db.saveTaskAt(index);
      if (moved) await _rescheduleReminders(task);
      if (!mounted) return;
      _tasksChanged();
      // Per-occurrence "done" stays in the app; only the end of a series
      // changes the calendars.
      SyncEngine.requestSoon();
      return;
    }
    if (value != null) {
      task.completedAt = value ? DateTime.now().toUtc().toString() : "none";
    }
    task.completed = !task.completed;
    _tasksChanged();
    // A toggle touches exactly one record — write only that one.
    await db.saveTaskAt(index);
    SyncEngine.requestSoon();
  }

  /// Cancels [task]'s reminders and schedules them for its current due date
  /// (after a repeating task rolled forward or a calendar moved it).
  Future<void> _rescheduleReminders(Task task) async {
    await NotificationService.cancelTaskReminders(task);
    if (task.completed ||
        task.reminderAmount < 0 ||
        task.reminderType == null ||
        task.reminderType == "none" ||
        !mounted) {
      return;
    }
    final index = db.toDoList.indexOf(task);
    if (index < 0) return;
    await NotificationService.scheduleInitialRemainderForTask(
      task.id,
      context,
      {
        'dueDate': task.dueDate,
        'dueTime': task.dueTime,
        'taskName': task.name,
        'taskPriority': task.priority,
        'remainderType': task.reminderType,
        'remainderAmount': task.reminderAmount,
        'repeatType': RepeatSeries.reminderRepeatType(task),
      },
      db,
      index,
    );
  }

  /// Applies the repeat choice from the task sheet to [task]: an explicit
  /// rule ('rrule') or one of the simple repeat types. Returns true if the
  /// series itself changed (rule or date), so its anchor moves.
  bool _applyRepeat(Task task, Map<String, dynamic> details, {required bool dateChanged}) {
    final custom = RRule.tryParse(details['rrule'] as String?);
    final rule = custom ?? RRule.fromRepeatType(details['repeatType'] as String?);
    final oldRule = RepeatSeries.ruleOf(task)?.toString();
    if (rule == null) {
      task.rrule = null;
      task.seriesStart = null;
      task.exDates = [];
      task.repeatType = 'none';
      return oldRule != null;
    }
    task.rrule = rule.toString();
    task.repeatType = rule.repeatType;
    final changed = oldRule != rule.toString() || dateChanged || task.seriesStart == null;
    if (changed) {
      // The series now starts at the date shown in the sheet.
      final due = RepeatSeries.dueUtc(task);
      task.seriesStart = due == null ? null : RepeatSeries.isoMinute(due);
      task.exDates = [];
    }
    return changed;
  }

  void saveNewTask(Map<String, dynamic> taskDetails) async {
    final selectedRemainderAmount = taskDetails['remainderAmount'];
    final String id = uuid.v4();
    final List<Map<String, dynamic>> subTaskMaps =
        (taskDetails['subTasks'] as List<Map<String, dynamic>>?) ?? [];
    final Task task = Task(
      name: taskDetails['taskName'],
      completed: false,
      note: taskDetails['taskNote'],
      dueDate: taskDetails['dueDate'],
      dueTime: taskDetails['dueTime'],
      category: taskDetails['taskCategory'],
      priority: taskDetails['taskPriority'],
      repeatType: taskDetails['repeatType'],
      reminderAmount: taskDetails['remainderAmount'],
      reminderType: taskDetails['remainderType'],
      isStarred:
          taskDetails['isStarred'] == "true" ||
          taskDetails['isStarred'] == true,
      createdAt: taskDetails['createdAt'],
      id: id,
      subtasks: subTaskMaps.map(SubTask.fromMap).toList(),
      localCalendarId: "",
      localEventId: "",
      remoteEventIds: ["", "", ""],
      source: "manual",
      completedAt: "none",
      notificationIds: [],
    );
    _applyRepeat(task, taskDetails, dateChanged: true);
    // Appends one record to the box instead of rewriting it.
    await db.appendTask(task);
    if (mounted) _tasksChanged();
    // A reminder is scheduled whenever one is set. (This used to check the
    // repeat type instead, so reminders on one-off tasks were never
    // scheduled and the permission prompt never appeared for them.)
    if (selectedRemainderAmount >= 0 &&
        taskDetails['remainderType'] != "none" &&
        mounted) {
      await NotificationService.scheduleInitialRemainderForTask(
        id,
        context,
        {...taskDetails, 'repeatType': RepeatSeries.reminderRepeatType(task)},
        db,
        db.toDoList.indexOf(task),
      );
    }
    await CordinateCalendars.addUpdateTaskToCalendars(db, task);
    if (mounted) _tasksChanged();
    _taskNameController.clear();
    _taskNoteController.clear();
    _remainderAmountController.clear();
  }

  // Deleted tasks whose reminders and calendar events are still live, keyed
  // by task id. They're only torn down once the Undo window closes, so an
  // undo restores the task exactly as it was — same event ids, same
  // scheduled reminders — instead of recreating them.
  final Map<String, Task> _pendingDeletes = {};

  void deleteTask(int index) async {
    if (index < 0 || index >= db.toDoList.length) return;
    final target = db.toDoList[index];
    if (RepeatSeries.isRepeating(target) && !target.completed) {
      final scope = await showRepeatScopeDialog(context, verb: 'Delete');
      if (scope == null || !mounted) return;
      if (scope == RepeatScope.thisOccurrence) {
        RepeatSeries.skipOccurrence(target);
      } else if (scope == RepeatScope.thisAndFollowing) {
        final due = RepeatSeries.dueUtc(target);
        if (due != null) RepeatSeries.endBefore(target, RepeatSeries.toWall(due));
      }
      if (scope != RepeatScope.all) {
        _tasksChanged();
        await db.saveTaskAt(db.toDoList.indexOf(target));
        await _rescheduleReminders(target);
        if (mounted) _tasksChanged();
        SyncEngine.requestSoon();
        return;
      }
    }
    index = db.toDoList.indexOf(target);
    if (index < 0) return;
    final deletedTask = db.toDoList[index];
    _pendingDeletes[deletedTask.id] = deletedTask;
    // Keeps the sync engine off its calendar events until Undo has expired.
    db.pendingDeleteIds.add(deletedTask.id);
    // A copy goes to Recently deleted now, so it survives the app being
    // closed during the Undo window.
    await db.addToBin([deletedTask]);

    // Deletes one record from the box rather than rewriting all of them.
    await db.removeTaskAt(index);
    if (!mounted) {
      await _purgeDeletedTask(deletedTask);
      return;
    }
    _tasksChanged();

    final reason =
        await ScaffoldMessenger.of(context)
            .showSnackBar(
              SnackBar(
                content: const Text("Task deleted"),
                behavior: SnackBarBehavior.floating,
                action: SnackBarAction(
                  label: "Undo",
                  onPressed: () => _undoDelete(deletedTask, index),
                ),
              ),
            )
            .closed;

    if (reason != SnackBarClosedReason.action) {
      await _purgeDeletedTask(deletedTask);
    }
  }

  void _undoDelete(Task task, int index) {
    // Already purged (e.g. the app was backgrounded mid-window) — its
    // reminders and events are gone, so don't resurrect a half-task.
    if (_pendingDeletes.remove(task.id) == null) return;
    db.pendingDeleteIds.remove(task.id);
    db.removeFromBin([task.id]);
    if (!mounted) return;
    // Other deletes may have shortened the list since; insertTaskAt clamps.
    // The list changes immediately; the box write is a single record.
    db.insertTaskAt(index, task);
    _tasksChanged();
  }

  /// Cancels a deleted task's reminders and removes its calendar events.
  /// No-op if the delete was undone or already purged.
  Future<void> _purgeDeletedTask(Task task) async {
    if (_pendingDeletes.remove(task.id) == null) return;
    await NotificationService.cancelTaskReminders(task);
    await CordinateCalendars.deleteTaskFromCalendars(db, task);
  }

  void editTask(int index, Map<String, dynamic> taskDetails) async {
    // Reminders carry the task's own id, so their Done / Snooze buttons can
    // find it.
    final String id = db.toDoList[index].id;
    {
      final task = db.toDoList[index];
      final dateChanged =
          task.dueDate != taskDetails['dueDate'] ||
          task.dueTime != taskDetails['dueTime'];
      task.name = taskDetails['taskName'];
      task.note = taskDetails['taskNote'];
      task.dueDate = taskDetails['dueDate'];
      task.dueTime = taskDetails['dueTime'];
      task.category = taskDetails['taskCategory'];
      task.priority = taskDetails['taskPriority'];
      task.repeatType = taskDetails['repeatType'];
      task.reminderAmount = taskDetails['remainderAmount'];
      task.reminderType = taskDetails['remainderType'];
      task.isStarred = taskDetails['isStarred'];
      task.createdAt = taskDetails['createdAt'];
      final List<Map<String, dynamic>> subTaskMaps =
          (taskDetails['subTasks'] as List<Map<String, dynamic>>?) ?? [];
      task.subtasks = subTaskMaps.map(SubTask.fromMap).toList();
      // Editing a repeating task edits the whole series.
      _applyRepeat(task, taskDetails, dateChanged: dateChanged);
    }
    _tasksChanged();
    await NotificationService.cancelTaskReminders(db.toDoList[index]);
    if (taskDetails['remainderAmount'] >= 0 &&
        taskDetails['remainderType'] != "none" &&
        mounted) {
      await NotificationService.scheduleInitialRemainderForTask(
        id,
        context,
        {
          ...taskDetails,
          'repeatType': RepeatSeries.reminderRepeatType(db.toDoList[index]),
        },
        db,
        index,
      );
    }
    await CordinateCalendars.addUpdateTaskToCalendars(db, db.toDoList[index]);
    // An edit rewrites one record in place.
    await db.saveTaskAt(index);
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    db = widget.db;
    WidgetsBinding.instance.addObserver(this);
    _hidingCategories = List<String>.from(db.hidingCategories);

    _remainderAmountController.text = "0";
    _tabController = TabController(
      length: _taskCategoryTabs().length,
      vsync: this,
    );

    grouping = context.read<GroupingProvider>().mode;
    sortingProvider = context.read<SortingProvider>();
    sorting = sortingProvider.mode;
    query = context.read<SearchingProvider>().query;

    toDoList = db.toDoList;
    hotTasks = getUpcomingTasksWithinHotPeriod(toDoList);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // Safe to use context and show dialogs here
      if (widget.updateMissedTasks) {
        // Repeating tasks still on a past day move to today's (or the next)
        // occurrence; missed ones stay visible in their history.
        final moved = <Task>[];
        for (final t in db.toDoList) {
          if (RepeatSeries.catchUp(t)) moved.add(t);
        }
        if (moved.isNotEmpty) {
          await db.saveTasksAt(moved.map(db.toDoList.indexOf));
          for (final t in moved) {
            if (!mounted) break;
            await _rescheduleReminders(t);
          }
          if (mounted) _tasksChanged();
        }
      }
      // Apply the "remove past tasks" preference once the catch-up has made
      // sure every repeating series has its next occurrence.
      final removed = await PastTaskCleanup.run(db);
      if (removed > 0 && mounted) _tasksChanged();

      await importViewOnly();
      // Daily Google Drive backup, when switched on (never blocks or throws).
      if (widget.updateMissedTasks) unawaited(DriveBackup.autoBackupIfDue(db));
    });

    // The Done button on a reminder, and the morning plan notification.
    // Only the main list handles them.
    if (widget.updateMissedTasks) {
      NotificationService.onOpenDailyPlan = _openDailyPlan;
      if (NotificationService.pendingOpenDailyPlan) {
        NotificationService.pendingOpenDailyPlan = false;
        WidgetsBinding.instance.addPostFrameCallback((_) => _openDailyPlan());
      }
      NotificationService.onMarkDone = _completeFromNotification;
      final pending = NotificationService.pendingDoneTaskId;
      if (pending != null) {
        NotificationService.pendingDoneTaskId = null;
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _completeFromNotification(pending),
        );
      }
    }
  }

  /// Done tapped on a reminder: completes the task (one occurrence, for a
  /// repeating task) as if its checkbox was ticked.
  void _completeFromNotification(String taskId) {
    if (!mounted) return;
    final index = db.toDoList.indexWhere((t) => t.id == taskId);
    if (index < 0) return;
    final task = db.toDoList[index];
    if (task.completed) return;
    if (!RepeatSeries.isRepeating(task)) {
      // Its other reminders would still go off for a finished task.
      NotificationService.cancelTaskReminders(task);
    }
    checkBoxChanged(true, index);
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(content: Text('"${task.name}" marked done')),
    );
  }

  /// Moves the overdue one-off tasks among [tasks] to today, keeping their
  /// times. Undo puts them back.
  Future<void> _moveOverdueToToday(List<Task> tasks) async {
    final undo = await OverdueService.moveToToday(db, tasks);
    if (undo.isEmpty || !mounted) return;
    _tasksChanged();
    SyncEngine.requestSoon();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          undo.length == 1 ? 'Moved 1 task to today' : 'Moved ${undo.length} tasks to today',
        ),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () async {
            final restored = await OverdueService.undo(db, undo);
            if (!mounted) return;
            _tasksChanged();
            SyncEngine.requestSoon();
            for (final t in restored) {
              if (!mounted) break;
              await _rescheduleReminders(t);
            }
          },
        ),
      ),
    );
    // Reminders follow the new date.
    final ids = {for (final u in undo) u.id};
    for (final t in db.toDoList.where((t) => ids.contains(t.id)).toList()) {
      if (!mounted) break;
      await _rescheduleReminders(t);
    }
  }

  /// Reminders of tasks a calendar sync moved, scheduled for the new time.
  Future<void> _rescheduleMovedReminders() async {
    if (db.remindersToReschedule.isEmpty) return;
    final n = await ReminderRescheduler.run(db);
    if (n > 0 && mounted) _tasksChanged();
  }

  // The user may have granted notification permission from system Settings
  // while the app was in the background — pick up any daily summaries that
  // were skipped for lack of it.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      NotificationService.scheduleDailySummaryNotifications(db);
      _rescheduleMovedReminders();
    } else if (state == AppLifecycleState.paused) {
      // The app may be killed while backgrounded, which would strand a
      // pending delete's reminders and calendar events. Commit them now.
      if (_pendingDeletes.isEmpty) return;
      for (final task in _pendingDeletes.values.toList()) {
        _purgeDeletedTask(task);
      }
      // Its Undo would now be a no-op, so don't leave it on screen.
      ScaffoldMessenger.maybeOf(context)?.clearSnackBars();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    if (NotificationService.onMarkDone == _completeFromNotification) {
      NotificationService.onMarkDone = null;
    }
    if (NotificationService.onOpenDailyPlan == _openDailyPlan) {
      NotificationService.onOpenDailyPlan = null;
    }
    _scrollController.dispose();
    _isDuringAnimation.dispose();
    _tabController.dispose();
    _taskNameController.dispose();
    _taskNoteController.dispose();
    _remainderAmountController.dispose();
    super.dispose();
  }

  late SortingProvider sortingProvider;
  late GroupingMode grouping;
  late SortingMode sorting;
  late String query;

  bool showCompletedTasks = false;

  final ScrollController _scrollController = ScrollController();

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    grouping = context.watch<GroupingProvider>().mode;
    sortingProvider = context.watch<SortingProvider>();
    sorting = sortingProvider.mode;
    // Deliberately NOT watching CalendarSyncProvider here: its progress ticks
    // fire several times per sync and would rebuild the whole page (and every
    // tab's sort → filter → group pipeline) for a number that only the sync
    // bar displays. The Consumer around _buildSyncBar scopes it to that bar.
    query = context.watch<SearchingProvider>().query;

    return Scaffold(
      drawer: MyDrawer(
        db: db,
        onOpenDailyPlan: _openDailyPlan,
        filePath: widget.filePath,
        onImported: () {
          db.loadData();
          _tabController.dispose();
          _tabController = TabController(
            length: _taskCategoryTabs().length,
            vsync: this,
          );
          toDoList = db.toDoList;
          hotTasks = getUpcomingTasksWithinHotPeriod(toDoList);
          setState(() {});
        },
      ),
      key: _scaffoldKey,
      bottomNavigationBar: const TaskBottomNavBar(current: 1),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) {
          return [
            // Tab labels carry pending counts, so they follow task changes.
            Selector<DataProvider, int>(
              selector: (_, data) => data.taskRevision,
              builder: (context, _, __) {
                // Computed once per rebuild and handed to the app bar as a
                // closure, so its per-scroll-frame rebuilds reuse it.
                final tabs = _taskCategoryTabs();
                return TaskPageAppBar(
                  db: db,
                  hidingCategories: _hidingCategories,
                  onCategoryChanged:
                      (newC, hidden, editting) =>
                          changeCategories(newC, hidden, editting),
                  categoryTypes: db.categories,
                  onChanged: (index, value) => checkBoxChanged(value, index),
                  deleteFunction: (index) => deleteTask(index),
                  onTaskChnaged:
                      (index, taskDetails) => editTask(index, taskDetails),
                  pageContext: context,
                  categoriesAndPriorities:
                      db.categories +
                      ["High", "Medium", "Low"] +
                      ["Completed", "Pending", "Missed"],
                  openDrawer: () => _scaffoldKey.currentState?.openDrawer(),
                  taskCategoryTabs: () => tabs,
                  tabController: _tabController,
                );
              },
            ),
          ];
        },
        // Body uses a Column so the warning banner and sync bar
        // don't overlap the tab content
        body: Column(
          children: [
            // Warning banner — replaces the overlapping warning FAB
            Selector<DataProvider, int>(
              selector: (_, data) => data.taskRevision,
              builder:
                  (_, __, ___) =>
                      warningColor != null
                          ? _buildWarningBanner()
                          : const SizedBox.shrink(),
            ),
            // Sync progress bar — full-width, theme-aware
            Consumer<CalendarSyncProvider>(
              builder: (_, sync, __) {
                if (!sync.isSyncing) return const SizedBox.shrink();
                return _buildSyncBar(sync);
              },
            ),
            // Tab content
            Expanded(
              child: Selector<DataProvider, int>(
                selector: (_, data) => data.taskRevision,
                builder: (context, _, __) {
                  final tabNames = _tabNames();
                  _rebuildTaskIndex();
                  return TabBarView(
                    controller: _tabController,
                    // Each tab is wrapped in a Builder so its sort → filter →
                    // search → group pipeline runs when TabBarView actually
                    // builds that page, not eagerly for all ~8 tabs.
                    children: [
                      for (final name in tabNames)
                        Builder(
                          builder:
                              (_) => _buildTasksForTab(
                                name,
                                grouping,
                                sorting,
                                query,
                              ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            // Long press: a new task from a template, in one tap.
            onLongPress: _createFromTemplate,
            child: FloatingActionButton(
            heroTag: "Add_Task",
            tooltip: 'Add task',
            onPressed:
                () => showModalBottomSheet(
                  isScrollControlled: true,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  backgroundColor: Colors.transparent,
                  context: context,
                  builder:
                      (context) => CreateTaskSheet(
                        isStarred: _isStarred,
                        taskName: "",
                        taskNote: "",
                        initialSubtasks: [],
                        buttonText: "Add Task",
                        onSave: (taskDetails) => saveNewTask(taskDetails),
                        repeatTypes: repeatTypes,
                        priorityTypes: priorityTypes,
                        remainderTypes: remainderTypes,
                        categoryTypes: db.categories,
                        initialCategory: db.settings.defaultCategory,
                        initialDueDate:
                            DateTimeUtilsHelper.initialDueDateFromSetting(
                              db.settings.defaultDueDate,
                            ),
                        initialRemainderAmount:
                            int.tryParse(db.settings.reminderTime) ?? 0,
                        initialRemainderType:
                            db.settings.reminderTypeNormalized,
                        firstDayOfWeek: db.settings.firstDayOfWeek,
                        loadTemplates: () => db.taskTemplates,
                        onDeleteTemplate: db.removeTaskTemplate,
                      ),
                ),
            backgroundColor: context.appColors.accent,
            foregroundColor: context.appColors.onAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Icon(Icons.add_rounded),
          ),
          ),
          const SizedBox(height: 10),
          // AnimatedSwitcher hides the FAB cleanly during completion animation
          ValueListenableBuilder<bool>(
            valueListenable: _isDuringAnimation,
            builder:
                (context, isDuringAnimation, _) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child:
                      isDuringAnimation
                          ? const SizedBox(
                            key: ValueKey('hidden'),
                            height: 56,
                            width: 56,
                          )
                          : FloatingActionButton(
                            key: const ValueKey('visible'),
                            heroTag: "Completed_Tasks",
                            tooltip:
                                showCompletedTasks
                                    ? 'Hide completed'
                                    : 'Show completed',
                            onPressed:
                                () => setState(
                                  () =>
                                      showCompletedTasks = !showCompletedTasks,
                                ),
                            backgroundColor: context.appColors.accent,
                            foregroundColor: context.appColors.onAccent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Icon(
                              showCompletedTasks
                                  ? Icons.close_rounded
                                  : Icons.check_rounded,
                            ),
                          ),
                ),
          ),
        ],
      ),
    );
  }

  // ── UI helpers ────────────────────────────────────────────────────────────

  Widget _buildWarningBanner() {
    return GestureDetector(
      onTap: () => showPendingPriorityTasksDialog(context),
      child: Container(
        width: double.infinity,
        color: warningColor,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.white, size: 18),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Urgent tasks need attention — tap to review',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.white, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildSyncBar(CalendarSyncProvider sync) {
    return Container(
      color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.95),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          Text(
            'Syncing ${(sync.progress * 100).toStringAsFixed(0)}%',
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.7),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LinearProgressIndicator(
              value: sync.progress,
              minHeight: 4,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          IconButton(
            tooltip: 'Hide',
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            onPressed: sync.dismiss,
            icon: const Icon(Icons.close_rounded),
          ),
        ],
      ),
    );
  }

  // Formats stored group keys into human-readable labels
  String _formatGroupKey(String key) {
    if (key.toLowerCase() == 'today') return 'Today';
    if (RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(key)) {
      final dt = DateTime.tryParse(key);
      if (dt != null) {
        return DateTimeUtilsHelper.displayDateFriendly(dt, db.settings);
      }
    }
    if (RegExp(r'^\d{4}-\d{2}$').hasMatch(key)) {
      final dt = DateTime.tryParse('$key-01');
      if (dt != null) {
        return DateTimeUtilsHelper.displayMonthYear(dt, db.settings);
      }
    }
    if (RegExp(r'^\d{4}$').hasMatch(key)) return key;
    return key.toUpperCase();
  }

  String _formatDueDate(String? date, String? time) {
    if (date == null || date.isEmpty) return 'No date';
    final dt = DateTime.tryParse('$date ${time ?? ""}');
    if (dt == null) return date;
    return '${DateTimeUtilsHelper.displayDateFriendly(dt, db.settings)} '
        '${DateTimeUtilsHelper.displayTime(dt, db.settings)}';
  }

  // ── Tab content builder ───────────────────────────────────────────────────

  // Expansion state per "tab|group", kept across rebuilds. Groups the user
  // hasn't toggled fall back to [_defaultExpanded].
  final Map<String, bool> _expandedGroups = {};

  bool _defaultExpanded(String groupKey) {
    final now = DateTime.now().toString();
    return groupKey == 'today' ||
        groupKey == now.substring(0, 10) ||
        groupKey == now.substring(0, 7) ||
        groupKey == now.substring(0, 4);
  }

  // Task → its position in db.toDoList, rebuilt once per page build. Tiles
  // used to call db.toDoList.indexOf(task) each, which made building a
  // group O(n²). Identity-keyed: the list holds the same objects across
  // rebuilds, and identity stays unique even if two tasks share an id.
  Map<Task, int> _indexOfTask = Map.identity();

  void _rebuildTaskIndex() {
    _indexOfTask = Map.identity();
    for (int i = 0; i < db.toDoList.length; i++) {
      _indexOfTask[db.toDoList[i]] = i;
    }
  }

  Widget _buildTasksForTab(
    String name,
    GroupingMode grouping,
    SortingMode sorting,
    String query,
  ) {
    final cacheKey = _tabCacheKey();
    final cached = _tabCache[name];
    final Map<String, List<Task>> grouped;
    if (cached != null && cached.key == cacheKey) {
      grouped = cached.grouped;
    } else {
      // Filter first, then sort once — the old pipeline sorted the whole
      // "All" list, filtered it, then sorted the survivors again.
      Iterable<Task> source;
      if (name == "All") {
        source = db.toDoList;
      } else if (db.categories.contains(name)) {
        source = db.toDoList.where((t) => t.category == name);
      } else if (["High", "Medium", "Low"].contains(name)) {
        source = db.toDoList.where((t) => t.priority == name);
      } else {
        source = const [];
      }

      List<Task> tasksOfThisTab =
          source.where((t) => t.completed == showCompletedTasks).toList();
      tasksOfThisTab = SearchTasks.searchByQuery(query, tasksOfThisTab);
      tasksOfThisTab = SortTasksService.sortTasksByMode(
        tasksOfThisTab,
        sorting,
      );

      grouped = GroupTasksService.groupTasksByMode(
        tasksOfThisTab,
        grouping,
        showCompletedTasks,
      );
      debugTabComputations++;
      _tabCache[name] = (key: cacheKey, grouped: grouped);
    }

    // Empty state
    if (grouped.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              showCompletedTasks ? Icons.task_alt : Icons.checklist_rtl,
              size: 72,
              color: Theme.of(
                context,
              ).colorScheme.onSurface.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 16),
            Text(
              showCompletedTasks ? 'No completed tasks' : 'No tasks here',
              style: TextStyle(
                fontSize: 16,
                color: Theme.of(
                  context,
                ).colorScheme.onSurface.withValues(alpha: 0.4),
              ),
            ),
            if (!showCompletedTasks) ...[
              const SizedBox(height: 6),
              Text(
                'Tap + to add one',
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.25),
                ),
              ),
            ],
          ],
        ),
      );
    }

    // One flat CustomScrollView of slivers. Previously each group was a
    // ReorderableListView with shrinkWrap inside an outer ListView, which
    // lays out *every* tile in an expanded group up front — the main source
    // of jank with long lists. SliverReorderableList builds only the tiles
    // on screen.
    return RefreshIndicator(
      onRefresh: importViewOnly,
      child: CustomScrollView(
        slivers: [
          for (final entry in grouped.entries)
            _buildGroupSliver(name, entry.key, entry.value),
          const SliverToBoxAdapter(child: SizedBox(height: 100)),
        ],
      ),
    );
  }

  Widget _buildGroupSliver(String tabName, String groupKey, List<Task> tasks) {
    final cs = Theme.of(context).colorScheme;
    final expansionKey = '$tabName|$groupKey';
    final isExpanded =
        _expandedGroups[expansionKey] ?? _defaultExpanded(groupKey);
    final showCalendarSection = groupKey == 'today' && !showCompletedTasks;
    final overdueCount =
        groupKey == 'missed' && !showCompletedTasks
            ? OverdueService.overdue(tasks).length
            : 0;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          color: cs.surface,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 3,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        sliver: SliverMainAxisGroup(
          slivers: [
            SliverToBoxAdapter(
              child: InkWell(
                borderRadius: BorderRadius.circular(14),
                onTap:
                    () => setState(
                      () => _expandedGroups[expansionKey] = !isExpanded,
                    ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatGroupKey(groupKey),
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      if (overdueCount > 0)
                        TextButton.icon(
                          key: const ValueKey('move_overdue_to_today'),
                          onPressed: () => _moveOverdueToToday(tasks),
                          icon: const Icon(Icons.today_outlined, size: 18),
                          label: Text(
                            overdueCount == 1
                                ? 'Move to today'
                                : 'Move $overdueCount to today',
                          ),
                          style: TextButton.styleFrom(
                            foregroundColor: context.appColors.accent,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      AnimatedRotation(
                        turns: isExpanded ? 0.5 : 0,
                        duration: const Duration(milliseconds: 200),
                        child: const Icon(Icons.expand_more),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (isExpanded) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 6),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    tasks.length == 1 ? '1 task' : '${tasks.length} tasks',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: context.appColors.accent,
                    ),
                  ),
                ),
              ),
              if (tasks.isEmpty)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Icon(Icons.task_alt, color: Colors.grey, size: 28),
                        SizedBox(height: 6),
                        Text("No tasks", style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverReorderableList(
                    itemCount: tasks.length,
                    proxyDecorator:
                        (child, _, __) => Material(
                          color: Colors.transparent,
                          elevation: 6,
                          borderRadius: BorderRadius.circular(15),
                          child: child,
                        ),
                    onReorder: (oldIndex, newIndex) {
                      if (newIndex > oldIndex) newIndex -= 1;
                      final int from = db.toDoList.indexOf(tasks[oldIndex]);
                      final int to = db.toDoList.indexOf(tasks[newIndex]);
                      // One record is rewritten: the moved task gets an
                      // order between its new neighbours.
                      db.moveTask(from, to);
                      if (sortingProvider.mode != SortingMode.manual) {
                        sortingProvider.setMode(SortingMode.manual);
                      }
                      _tasksChanged();
                    },
                    itemBuilder:
                        (context, index) => ReorderableDelayedDragStartListener(
                          key: ObjectKey(tasks[index]),
                          index: index,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: _buildTaskTile(tasks[index]),
                          ),
                        ),
                  ),
                ),
              if (showCalendarSection)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverToBoxAdapter(
                    child: _buildTodayCalendarEvents(),
                  ),
                ),
              const SliverToBoxAdapter(child: SizedBox(height: 12)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTaskTile(Task task) {
    return TaskTile(
      source: task.source,
      disableCompleted: () {
        _isDuringAnimation.value = !_isDuringAnimation.value;
      },
      initialSubtasks: task.subtasks.map((s) => s.toMap()).toList(),
      index: _indexOfTask[task] ?? db.toDoList.indexOf(task),
      isStarred: task.isStarred,
      taskName: task.name,
      taskCompleted: task.completed,
      taskNote: task.note ?? '',
      dueDate: DateTimeUtilsHelper.parseDate(task.dueDate),
      dueTime:
          task.dueTime != "00:00"
              ? DateTimeUtilsHelper.parseTime(task.dueTime!)
              : null,
      taskCategory: task.category,
      taskPriority: task.priority,
      repeatType: task.repeatType ?? 'none',
      repeatInfo: RepeatInfo.of(task),
      rrule: task.rrule,
      remainderAmount: task.reminderAmount,
      remainderType: task.reminderType ?? 'none',
      onChanged: (index, value) => checkBoxChanged(value, index),
      deleteFunction: (context) => deleteTask(db.toDoList.indexOf(task)),
      onEdit: (index, taskDetails) => editTask(index, taskDetails),
      repeatTypes: repeatTypes,
      priorityTypes: priorityTypes,
      remainderTypes: remainderTypes,
      categoryTypes: db.categories,
      playCompletionTone: db.settings.completionTone,
      playCompletionAnimation: db.settings.completionAnimation,
      settings: db.settings,
      onSplitIntoSteps: () => _splitIntoSteps(task),
      onSaveAsTemplate: () => _saveAsTemplate(task),
    );
  }

  // ── Templates, AI steps, daily plan ───────────────────────────────────────

  Future<void> _saveAsTemplate(Task task) async {
    final label = await showDialog<String>(
      context: context,
      builder: (_) => _TemplateNameDialog(task: task),
    );
    if (label == null || !mounted) return;
    final template = TaskTemplate.fromTask(task, label: label);
    db.addTaskTemplate(template);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          'Saved template "${template.label}". Long-press + to use it.',
        ),
      ),
    );
  }

  /// Long press on +: picks a template and adds the task at once, due on the
  /// default due day.
  Future<void> _createFromTemplate() async {
    final t = await showTemplatePicker(
      context,
      load: () => db.taskTemplates,
      onDelete: db.removeTaskTemplate,
      title: 'New task from template',
    );
    if (t == null || !mounted) return;
    final day =
        DateTimeUtilsHelper.initialDueDateFromSetting(db.settings.defaultDueDate) ??
        DateTime.now();
    final utc = DateTimeUtilsHelper.toUtcUsingLocal(
      DateTime(day.year, day.month, day.day, 23, 59),
    );
    saveNewTask(
      t.toTaskDetails(
        dueDate: DateTimeUtilsHelper.formatDate(utc),
        dueTime: DateTimeUtilsHelper.formatTime(utc),
      ),
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Added "${t.taskName}" from template'),
      ),
    );
  }

  /// Asks the AI for steps and adds the ones the user keeps as subtasks.
  Future<void> _splitIntoSteps(Task task) async {
    final picked = await showSplitStepsSheet(
      context,
      taskName: task.name,
      load: () => AiBreakdown.suggestSteps(task),
    );
    if (picked == null || picked.isEmpty || !mounted) return;
    task.subtasks = [...task.subtasks, for (final n in picked) SubTask(name: n)];
    final i = db.toDoList.indexOf(task);
    if (i >= 0) await db.saveTaskAt(i);
    if (!mounted) return;
    _tasksChanged();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          picked.length == 1 ? 'Added 1 step' : 'Added ${picked.length} steps',
        ),
      ),
    );
  }

  /// The morning plan screen (from the notification or the drawer).
  Future<void> _openDailyPlan() async {
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DailyPlanPage(db: db, onComplete: _completeFromPlan),
      ),
    );
    if (mounted) _tasksChanged();
  }

  Future<void> _completeFromPlan(Task task) async {
    final i = db.toDoList.indexOf(task);
    if (i >= 0 && !task.completed) checkBoxChanged(true, i);
  }

  void _toggleCalendarEvents() {
    setState(() {
      db.settings = db.settings.copyWith(
        calendarEventsCollapsed: !db.settings.calendarEventsCollapsed,
      );
    });
    db.saveSettings();
  }

  Widget _buildTodayCalendarEvents() {
    // Events that are the app's own tasks are never shown a second time.
    db.refreshLinkedIds();
    final todayCalEvents = [
      ...db.localCalTasks.where(db.isForeignEvent).where(_isCalEventForToday),
      ...db.googleCalTasks.where(db.isForeignEvent).where(_isCalEventForToday),
      ...db.outlookCalTasks.where(db.isForeignEvent).where(_isCalEventForToday),
    ];
    final collapsed = db.settings.calendarEventsCollapsed;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        CalendarEventsHeader(
          count: todayCalEvents.length,
          collapsed: collapsed,
          onToggle: _toggleCalendarEvents,
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child:
              collapsed
                  ? const SizedBox(width: double.infinity)
                  : todayCalEvents.isEmpty
                  ? Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: Text(
                        "No calendar events today",
                        style: TextStyle(
                          fontSize: 14,
                          color: context.appColors.muted,
                        ),
                      ),
                    ),
                  )
                  : Column(
                    children: [
                      const SizedBox(height: 2),
                      for (final e in todayCalEvents)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: SyncTile(task: e, settings: db.settings),
                        ),
                    ],
                  ),
        ),
      ],
    );
  }

  // ── Calendar helpers ──────────────────────────────────────────────────────

  bool _isCalEventForToday(CalendarEvent task) {
    final now = DateTime.now().toUtc();
    final today = DateTime.utc(now.year, now.month, now.day);
    DateTime? storedDate = DateTimeUtilsHelper.combineDateAndTime(
      DateTimeUtilsHelper.parseDate(task.dueDate),
      DateTimeUtilsHelper.parseTime(task.dueTime!),
    );
    storedDate = DateTimeUtilsHelper.utcDateTimeFromUTCvalues(storedDate);
    final storedDay = DateTime.utc(
      storedDate.year,
      storedDate.month,
      storedDate.day,
    );

    if (storedDay.isAfter(today)) return false;
    switch (task.repeatType?.toLowerCase() ?? 'none') {
      case 'daily':
        return true;
      case 'weekly':
        return storedDate.weekday == now.weekday;
      case 'monthly':
        return storedDate.day == now.day;
      case 'yearly':
        return storedDate.month == now.month && storedDate.day == now.day;
      default:
        return storedDay.isAtSameMomentAs(today);
    }
  }

  Map<String, List<Task>> getUpcomingTasksWithinHotPeriod(List<Task> toDoList) {
    final now = DateTime.now().toUtc();
    final twoHoursLater = now.add(const Duration(hours: 2));
    final oneHourLater = now.add(const Duration(hours: 1));

    final Map<String, List<Task>> result = {'High': [], 'Medium': []};

    for (var task in toDoList) {
      final String priority = task.priority;
      final String dueDateStr = task.dueDate ?? '';
      final String dueTimeStr = task.dueTime ?? '';

      // Fix: remove force-unwrap — skip malformed dates instead of crashing
      DateTime? dueDate = DateTime.tryParse('$dueDateStr $dueTimeStr');
      if (dueDate == null) continue;

      dueDate = DateTime.utc(
        dueDate.year,
        dueDate.month,
        dueDate.day,
        dueDate.hour,
        dueDate.minute,
        dueDate.second,
      );

      if (dueDate.isAfter(now) && !task.completed) {
        if (priority == 'High' && dueDate.isBefore(twoHoursLater)) {
          result['High']!.add(task);
        } else if (priority == 'Medium' && dueDate.isBefore(oneHourLater)) {
          result['Medium']!.add(task);
        }
      }
    }

    // Fix: use null instead of Colors.white as the "no warning" sentinel
    if (result['High']!.isNotEmpty) {
      warningColor = const Color(0xFFE63836);
    } else if (result['Medium']!.isNotEmpty) {
      warningColor = const Color.fromARGB(255, 255, 193, 59);
    } else {
      warningColor = null;
    }

    return result;
  }

  void showPendingPriorityTasksDialog(BuildContext context) {
    final List<Task> highPriorityTasks = hotTasks['High'] ?? [];
    final List<Task> mediumPriorityTasks = hotTasks['Medium'] ?? [];

    if (highPriorityTasks.isEmpty && mediumPriorityTasks.isEmpty) return;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final cs = Theme.of(context).colorScheme;
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            decoration: BoxDecoration(
              // Fix: theme-aware surface color instead of hardcoded grey[100]
              color: cs.surface,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black26,
                  blurRadius: 12,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 50,
                    height: 5,
                    decoration: BoxDecoration(
                      color: context.appColors.accent,
                      borderRadius: BorderRadius.circular(2.5),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Center(
                  child: Text(
                    'Pending Priority Tasks',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                  ),
                ),
                const SizedBox(height: 24),
                Flexible(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (highPriorityTasks.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              // Fix: theme errorContainer instead of red[100]
                              color: cs.errorContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'High Priority',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: cs.error,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...highPriorityTasks.map(
                            (task) => Card(
                              // Fix: theme-aware card instead of red[50]
                              color: cs.errorContainer.withValues(alpha: 0.5),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: Icon(
                                  Icons.priority_high,
                                  color: cs.error,
                                ),
                                title: Text(
                                  task.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                // Fix: formatted date instead of raw string
                                subtitle: Text(
                                  'Due: ${_formatDueDate(task.dueDate, task.dueTime)}',
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                        if (mediumPriorityTasks.isNotEmpty) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 12,
                            ),
                            decoration: BoxDecoration(
                              // Fix: theme-aware amber tint instead of orange[100]
                              color: const Color(
                                0xFFFFB300,
                              ).withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'Medium Priority',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Color(0xFFFFB300),
                                fontSize: 16,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          ...mediumPriorityTasks.map(
                            (task) => Card(
                              color: const Color(
                                0xFFFFB300,
                              ).withValues(alpha: 0.1),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.low_priority,
                                  color: Color(0xFFFFB300),
                                ),
                                title: Text(
                                  task.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                subtitle: Text(
                                  'Due: ${_formatDueDate(task.dueDate, task.dueTime)}',
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.appColors.accent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'OK',
                      style: TextStyle(
                        fontSize: 16,
                        color: context.appColors.onAccent,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Calendar sync ─────────────────────────────────────────────────────────

  Future<void> importViewOnly() async {
    final syncProvider = context.read<CalendarSyncProvider>();

    // Sign-in is restored in the background after the first frame; wait for
    // it so the first sync does not run signed out.
    await AppStartup.ready;
    if (!mounted) return;

    final String localCalendarId = db.syncToCalendars["local"];
    final String outlookCalendarId = db.syncToCalendars["outlook"];
    final String googleCalendarId = db.syncToCalendars["google"];

    // A provider that is switched off must not keep showing cached events.
    var clearedAny = false;
    if (localCalendarId == "none" && db.localCalTasks.isNotEmpty) {
      await db.clearLocalCalTasks();
      clearedAny = true;
    }
    if (outlookCalendarId == "none" && db.outlookCalTasks.isNotEmpty) {
      await db.clearOutlookCalTasks();
      clearedAny = true;
    }
    if (googleCalendarId == "none" && db.googleCalTasks.isNotEmpty) {
      await db.clearGoogleCalTasks();
      clearedAny = true;
    }
    if (clearedAny && mounted) _tasksChanged();

    final anyLinked = localCalendarId != "none" ||
        outlookCalendarId != "none" ||
        googleCalendarId != "none" ||
        db.viewOnlyCalendars.values.any((v) => v.isNotEmpty) ||
        db.oneWayCalendars.isNotEmpty;
    if (!anyLinked) return;

    final problems = <SyncProblem>[];
    // Error keys are provider keys, or one-way keys like "up:google:<id>".
    SyncService? serviceOf(String key) => switch (OneWayCalendar.providerOf(key)) {
      'google' => SyncService.googleCalendar,
      'outlook' => SyncService.outlookCalendar,
      _ => null,
    };

    syncProvider.startSync();
    // 1. Two-way sync of the tasks with every linked ToDoList calendar.
    final report = await SyncEngine.syncNow();
    syncProvider.updateProgress(0.5);
    for (final e in report.errors.entries) {
      final service = serviceOf(e.key);
      if (service != null) problems.add(SyncProblem.classify(e.value, service));
    }

    // 2. Refresh the calendars that are only shown, not synced. They touch
    //    separate lists and boxes, so they run together.
    final failed = report.errors.keys.toSet();
    final jobs = <(SyncService?, Future<void> Function())>[
      if (db.viewOnlyCalendars["local"]!.isNotEmpty || db.localCalTasks.isNotEmpty)
        (null, () => LocalCalendarService.refreshViewOnlyCalendars(db)),
      if ((db.viewOnlyCalendars["outlook"]!.isNotEmpty || db.outlookCalTasks.isNotEmpty) &&
          !failed.contains('outlook'))
        (
          SyncService.outlookCalendar,
          () async {
            await OutlookAuthService.acquireTokenSilently();
            await OutlookCalendarService.refreshViewOnlyCalendars(db);
          },
        ),
      if ((db.viewOnlyCalendars["google"]!.isNotEmpty || db.googleCalTasks.isNotEmpty) &&
          !failed.contains('google'))
        (
          SyncService.googleCalendar,
          () async {
            if (!await GoogleAuthService.ensureApisReady()) {
              throw GoogleAuthService.lastError ?? const NotSignedInException();
            }
            await GoogleCalendarService.refreshViewOnlyCalendars(db);
          },
        ),
    ];
    await Future.wait([
      for (final (service, job) in jobs)
        () async {
          try {
            await job();
          } catch (e) {
            // One provider failing must not stop the others; its cached
            // events are kept.
            if (service != null) {
              problems.add(SyncProblem.classify(e, service));
            }
          }
        }(),
    ]);
    syncProvider.finishSync();

    // Fix: guard against widget being disposed after the awaits above
    if (!mounted) return;
    _tasksChanged(); // calendar events changed
    _reportSyncResult(problems);
  }

  /// Tells the user how the launch sync went. A problem gets a snackbar with a
  /// "Fix" button that opens the full explanation; the message never claims
  /// success when a provider failed.
  void _reportSyncResult(List<SyncProblem> problems) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (problems.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text("Calendar synced successfully"),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final first = problems.firstWhere(
      (p) => p.kind != SyncProblemKind.offline,
      orElse: () => problems.first,
    );
    final text = switch (first.kind) {
      SyncProblemKind.offline =>
        "You're offline. Showing saved calendar events.",
      SyncProblemKind.missingPermission =>
        "${first.service.label} needs permission. Tap Fix to allow it.",
      SyncProblemKind.expiredSignIn =>
        "${first.service.label} sign-in expired. Tap Fix to sign in again.",
      _ => "${first.service.label} could not sync. Tap Fix for details.",
    };
    messenger.showSnackBar(
      SnackBar(
        content: Text(text),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: first.kind == SyncProblemKind.offline ? "Retry" : "Fix",
          onPressed: () {
            if (!mounted) return;
            showSyncProblem(context, first, onRetry: importViewOnly);
          },
        ),
      ),
    );
  }
}

/// Asks for a template's name. Owns its text controller, so it is disposed
/// only after the dialog's closing animation.
class _TemplateNameDialog extends StatefulWidget {
  final Task task;
  const _TemplateNameDialog({required this.task});

  @override
  State<_TemplateNameDialog> createState() => _TemplateNameDialogState();
}

class _TemplateNameDialogState extends State<_TemplateNameDialog> {
  late final _controller = TextEditingController(text: widget.task.name);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final steps = widget.task.subtasks.length;
    return AlertDialog(
      title: const Text('Save as template'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            key: const ValueKey('template_name'),
            controller: _controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Template name'),
          ),
          const SizedBox(height: 8),
          Text(
            steps == 0
                ? 'Keeps the name, note, category, priority, reminder and repeat.'
                : 'Keeps the name, note, $steps step${steps == 1 ? '' : 's'}, '
                    'category, priority, reminder and repeat.',
            style: const TextStyle(fontSize: 13),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
