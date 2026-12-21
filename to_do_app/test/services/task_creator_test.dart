import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/models/task.dart';
import 'package:to_do_app/services/task_creator.dart';
import 'package:to_do_app/sync/repeat_series.dart';

import '../helpers/test_data.dart';

void main() {
  setUpAll(() => initTestTimeZone());

  Map<String, dynamic> details({String repeat = 'none', String? rrule}) => {
    'taskName': 'Renew passport',
    'taskNote': 'bring photos',
    'dueDate': '2027-01-15',
    'dueTime': '03:30',
    'taskCategory': 'Personal',
    'taskPriority': 'High',
    'repeatType': repeat,
    'rrule': rrule,
    'remainderAmount': 1,
    'remainderType': 'days',
    'isStarred': 'true',
    'createdAt': '2026-12-22 10:00:00.000Z',
    'subTasks': [
      {'name': 'Get photos', 'completed': false},
    ],
  };

  test('builds the task the sheet details describe', () {
    final t = TaskCreator.fromDetails(details(), id: 'x');
    expect(t.id, 'x');
    expect(t.name, 'Renew passport');
    expect(t.note, 'bring photos');
    expect(t.dueDate, '2027-01-15');
    expect(t.dueTime, '03:30');
    expect(t.category, 'Personal');
    expect(t.priority, 'High');
    expect(t.isStarred, isTrue);
    expect(t.reminderAmount, 1);
    expect(t.reminderType, 'days');
    expect(t.completed, isFalse);
    expect(t.subtasks.single.name, 'Get photos');
    expect(t.rrule, isNull);
    expect(t.repeatType, 'none');
  });

  test('a repeat becomes a series anchored at the due date', () {
    final t = TaskCreator.fromDetails(details(repeat: 'weekly'));
    expect(t.rrule, 'FREQ=WEEKLY');
    expect(t.seriesStart, '2027-01-15T03:30');
    expect(RepeatSeries.isRepeating(t), isTrue);
  });

  test('add saves it and schedules its reminders', () async {
    final tdb = await TestDb.open();
    addTearDown(tdb.dispose);
    final scheduled = <Task>[];
    final t = await TaskCreator.add(
      tdb.db,
      details(),
      scheduleReminders: (task, _) async => scheduled.add(task),
    );
    expect(tdb.db.toDoList, contains(t));
    expect(scheduled, [t]);
    tdb.db.loadData();
    expect(tdb.db.toDoList.single.name, 'Renew passport');
  });
}
