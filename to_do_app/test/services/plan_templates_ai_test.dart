import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/sub_task.dart';
import 'package:to_do_app/models/task_template.dart';
import 'package:to_do_app/services/ai_breakdown.dart';
import 'package:to_do_app/services/daily_plan_service.dart';
import 'package:to_do_app/utils/task_days.dart';

import '../helpers/test_data.dart';

void main() {
  late TestDb tdb;
  setUpAll(() => initTestTimeZone()); // Asia/Colombo, UTC+5:30
  setUp(() async => tdb = await TestDb.open());
  tearDown(() => tdb.dispose());

  // 2 Dec 2026, 10:00 in Colombo.
  final now = DateTime.utc(2026, 12, 2, 4, 30);

  group('task days', () {
    test('a task with a time is on the user\'s day; one without keeps its date', () {
      // 20:00 UTC 1 Dec = 01:30 on 2 Dec in Colombo.
      expect(TaskDays.dueDay(makeTask('a', dueDate: '2026-12-01', dueTime: '20:00')),
          DateTime(2026, 12, 2));
      expect(TaskDays.dueDay(makeTask('b', dueDate: '2026-12-01', dueTime: null)),
          DateTime(2026, 12, 1));
      expect(TaskDays.dueDay(makeTask('c', dueDate: null)), isNull);
      expect(TaskDays.today(nowUtc: now), DateTime(2026, 12, 2));
    });

    test('setDay keeps the local time of day, or just sets the date', () {
      final a = makeTask('a', dueDate: '2026-11-20', dueTime: '20:00'); // 01:30 local
      TaskDays.setDay(a, DateTime(2026, 12, 5));
      expect(TaskDays.dueDay(a), DateTime(2026, 12, 5));
      expect((a.dueDate, a.dueTime), ('2026-12-04', '20:00'));
      final b = makeTask('b', dueDate: null, dueTime: null);
      TaskDays.setDay(b, DateTime(2026, 12, 5));
      expect(b.dueDate, '2026-12-05');
    });
  });

  group('daily plan', () {
    test('sorts open tasks into today, overdue and suggestions', () {
      final tasks = [
        makeTask('today later', dueDate: '2026-12-02', dueTime: '12:00'),
        makeTask('today early', dueDate: '2026-12-02', dueTime: '03:00'),
        makeTask('daily gym', dueDate: '2026-12-02', dueTime: '01:00', repeatType: 'daily'),
        makeTask('late', dueDate: '2026-11-29', dueTime: '05:00'),
        makeTask('done', dueDate: '2026-12-02', completed: true),
        makeTask('soon low', dueDate: '2026-12-03', priority: 'Low'),
        makeTask('soon high', dueDate: '2026-12-05', priority: 'High'),
        makeTask('starred', dueDate: '2026-12-08', priority: 'Low')..isStarred = true,
        makeTask('no date', dueDate: null, priority: 'Low'),
        makeTask('far away', dueDate: '2027-01-30', priority: 'High'),
        makeTask('weekly', dueDate: '2026-12-04', repeatType: 'weekly'),
      ];
      final p = DailyPlanService.build(tasks, nowUtc: now);
      expect(p.today.map((t) => t.name), ['daily gym', 'today early', 'today later']);
      expect(p.overdue.map((t) => t.name), ['late']);
      expect(p.suggested.map((t) => t.name), ['starred', 'soon high', 'soon low', 'no date']);
    });

    test('suggestions are capped', () {
      final tasks = [for (var i = 0; i < 9; i++) makeTask('t$i', dueDate: '2026-12-03')];
      expect(DailyPlanService.build(tasks, nowUtc: now).suggested, hasLength(DailyPlanService.maxSuggested));
    });

    test('do today and move save the task; repeating tasks are not moved', () async {
      final late = makeTask('late', dueDate: '2026-11-29', dueTime: '05:00', id: 'late');
      final undated = makeTask('undated', dueDate: null, dueTime: null, id: 'undated');
      final gym = makeTask('gym', dueDate: '2026-12-02', repeatType: 'daily', id: 'gym');
      for (final t in [late, undated, gym]) {
        await tdb.db.appendTask(t);
      }
      expect(await DailyPlanService.doToday(tdb.db, late, nowUtc: now), isTrue);
      expect(TaskDays.dueDay(late), DateTime(2026, 12, 2));
      expect(await DailyPlanService.moveTo(tdb.db, undated, DateTime(2026, 12, 9)), isTrue);
      expect(undated.dueDate, '2026-12-09');
      expect(await DailyPlanService.moveTo(tdb.db, gym, DateTime(2026, 12, 9)), isFalse);
      expect(gym.dueDate, '2026-12-02');

      tdb.db.loadData();
      expect(tdb.db.toDoList.firstWhere((t) => t.id == 'undated').dueDate, '2026-12-09');
    });
  });

  group('templates', () {
    test('made from a task: everything but the date, steps unticked', () {
      final t = makeTask('Pack for trip', category: 'Personal', priority: 'High',
          reminderAmount: 2, reminderType: 'hours')
        ..note = 'Check weather'
        ..rrule = 'FREQ=WEEKLY;BYDAY=FR'
        ..subtasks = [SubTask(name: 'Passport', completed: true), SubTask(name: 'Charger')];
      final tpl = TaskTemplate.fromTask(t, label: '  Trip  ');
      expect(tpl.label, 'Trip');
      expect(tpl.subtasks, ['Passport', 'Charger']);

      final back = TaskTemplate.fromMap(tpl.toMap())!;
      final d = back.toTaskDetails(dueDate: '2026-12-05', dueTime: '18:29');
      expect(d['taskName'], 'Pack for trip');
      expect(d['taskNote'], 'Check weather');
      expect(d['taskCategory'], 'Personal');
      expect(d['taskPriority'], 'High');
      expect(d['remainderAmount'], 2);
      expect(d['remainderType'], 'hours');
      expect(d['rrule'], 'FREQ=WEEKLY;BYDAY=FR');
      expect(d['dueDate'], '2026-12-05');
      final subs = d['subTasks'] as List<Map<String, dynamic>>;
      expect(subs.map((s) => s['name']), ['Passport', 'Charger']);
      expect(subs.every((s) => s['completed'] == false), isTrue);
      expect(SubTask.fromMap(subs.first).name, 'Passport');
    });

    test('an empty label falls back to the task name', () {
      expect(TaskTemplate.fromTask(makeTask('Weekly review'), label: ' ').label, 'Weekly review');
    });

    test('are stored newest first and can be removed', () {
      expect(tdb.db.taskTemplates, isEmpty);
      final a = TaskTemplate.fromTask(makeTask('A'));
      final b = TaskTemplate.fromTask(makeTask('B'));
      tdb.db.addTaskTemplate(a);
      tdb.db.addTaskTemplate(b);
      expect(tdb.db.taskTemplates.map((t) => t.label), ['B', 'A']);
      tdb.db.removeTaskTemplate(b.id);
      tdb.db.loadData();
      expect(tdb.db.taskTemplates.map((t) => t.label), ['A']);
    });
  });

  group('AI breakdown', () {
    test('reads the steps from the backend answer', () {
      final steps = AiBreakdown.stepsFrom({
        'success': true,
        'tasks': [
          {
            'task_name': 'Clean the house',
            'subtasks': [
              {'name': 'Vacuum', 'done': false},
              {'name': '  Mop floors '},
              {'name': ''},
              {'name': 'vacuum'},
              'Take out trash',
            ],
          },
        ],
      }, existing: ['Take out trash']);
      expect(steps, ['Vacuum', 'Mop floors']);
    });

    test('several tasks without subtasks become the steps', () {
      expect(
        AiBreakdown.stepsFrom({
          'tasks': [
            {'task_name': 'Book flights'},
            {'task_name': 'Book hotel'},
          ],
        }),
        ['Book flights', 'Book hotel'],
      );
      expect(AiBreakdown.stepsFrom({'error': 'x'}), isEmpty);
    });

    test('asks the backend about this task', () async {
      String? asked;
      final t = makeTask('Plan party', dueDate: '2026-12-20')..note = 'for 20 people';
      final steps = await AiBreakdown.suggestSteps(t, generate: ({required goal, required timeframe}) async {
        asked = goal;
        return {
          'tasks': [
            {'subtasks': [{'name': 'Invite guests'}, {'name': 'Order food'}]},
          ],
        };
      });
      expect(asked, contains('Plan party'));
      expect(asked, contains('for 20 people'));
      expect(steps, ['Invite guests', 'Order food']);
    });
  });
}
