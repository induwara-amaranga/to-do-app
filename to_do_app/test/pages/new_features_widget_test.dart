import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/grouping_mode.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/models/types.dart';
import 'package:to_do_app/pages/sync_status_page.dart';
import 'package:to_do_app/pages/task_page.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';
import 'package:to_do_app/providers/data_provider.dart';
import 'package:to_do_app/providers/grouping_provider.dart';
import 'package:to_do_app/providers/searching_provider.dart';
import 'package:to_do_app/providers/sorting_provider.dart';
import 'package:to_do_app/providers/view_provider.dart';
import 'package:to_do_app/sync/sync_models.dart';
import 'package:to_do_app/themes/light_mode.dart';

import '../helpers/test_data.dart';

/// Task writes and sync status only touch memory (no Hive in widget tests).
class _MemDb extends ToDoDataBase {
  Map<String, SyncStatus> statuses = {};
  List<SyncConflict> conflicts = [];
  bool bg = true;

  @override
  Future<void> saveTaskAt(int index) async {}
  @override
  Future<void> saveTasksAt(Iterable<int> indexes) async {
    for (final i in indexes) {
      toDoList[i].updatedAt = DateTime.now().toUtc().toIso8601String();
    }
  }

  @override
  Future<void> appendTask(Task task) async => toDoList.add(task);
  @override
  Map<String, SyncStatus> get syncStatuses => statuses;
  @override
  List<SyncConflict> get syncConflicts => conflicts;
  @override
  void clearSyncConflicts() => conflicts = [];
  @override
  bool get backgroundSync => bg;
  @override
  set backgroundSync(bool on) => bg = on;
}

_MemDb _memDb(List<Task> tasks) => _MemDb()
  ..createInitialData()
  ..toDoList = tasks
  ..settings = const AppSettings(completionTone: false, completionAnimation: false);

void phoneScreen(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.5;
  addTearDown(t.view.reset);
}

Future<void> pumpTaskPage(WidgetTester t, ToDoDataBase db) async {
  phoneScreen(t);
  await t.pumpWidget(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => GroupingProvider()..setMode(GroupingMode.Default)),
        ChangeNotifierProvider(create: (_) => SortingProvider()),
        ChangeNotifierProvider(create: (_) => SearchingProvider()),
        ChangeNotifierProvider(create: (_) => CalendarSyncProvider()),
        ChangeNotifierProvider(create: (_) => ViewProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider(db)),
      ],
      child: MaterialApp(
        theme: lightMode,
        home: TaskPage(db: db, updateMissedTasks: false, filePath: null),
      ),
    ),
  );
  await t.pumpAndSettle();
}

void main() {
  setUpAll(() => initTestTimeZone());

  group('move overdue to today', () {
    testWidgets('the overdue group offers it, moves the tasks, and Undo puts them back', (t) async {
      final late = makeTask('Pay bill', dueDate: localDay(-3), dueTime: '06:00', id: 'late');
      final soon = makeTask('Later', dueDate: localDay(3), dueTime: '06:00', id: 'soon');
      final db = _memDb([late, soon]);
      await pumpTaskPage(t, db);

      expect(find.text('Move to today'), findsOneWidget);
      await t.tap(find.text('Move to today'));
      await t.pumpAndSettle();

      expect(late.dueDate, isNot(localDay(-3)));
      expect(late.dueTime, '06:00', reason: 'same time of day (UTC +5:30 keeps the date)');
      expect(soon.dueDate, localDay(3));
      expect(find.text('Moved 1 task to today'), findsOneWidget);
      expect(find.text('Move to today'), findsNothing);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(late.dueDate, localDay(-3));
    });

    testWidgets('no button when nothing is overdue', (t) async {
      await pumpTaskPage(t, _memDb([makeTask('Later', dueDate: localDay(3))]));
      expect(find.byKey(const ValueKey('move_overdue_to_today')), findsNothing);
    });
  });

  group('quick add', () {
    Future<List<Map<String, dynamic>>> pumpSheet(WidgetTester t, {String button = 'Add Task'}) async {
      final saved = <Map<String, dynamic>>[];
      phoneScreen(t);
      await t.pumpWidget(MaterialApp(
        theme: lightMode,
        home: Scaffold(
          body: CreateTaskSheet(
            key: ValueKey(button),
            isStarred: false,
            taskName: '',
            taskNote: '',
            initialSubtasks: const [],
            buttonText: button,
            onSave: saved.add,
            repeatTypes: repeatTypes,
            priorityTypes: priorityTypes,
            remainderTypes: remainderTypes,
            categoryTypes: const ['None'],
            initialRepeatType: 'none',
          ),
        ),
      ));
      await t.pumpAndSettle();
      return saved;
    }

    testWidgets('typing a sentence offers the fields, Apply fills them in', (t) async {
      final saved = await pumpSheet(t);
      await t.enterText(find.byType(TextField).first, 'Gym every Mon and Wed 7pm');
      await t.pump();
      expect(find.byKey(const ValueKey('quick_add_apply')), findsOneWidget);
      expect(find.textContaining('Weekly on Mon, Wed'), findsOneWidget);

      await t.tap(find.text('Apply'));
      await t.pumpAndSettle();
      expect(find.byKey(const ValueKey('quick_add_apply')), findsNothing);
      expect(find.widgetWithText(TextField, 'Gym'), findsOneWidget);

      await t.tap(find.text('Add Task'));
      await t.pumpAndSettle();
      final d = saved.single;
      expect(d['taskName'], 'Gym');
      expect(d['rrule'], 'FREQ=WEEKLY;BYDAY=MO,WE');
      expect(d['dueTime'], '13:30', reason: '19:00 in Colombo, stored in UTC');
    });

    testWidgets('a simple repeat picks the plain option, not a custom rule', (t) async {
      final saved = await pumpSheet(t);
      await t.enterText(find.byType(TextField).first, 'Water plants daily');
      await t.pump();
      await t.tap(find.text('Apply'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add Task'));
      await t.pumpAndSettle();
      expect(saved.single['repeatType'], 'daily');
      expect(saved.single['rrule'], isNull);
    });

    testWidgets('plain text offers nothing, and editing a task never does', (t) async {
      await pumpSheet(t);
      await t.enterText(find.byType(TextField).first, 'Buy milk');
      await t.pump();
      expect(find.byKey(const ValueKey('quick_add_apply')), findsNothing);

      await pumpSheet(t, button: 'Save');
      await t.enterText(find.byType(TextField).first, 'Gym tomorrow 7pm');
      await t.pump();
      expect(find.byKey(const ValueKey('quick_add_apply')), findsNothing);
    });
  });

  group('sync status screen', () {
    Future<_MemDb> pumpStatus(WidgetTester t) async {
      final db = _memDb([])
        ..syncToCalendars = {'google': 'g', 'outlook': 'none', 'local': 'l'}
        ..oneWayCalendars = [
          const OneWayCalendar(remote: 'google', calendarId: 'fam', name: 'Family',
              direction: OneWayDirection.up),
        ];
      final now = DateTime.now().toUtc();
      db.statuses = {
        'google': SyncStatus('google', lastOkAt: now.subtract(const Duration(minutes: 5))),
        'local': SyncStatus('local',
            lastOkAt: now.subtract(const Duration(hours: 3)),
            lastErrorAt: now,
            errorKind: 'offline'),
      };
      db.conflicts = [SyncConflict(now, 'Report: title')];
      phoneScreen(t);
      await t.pumpWidget(ChangeNotifierProvider(
        create: (_) => CalendarSyncProvider(),
        child: MaterialApp(theme: lightMode, home: SyncStatusPage(db: db)),
      ));
      await t.pumpAndSettle();
      return db;
    }

    testWidgets('lists each calendar with its last sync and problems', (t) async {
      await pumpStatus(t);
      expect(find.text('Device calendar'), findsOneWidget);
      expect(find.text('Google Calendar'), findsOneWidget);
      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Outlook Calendar'), findsNothing, reason: 'not synced');
      expect(find.text('Last successful sync: 5 min ago'), findsOneWidget);
      expect(find.text('Last successful sync: never'), findsOneWidget); // Family
      expect(find.textContaining('No internet connection'), findsOneWidget);
      expect(find.text('Fix'), findsOneWidget);
      expect(find.text('Sync now'), findsOneWidget);
    });

    testWidgets('shows conflicts and clears them', (t) async {
      final db = await pumpStatus(t);
      await t.scrollUntilVisible(find.text('Report: title'), 100);
      expect(find.text('Report: title'), findsOneWidget);
      await t.tap(find.text('Clear'));
      await t.pumpAndSettle();
      expect(db.conflicts, isEmpty);
      expect(find.text('No conflicts.'), findsOneWidget);
    });

    testWidgets('the background sync switch saves the setting', (t) async {
      final db = await pumpStatus(t);
      final toggle = find.byKey(const ValueKey('background_sync_toggle'));
      await t.ensureVisible(toggle);
      await t.pumpAndSettle();
      await t.tap(find.descendant(of: toggle, matching: find.byType(Switch)));
      await t.pumpAndSettle();
      expect(db.bg, isFalse);
    });
  });
}
