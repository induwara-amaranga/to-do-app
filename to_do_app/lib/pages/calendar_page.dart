import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
//import 'package:googleapis/cloudsearch/v1.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/components/sync_tile.dart';
import 'package:to_do_app/components/task_page_bottom_nav_bar.dart';
import 'package:to_do_app/components/task_tile.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/calendar_event.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/models/types.dart';
import 'package:to_do_app/components/repeat_scope_dialog.dart';
import 'package:to_do_app/services/cordinate_calendars.dart';
import 'package:to_do_app/services/notification_service.dart';
import 'package:to_do_app/sync/recurrence.dart';
import 'package:to_do_app/sync/repeat_series.dart';
import 'package:to_do_app/sync/sync_engine.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/utils/date_time_utils.dart';
import 'package:uuid/uuid.dart';

import 'package:to_do_app/components/calendar_events_header.dart';

const uuid = Uuid();

class CalendarPage extends StatefulWidget {
  final ToDoDataBase db;
  const CalendarPage({super.key, required this.db});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  CalendarFormat calendarFormat = CalendarFormat.month;
  DateTime focusedDay = DateTime.now();
  DateTime firstDay = DateTime.utc(2000, 01, 01);
  DateTime lastDay = DateTime.utc(2100, 12, 31);
  DateTime selectedDay = DateTime.now();
  List<Task> toDoList = [];
  List<Task> tasksForSelectedDay = [];
  List<CalendarEvent> calTasksForSelectedDay = [];
  late final ToDoDataBase db;

  final bool _isStarred = false;

  void checkBoxChanged(bool? value, int index) async {
    if (index < 0 || index >= db.toDoList.length) return;
    final task = db.toDoList[index];
    if (RepeatSeries.isRepeating(task)) {
      // The calendar shows every occurrence on its own day: tick (or untick)
      // the one on the selected day only.
      final day = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
      if (value == true) {
        RepeatSeries.completeOccurrence(task, dayWall: day);
      } else {
        RepeatSeries.uncompleteOccurrence(task, day);
      }
      await db.saveTaskAt(index);
      await _rescheduleReminders(task);
      if (mounted) setState(() => toDoList = db.toDoList);
      SyncEngine.requestSoon();
      return;
    }
    if (value != null) {
      task.completedAt = value ? DateTime.now().toUtc().toString() : "none";
    }
    setState(() => task.completed = !task.completed);
    // A toggle touches exactly one record, so write only that one.
    await db.saveTaskAt(index);
    SyncEngine.requestSoon();
    if (mounted) setState(() => toDoList = db.toDoList);
  }

  Future<void> _rescheduleReminders(Task task) async {
    for (final id in task.notificationIds) {
      await NotificationService.cancelNotification(id);
    }
    task.notificationIds = [];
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

  /// See TaskPage._applyRepeat: the sheet's repeat choice → rule + anchor.
  void _applyRepeat(Task task, Map<String, dynamic> details, {required bool dateChanged}) {
    final rule =
        RRule.tryParse(details['rrule'] as String?) ??
        RRule.fromRepeatType(details['repeatType'] as String?);
    final oldRule = RepeatSeries.ruleOf(task)?.toString();
    if (rule == null) {
      task.rrule = null;
      task.seriesStart = null;
      task.exDates = [];
      task.repeatType = 'none';
      return;
    }
    task.rrule = rule.toString();
    task.repeatType = rule.repeatType;
    if (oldRule != rule.toString() || dateChanged || task.seriesStart == null) {
      final due = RepeatSeries.dueUtc(task);
      task.seriesStart = due == null ? null : RepeatSeries.isoMinute(due);
      task.exDates = [];
    }
  }

  void saveNewTask(Map<String, dynamic> taskDetails) async {
    final selectedRemainderType = taskDetails['remainderType'];
    final selectedRemainderAmount = taskDetails['remainderAmount'];
    String id = uuid.v4();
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
      isStarred: taskDetails['isStarred'],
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
    // Appends one record instead of rewriting every box.
    await db.appendTask(task);
    if (mounted) setState(() {});

    // ⏰ Schedule notification if a reminder is set (this compared the
    // repeat type before, so it rarely ran).
    if (selectedRemainderAmount >= 0 && selectedRemainderType != "none" && mounted) {
      await NotificationService.scheduleInitialRemainderForTask(
        id,
        context,
        {...taskDetails, 'repeatType': RepeatSeries.reminderRepeatType(task)},
        db,
        db.toDoList.indexOf(task),
      );
    }
    toDoList = db.toDoList;
    // Every linked calendar, not just the device one.
    await CordinateCalendars.addUpdateTaskToCalendars(db, task);
  }

  void deleteTask(int index) async {
    if (index < 0 || index >= db.toDoList.length) return;
    final task = db.toDoList[index];
    if (RepeatSeries.isRepeating(task) && !task.completed) {
      final scope = await showRepeatScopeDialog(context, verb: 'Delete');
      if (scope == null || !mounted) return;
      final day = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
      if (scope == RepeatScope.thisOccurrence) {
        RepeatSeries.skipOccurrence(task, dayWall: day);
      } else if (scope == RepeatScope.thisAndFollowing) {
        RepeatSeries.endBefore(task, day);
      }
      if (scope != RepeatScope.all) {
        await db.saveTaskAt(db.toDoList.indexOf(task));
        await _rescheduleReminders(task);
        if (mounted) setState(() => toDoList = db.toDoList);
        SyncEngine.requestSoon();
        return;
      }
    }
    for (int id in task.notificationIds) {
      await NotificationService.cancelNotification(id);
    }
    await db.addToBin([task]); // Recently deleted
    // Deletes one record from the box rather than rewriting every box.
    await db.removeTaskAt(db.toDoList.indexOf(task));
    await CordinateCalendars.deleteTaskFromCalendars(db, task);
    toDoList = db.toDoList;
    if (mounted) setState(() {});
  }

  void editTask(int index, Map<String, dynamic> taskDetails) async {
    String id = uuid.v4();
    setState(() {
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
      _applyRepeat(task, taskDetails, dateChanged: dateChanged);
    });

    for (int id in db.toDoList[index].notificationIds) {
      await NotificationService.cancelNotification(id);
    }

    // ⏰ Schedule notification if remainder is set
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
      // DateTime? dueDate = DateTimeUtilsHelper.parseDate(taskDetails['dueDate']);
      // DateTime? dueTime = DateTimeUtilsHelper.parseTime(taskDetails['dueTime']);
      // DateTime remainderDateTime = NotificationService.remainderDateTime(
      //   dueDate!,
      //   dueTime!,
      //   //taskDetails['dueTime'],
      //   taskDetails['remainderType'],
      //   taskDetails['remainderAmount'],
      // );
      // try {
      //   NotificationService.sheduledTimeNotification(
      //     priority: taskDetails['taskPriority'],
      //     context: context,
      //     id: id.hashCode,
      //     title: "teask remainder" + " ",
      //     body: _taskNameController.text,
      //     year: remainderDateTime.year,
      //     month: remainderDateTime.month,
      //     day: remainderDateTime.day,
      //     hour: remainderDateTime.hour,
      //     minutes: remainderDateTime.minute,
      //     payload: [
      //       id,
      //       taskDetails['taskPriority'],
      //       DateTimeUtilsHelper.combineDateAndTime(dueDate, dueTime),
      //       "teask remainder",
      //       _taskNameController.text,
      //     ],
      //   );
      // } catch (e) {
      // }
    }
    toDoList = db.toDoList;
    // categorizedToDOTasks =
    //     _taskCategoryTabs().map((tab) {
    //       return _buildTasksForTab(tab.text, grouping, sorting, query);
    //     }).toList();
    //hotTasks = getUpcomingTasksWithinHotPeriod(toDoList);
    // An edit rewrites one record in place.
    await db.saveTaskAt(index);
    await CordinateCalendars.addUpdateTaskToCalendars(db, db.toDoList[index]);
    if (mounted) setState(() {});
  }

  List<CalendarEvent> _getCalTasksForDay(DateTime day) {
    // Events that are the app's own tasks are already listed as tasks.
    db.refreshLinkedIds();
    bool show(CalendarEvent e) => db.isForeignEvent(e) && _isCalEventOnDay(e, day);
    return [
      ...db.localCalTasks.where(show),
      ...db.googleCalTasks.where(show),
      ...db.outlookCalTasks.where(show),
    ];
  }

  bool _isOnDay({
    required String? dueDate,
    required String? dueTime,
    required bool completed,
    required String? repeatType,
    required DateTime day,
  }) {
    if (dueDate == null || dueDate == "0000-00-00") return false;

    final DateTime dueLocal = DateTimeUtilsHelper.toLocalUsingTz(
      DateTimeUtilsHelper.combineDateAndTimeFromStrings(
        dueDate,
        dueTime ?? "00:00",
      ),
    );

    final sel = DateTime(day.year, day.month, day.day);
    final due = DateTime(dueLocal.year, dueLocal.month, dueLocal.day);

    // Always show on the exact due date
    if (sel == due) return true;

    // Completed tasks and non-repeating tasks only show on their due date
    if (completed || repeatType == null || repeatType == "none") return false;

    // Repeating incomplete tasks: selected day must be after the due date
    if (sel.isBefore(due)) return false;

    switch (repeatType) {
      case 'daily':
        return true;
      case 'weekly':
        return sel.weekday == due.weekday;
      case 'monthly':
        return sel.day == due.day;
      case 'yearly':
        return sel.month == due.month && sel.day == due.day;
      default:
        return false;
    }
  }

  /// A repeating task appears on every occurrence (computed from its rule,
  /// done or not); anything else only on its due date.
  bool _isTaskOnDay(Task task, DateTime day) =>
      RepeatSeries.isRepeating(task)
          ? RepeatSeries.occursOn(task, day)
          : _isOnDayOneOff(task, day);

  bool _isOnDayOneOff(Task task, DateTime day) => _isOnDay(
    dueDate: task.dueDate,
    dueTime: task.dueTime,
    completed: task.completed,
    repeatType: task.repeatType,
    day: day,
  );

  bool _isCalEventOnDay(CalendarEvent task, DateTime day) => _isOnDay(
    dueDate: task.dueDate,
    dueTime: task.dueTime,
    completed: task.completed,
    repeatType: task.repeatType,
    day: day,
  );

  void _toggleCalendarEvents() {
    setState(() {
      db.settings = db.settings.copyWith(
        calendarEventsCollapsed: !db.settings.calendarEventsCollapsed,
      );
    });
    db.saveSettings();
  }

  // ── Day markers ──────────────────────────────────────────────────────────
  // Local calendar days that have a one-off task/event, rebuilt once per
  // build. Repeating items are checked per visible day instead, since they
  // land on many days. This avoids scanning every task for each of the ~35
  // cells the month grid asks about.
  final Set<DateTime> _dueDays = {};
  final List<({String? date, String? time, String? repeat, bool done})>
  _repeating = [];
  final List<Task> _repeatingTasks = [];

  // The index (and the task-position map) is rebuilt only when the data or
  // the time zone changed. Every setState used to re-scan every task and
  // event with a time-zone conversion each, including a plain day tap.
  int _indexedRevision = -1;

  /// How many times the day index was rebuilt (for tests).
  @visibleForTesting
  int debugIndexBuilds = 0;
  String _indexedZone = '';
  Map<Task, int> _indexOfTask = Map.identity();

  void _indexDays() {
    final zone = tz.local.name;
    if (_indexedRevision == db.dataRevision && _indexedZone == zone) return;
    _indexedRevision = db.dataRevision;
    _indexedZone = zone;
    debugIndexBuilds++;

    _indexOfTask = Map.identity();
    for (int i = 0; i < db.toDoList.length; i++) {
      _indexOfTask[db.toDoList[i]] = i;
    }
    _dueDays.clear();
    _repeating.clear();
    void add(String? date, String? time, String? repeat, bool done) {
      if (date == null || date == "0000-00-00") return;
      final due = DateTimeUtilsHelper.toLocalUsingTz(
        DateTimeUtilsHelper.combineDateAndTimeFromStrings(
          date,
          time ?? "00:00",
        ),
      );
      _dueDays.add(DateTime(due.year, due.month, due.day));
      if (!done && repeat != null && repeat != "none") {
        _repeating.add((date: date, time: time, repeat: repeat, done: done));
      }
    }

    _repeatingTasks.clear();
    for (final t in db.toDoList) {
      if (RepeatSeries.isRepeating(t)) {
        _repeatingTasks.add(t);
      } else {
        add(t.dueDate, t.dueTime, 'none', t.completed);
      }
    }
    db.refreshLinkedIds();
    for (final e in [
      ...db.localCalTasks,
      ...db.googleCalTasks,
      ...db.outlookCalTasks,
    ]) {
      if (!db.isForeignEvent(e)) continue;
      add(e.dueDate, e.dueTime, e.repeatType, e.completed);
    }
  }

  bool _hasItemsOn(DateTime day) {
    if (_dueDays.contains(DateTime(day.year, day.month, day.day))) return true;
    for (final t in _repeatingTasks) {
      if (RepeatSeries.occursOn(t, day)) return true;
    }
    for (final r in _repeating) {
      if (_isOnDay(
        dueDate: r.date,
        dueTime: r.time,
        completed: r.done,
        repeatType: r.repeat,
        day: day,
      )) {
        return true;
      }
    }
    return false;
  }

  /// The selected day's tasks and calendar events. Built lazily: only the
  /// rows on screen are created, however many tasks fall on the day.
  Widget _buildDayList() {
    final rows = <Widget Function()>[
      if (tasksForSelectedDay.isNotEmpty)
        () => Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            context.l10n.navTasks,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: context.appColors.accent,
            ),
          ),
        ),
      for (final task in tasksForSelectedDay) () => _buildTaskRow(task),
      if (calTasksForSelectedDay.isNotEmpty) ...[
        () => CalendarEventsHeader(
          count: calTasksForSelectedDay.length,
          collapsed: db.settings.calendarEventsCollapsed,
          onToggle: _toggleCalendarEvents,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        ),
        () => AnimatedSize(
          duration: const Duration(milliseconds: 200),
          alignment: Alignment.topCenter,
          child:
              db.settings.calendarEventsCollapsed
                  ? const SizedBox(width: double.infinity)
                  : Column(
                    children: [
                      for (final task in calTasksForSelectedDay)
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: SyncTile(task: task, settings: db.settings),
                        ),
                    ],
                  ),
        ),
      ],
    ];
    return ListView.builder(
      itemCount: rows.length,
      itemBuilder: (context, i) => rows[i](),
    );
  }

  Widget _buildTaskRow(Task task) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: TaskTile(
        source: task.source,
        disableCompleted: () {
          setState(() {});
        },
        key: ObjectKey(task),
        initialSubtasks: task.subtasks.map((s) => s.toMap()).toList(),
        index: _indexOfTask[task] ?? toDoList.indexOf(task),
        isStarred: task.isStarred,
        taskName: task.name,
        // On the calendar each occurrence has its own done state.
        taskCompleted:
            RepeatSeries.isRepeating(task)
                ? RepeatSeries.isDoneOn(task, selectedDay)
                : task.completed,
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
        deleteFunction: (context) => deleteTask(toDoList.indexOf(task)),
        onEdit: (index, taskDetails) => editTask(index, taskDetails),
        repeatTypes: repeatTypes,
        priorityTypes: priorityTypes,
        remainderTypes: remainderTypes,
        categoryTypes: widget.db.categories,
        playCompletionTone: db.settings.completionTone,
        playCompletionAnimation: db.settings.completionAnimation,
        settings: db.settings,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    db = widget.db;
    toDoList = widget.db.toDoList;
    // Opening the calendar brings it up to date with the linked calendars.
    SyncEngine.requestSoon(delay: Duration.zero);
    tasksForSelectedDay =
        toDoList.where((task) => _isTaskOnDay(task, selectedDay)).toList();
    calTasksForSelectedDay = _getCalTasksForDay(selectedDay);
  }

  /// The app language for [TableCalendar]'s header, if intl has date data
  /// for it (English otherwise, rather than throwing).
  /// (AppStrings.use already resolved it to one whose date data is loaded.)
  static String _calendarLocale(BuildContext context) =>
      Intl.defaultLocale ?? 'en_US';

  @override
  Widget build(BuildContext context) {
    _indexDays();
    return Scaffold(
      bottomNavigationBar: TaskBottomNavBar(current: 0),
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          context.l10n.navCalendar,
          style: TextStyle(
            fontFamily: 'Manrope',
            fontWeight: FontWeight.w800,
            fontSize: 20,
            color: context.appColors.accent,
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(12),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(20),
                  blurRadius: 5,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: TableCalendar(
              // Month and weekday names follow the app language.
              locale: _calendarLocale(context),
              startingDayOfWeek:
                  DateTimeUtilsHelper.startingDayOfWeekFromSetting(
                    db.settings.firstDayOfWeek,
                  ),
              headerStyle: HeaderStyle(
                titleCentered: true,
                //formatButtonVisible: false,
                titleTextStyle: TextStyle(
                  fontSize: 18,
                  //fontWeight: FontWeight.w600,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                headerPadding: const EdgeInsets.symmetric(vertical: 12),
                formatButtonPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                formatButtonTextStyle: TextStyle(
                  fontSize: 12,
                  color: context.appColors.muted,
                ),
                formatButtonDecoration: BoxDecoration(
                  border: Border.all(color: context.appColors.muted),
                  borderRadius: BorderRadius.circular(12),
                ),
                leftChevronIcon: Icon(
                  Icons.chevron_left,
                  size: 28,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                rightChevronIcon: Icon(
                  Icons.chevron_right,
                  size: 28,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
              ),
              availableCalendarFormats: {
                CalendarFormat.month: context.l10n.screensCalendarMonth,
                CalendarFormat.week: context.l10n.screensCalendarWeek,
              },
              calendarFormat: calendarFormat,
              onFormatChanged: (format) {
                setState(() {
                  calendarFormat = format;
                });
              },
              rowHeight: 46,
              daysOfWeekHeight: 28,
              eventLoader: (day) => _hasItemsOn(day) ? const [1] : const [],
              daysOfWeekStyle: DaysOfWeekStyle(
                weekdayStyle: TextStyle(
                  fontSize: 12,
                  color: context.appColors.muted,
                ),
                weekendStyle: TextStyle(
                  fontSize: 12,
                  color: context.appColors.muted,
                ),
              ),
              calendarStyle: CalendarStyle(
                cellMargin: const EdgeInsets.all(5),
                defaultTextStyle: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                weekendTextStyle: TextStyle(
                  fontSize: 15,
                  color: Theme.of(context).colorScheme.onSurface,
                ),
                outsideTextStyle: TextStyle(
                  fontSize: 15,
                  color: Theme.of(
                    context,
                  ).colorScheme.onSurface.withValues(alpha: 0.5),
                ),
                todayDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiary,
                  shape: BoxShape.circle,
                ),
                todayTextStyle: const TextStyle(
                  fontSize: 15,
                  color: Colors.white,
                ),
                selectedDecoration: BoxDecoration(
                  color: context.appColors.accent,
                  shape: BoxShape.circle,
                ),
                selectedTextStyle: TextStyle(
                  fontSize: 15,
                  color: context.appColors.onAccent,
                ),
                markerDecoration: BoxDecoration(
                  color: context.appColors.accent,
                  shape: BoxShape.circle,
                ),
                markersMaxCount: 1,
                markerSize: 4,
              ),

              focusedDay: focusedDay,
              firstDay: firstDay,
              lastDay: lastDay,
              // Remember the page the user swiped to. Without this the next
              // rebuild would hand the calendar the old focusedDay and snap
              // it back. No setState: the calendar already shows this page.
              onPageChanged: (day) => focusedDay = day,
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  this.selectedDay = selectedDay;
                  this.focusedDay = focusedDay;
                  tasksForSelectedDay =
                      toDoList
                          .where((task) => _isTaskOnDay(task, selectedDay))
                          .toList();
                  calTasksForSelectedDay = _getCalTasksForDay(selectedDay);
                });
              },
              selectedDayPredicate: (day) {
                return isSameDay(selectedDay, day);
              },
            ),
          ),
          SizedBox(height: 20),
          Expanded(child: _buildDayList()),
          //SizedBox(height: 30),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: context.appColors.accent,
        ),
        child: FloatingActionButton(
          heroTag: "Add_Task",
          backgroundColor: context.appColors.accent,
          foregroundColor: context.appColors.onAccent,
          onPressed:
              () => showModalBottomSheet(
                isScrollControlled: true,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                backgroundColor: Colors.transparent,
                context: context,
                builder:
                    (context) => CreateTaskSheet(
                      isStarred: _isStarred,
                      taskName: "",
                      taskNote: "",
                      initialSubtasks: [],
                      buttonText: context.l10n.addTaskButton,

                      onSave: (taskDetails) {
                        // setState(() {
                        //   _selectedDueDate = taskDetails['dueDate'];
                        //   _selectedDueTime = taskDetails['dueTime'];
                        //   _selectedCategory = taskDetails['taskCategory'];
                        //   _selectedPriority = taskDetails['taskPriority'];
                        //   _selectedRepeatType = taskDetails['repeatType'];
                        //   _selectedRemainderAmount =
                        //       taskDetails['remainderAmount'];
                        //   _selectedRemainderType =
                        //       taskDetails['remainderType'];
                        //   _addedSubtasks = taskDetails['subTasks'] ?? [];
                        //   _isStarred = taskDetails['isStarred'];
                        // });
                        saveNewTask(taskDetails);
                      },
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
                      initialRemainderType: db.settings.reminderTypeNormalized,
                      firstDayOfWeek: db.settings.firstDayOfWeek,
                      loadTemplates: () => db.taskTemplates,
                      onDeleteTemplate: db.removeTaskTemplate,
                    ),
              ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
          child: const Icon(Icons.add_rounded),
        ),
      ),
    );
  }
}
