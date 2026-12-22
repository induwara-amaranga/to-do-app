import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/components/split_steps_sheet.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/grouping_mode.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/models/task_template.dart';
import 'package:to_do_app/models/types.dart';
import 'package:to_do_app/pages/daily_plan_page.dart';
import 'package:to_do_app/pages/task_page.dart';
import 'package:to_do_app/providers/auth_provider.dart';
import 'package:to_do_app/providers/calendar_sync_provider.dart';
import 'package:to_do_app/providers/data_provider.dart';
import 'package:to_do_app/providers/grouping_provider.dart';
import 'package:to_do_app/providers/searching_provider.dart';
import 'package:to_do_app/providers/sorting_provider.dart';
import 'package:to_do_app/providers/view_provider.dart';
import 'package:to_do_app/themes/light_mode.dart';
import 'package:to_do_app/utils/task_days.dart';

import '../helpers/test_data.dart';

/// Task writes and templates only touch memory (no Hive in widget tests).
class _MemDb extends ToDoDataBase {
  List<TaskTemplate> templates = [];

  @override
  Future<void> saveTaskAt(int index) async {}
  @override
  Future<void> saveTasksAt(Iterable<int> indexes) async {}
  @override
  Future<void> appendTask(Task task) async => toDoList.add(task);
  @override
  List<TaskTemplate> get taskTemplates => templates;
  @override
  void addTaskTemplate(TaskTemplate t) => templates = [t, ...templates];
  @override
  void removeTaskTemplate(String id) => templates = templates.where((t) => t.id != id).toList();
}

_MemDb _db(List<Task> tasks) => _MemDb()
  ..createInitialData()
  ..toDoList = tasks
  ..settings = const AppSettings(completionTone: false, completionAnimation: false);

void _phone(WidgetTester t) {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.5;
  addTearDown(t.view.reset);
}

/// A local day as the stored date for a 06:00 UTC task (11:30 in Colombo,
/// so the stored and local dates agree).
String _day(int fromToday) {
  final d = TaskDays.today().add(Duration(days: fromToday));
  return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
}

void main() {
  setUpAll(() => initTestTimeZone());

  group('daily plan screen', () {
    Future<List<Task>> pumpPlan(WidgetTester t, List<Task> tasks) async {
      _phone(t);
      final completed = <Task>[];
      await t.pumpWidget(MaterialApp(
        theme: lightMode,
        home: DailyPlanPage(
          db: _db(tasks),
          onComplete: (task) async {
            task.completed = true;
            completed.add(task);
          },
        ),
      ));
      await t.pumpAndSettle();
      return completed;
    }

    testWidgets('shows today, overdue and suggestions', (t) async {
      await pumpPlan(t, [
        makeTask('Standup', dueDate: _day(0), dueTime: '06:00'),
        makeTask('Pay bill', dueDate: _day(-2), dueTime: '06:00'),
        makeTask('Read book', dueDate: null, dueTime: null),
      ]);
      expect(find.text('Today'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Suggested'), findsOneWidget);
      expect(find.text('Standup'), findsOneWidget);
      expect(find.text('Pay bill'), findsOneWidget);
      expect(find.text('Read book'), findsOneWidget);
    });

    testWidgets('do today moves a task into today', (t) async {
      final bill = makeTask('Pay bill', dueDate: _day(-2), dueTime: '06:00', id: 'bill');
      await pumpPlan(t, [bill]);
      await t.tap(find.descendant(of: find.byKey(const ValueKey('overdue_bill')), matching: find.text('Do today')));
      await t.pumpAndSettle();
      expect(TaskDays.dueDay(bill), TaskDays.today());
      expect(find.byKey(const ValueKey('today_bill')), findsOneWidget);
      expect(find.text('Overdue'), findsNothing);
    });

    testWidgets('all overdue to today in one tap', (t) async {
      final a = makeTask('A', dueDate: _day(-1), dueTime: '06:00');
      final b = makeTask('B', dueDate: _day(-5), dueTime: '06:00');
      await pumpPlan(t, [a, b]);
      await t.tap(find.byKey(const ValueKey('plan_move_all_overdue')));
      await t.pumpAndSettle();
      expect([TaskDays.dueDay(a), TaskDays.dueDay(b)], [TaskDays.today(), TaskDays.today()]);
      expect(find.text('Moved 2 tasks to today'), findsOneWidget);
    });

    testWidgets('move offers tomorrow', (t) async {
      final s = makeTask('Standup', dueDate: _day(0), dueTime: '06:00', id: 's');
      await pumpPlan(t, [s]);
      await t.tap(find.descendant(of: find.byKey(const ValueKey('today_s')), matching: find.byTooltip('Move')));
      await t.pumpAndSettle();
      await t.tap(find.text('Tomorrow'));
      await t.pumpAndSettle();
      expect(TaskDays.dueDay(s), TaskDays.today().add(const Duration(days: 1)));
      expect(find.byKey(const ValueKey('today_s')), findsNothing);
    });

    testWidgets('ticking a task completes it', (t) async {
      final s = makeTask('Standup', dueDate: _day(0), dueTime: '06:00', id: 's');
      final done = await pumpPlan(t, [s]);
      await t.tap(find.descendant(of: find.byKey(const ValueKey('today_s')), matching: find.byType(Checkbox)));
      await t.pumpAndSettle();
      expect(done, [s]);
      expect(find.text('Nothing planned. Enjoy your day!'), findsOneWidget);
    });
  });

  group('split into steps sheet', () {
    Future<List<String>?> open(WidgetTester t, Future<List<String>> Function() load) async {
      List<String>? result;
      var closed = false;
      _phone(t);
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await showSplitStepsSheet(ctx, taskName: 'Clean house', load: load);
                  closed = true;
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      addTearDown(() => expect(closed || result == null, isTrue));
      return result;
    }

    testWidgets('all suggestions start ticked; the kept ones are returned', (t) async {
      List<String>? kept;
      _phone(t);
      await t.pumpWidget(MaterialApp(
        home: Builder(
          builder: (ctx) => Scaffold(
            body: ElevatedButton(
              onPressed: () async => kept = await showSplitStepsSheet(
                ctx,
                taskName: 'Clean house',
                load: () async => ['Vacuum', 'Mop', 'Dust'],
              ),
              child: const Text('open'),
            ),
          ),
        ),
      ));
      await t.tap(find.text('open'));
      await t.pumpAndSettle();
      expect(find.text('Add 3 steps'), findsOneWidget);
      await t.tap(find.text('Mop'));
      await t.pump();
      expect(find.text('Add 2 steps'), findsOneWidget);
      await t.tap(find.byKey(const ValueKey('add_steps')));
      await t.pumpAndSettle();
      expect(kept, ['Vacuum', 'Dust']);
    });

    testWidgets('an error offers to try again', (t) async {
      var calls = 0;
      await open(t, () async {
        calls++;
        if (calls == 1) throw Exception('offline');
        return ['Vacuum'];
      });
      expect(find.textContaining("Could not get suggestions"), findsOneWidget);
      await t.tap(find.text('Try again'));
      await t.pumpAndSettle();
      expect(find.text('Vacuum'), findsOneWidget);
      expect(find.text('Add 1 step'), findsOneWidget);
    });
  });

  group('templates', () {
    testWidgets('From template fills the new task sheet', (t) async {
      _phone(t);
      final saved = <Map<String, dynamic>>[];
      final tpl = TaskTemplate.fromTask(
        makeTask('Weekly review', category: 'None', priority: 'High')
          ..note = 'Look back'
          ..subtasks = [SubTask(name: 'Inbox zero'), SubTask(name: 'Plan week')],
      );
      await t.pumpWidget(MaterialApp(
        theme: lightMode,
        home: Scaffold(
          body: CreateTaskSheet(
            isStarred: false,
            taskName: '',
            taskNote: '',
            initialSubtasks: const [],
            buttonText: 'Add Task',
            onSave: saved.add,
            repeatTypes: repeatTypes,
            priorityTypes: priorityTypes,
            remainderTypes: remainderTypes,
            categoryTypes: const ['None'],
            initialRepeatType: 'none',
            loadTemplates: () => [tpl],
          ),
        ),
      ));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('from_template')));
      await t.pumpAndSettle();
      await t.tap(find.text('Weekly review'));
      await t.pumpAndSettle();
      await t.tap(find.text('Add Task'));
      await t.pumpAndSettle();
      final d = saved.single;
      expect(d['taskName'], 'Weekly review');
      expect(d['taskNote'], 'Look back');
      expect(d['taskPriority'], 'High');
      expect((d['subTasks'] as List).map((s) => s['name']), ['Inbox zero', 'Plan week']);
    });

    testWidgets('with no templates the button explains how to save one', (t) async {
      _phone(t);
      await t.pumpWidget(MaterialApp(
        home: Scaffold(
          body: CreateTaskSheet(
            isStarred: false,
            taskName: '',
            taskNote: '',
            initialSubtasks: const [],
            buttonText: 'Add Task',
            repeatTypes: repeatTypes,
            priorityTypes: priorityTypes,
            remainderTypes: remainderTypes,
            categoryTypes: const ['None'],
            onSave: (_) {},
            loadTemplates: () => [],
          ),
        ),
      ));
      await t.pumpAndSettle();
      await t.tap(find.byKey(const ValueKey('from_template')));
      await t.pumpAndSettle();
      expect(find.textContaining('Long-press a task'), findsOneWidget);
    });

    testWidgets('a task is saved as a template from its menu', (t) async {
      _phone(t);
      final task = makeTask('Pack bag', dueDate: _day(0), dueTime: '06:00')
        ..subtasks = [SubTask(name: 'Socks')];
      final db = _db([task]);
      await t.pumpWidget(MultiProvider(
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
      ));
      await t.pumpAndSettle();
      // Long-pressing a task opens its actions (there is no ⋮ button).
      await t.longPress(find.text('Pack bag').first);
      await t.pumpAndSettle();
      expect(find.text('Split into steps'), findsOneWidget);
      await t.tap(find.text('Save as template'));
      await t.pumpAndSettle();
      await t.enterText(find.byKey(const ValueKey('template_name')), 'Trip');
      await t.tap(find.text('Save'));
      await t.pumpAndSettle();
      expect(db.templates.single.label, 'Trip');
      expect(db.templates.single.subtasks, ['Socks']);
    });
  });
}
