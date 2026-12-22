import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/components/create_task_sheet.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/types.dart';
import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/services/clipboard_task.dart';
import 'package:to_do_app/services/widget_service.dart';
import 'package:to_do_app/themes/light_mode.dart';

import '../helpers/test_data.dart';

void main() {
  setUpAll(initTestTimeZone);

  // A Monday morning in Colombo (UTC+5:30), the test time zone.
  final now = DateTime(2026, 12, 21, 9, 0);
  const settings = AppSettings();
  const categories = ['None', 'Work', 'Personal'];

  Future<Map<String, dynamic>> Function({
    required String goal,
    required String timeframe,
  })
  answering(Map<String, dynamic> task) =>
      ({required goal, required timeframe}) async => {
        'success': true,
        'tasks': [task],
      };

  group('with AI', () {
    test(
      'uses what the AI read, stored like the task sheet stores it',
      () async {
        final r = await ClipboardTask.build(
          'Dentist appointment tomorrow at 3pm, bring the insurance card',
          settings: settings,
          categories: categories,
          now: now,
          generate: answering({
            'task_name': 'Dentist appointment',
            'task_note': 'Bring the insurance card',
            'due_date': '2026-12-22',
            'due_time': '15:00',
            'category': 'Personal',
            'priority': 'High',
            'repeat_type': 'none',
            'reminder_amount': 30,
            'reminder_type': 'minutes',
            'is_starred': false,
            'subtasks': [
              {'name': 'Find insurance card', 'done': false},
            ],
          }),
        );
        expect(r.usedAi, isTrue);
        final d = r.details;
        expect(d['taskName'], 'Dentist appointment');
        expect(d['taskNote'], 'Bring the insurance card');
        expect(d['dueDate'], '2026-12-22');
        expect(d['dueTime'], '09:30', reason: '15:00 in Colombo, in UTC');
        expect(d['taskCategory'], 'Personal');
        expect(d['taskPriority'], 'High');
        expect(d['repeatType'], 'none');
        expect(d['remainderAmount'], 30);
        expect(d['remainderType'], 'minutes');
        expect(d['subTasks'], [
          {'name': 'Find insurance card', 'completed': false},
        ]);
      },
    );

    test('values the app does not know fall back to defaults', () async {
      final r = await ClipboardTask.build(
        'something',
        settings: settings,
        categories: categories,
        now: now,
        generate: answering({
          'task_name': '',
          'due_date': 'soon',
          'category': 'Groceries',
          'priority': 'Urgent',
          'repeat_type': 'fortnightly',
          'reminder_type': 'eons',
        }),
      );
      final d = r.details;
      expect(
        d['taskName'],
        'something',
        reason: 'empty title: the copied text',
      );
      expect(d['dueDate'], '2026-12-21', reason: 'today 23:59 local, in UTC');
      expect(d['dueTime'], '18:29');
      expect(d['taskCategory'], 'None');
      expect(d['taskPriority'], 'Low');
      expect(d['repeatType'], 'none');
      expect(d['remainderType'], settings.reminderTypeNormalized);
    });
  });

  group('task type', () {
    test('the prompt asks for the type and type-styled titles', () async {
      String? asked;
      await ClipboardTask.build(
        'Kasun birthday on Friday',
        settings: settings,
        categories: categories,
        now: now,
        generate: ({required goal, required timeframe}) async {
          asked = goal;
          return {
            'success': true,
            'tasks': [
              {'task_name': "Kasun's birthday", 'task_type': 'birthday'},
            ],
          };
        },
      );
      for (final type in AiTaskService.taskTypes) {
        expect(asked, contains('- $type:'));
      }
      expect(asked, contains('Kasun birthday on Friday'));
    });

    test('keeps the type and files it under the matching category', () async {
      final r = await ClipboardTask.build(
        'Trip to Ella next weekend',
        settings: settings,
        categories: categories,
        now: now,
        generate: answering({
          'task_name': 'Trip to Ella',
          'task_type': 'trip',
          'category': 'Travel', // not one of the user's categories
        }),
      );
      expect(r.taskType, 'trip');
      expect(r.details['taskName'], 'Trip to Ella');
      expect(r.details['taskCategory'], 'Personal');
    });

    test('an unknown type is dropped', () async {
      final r = await ClipboardTask.build(
        'Something',
        settings: settings,
        categories: categories,
        now: now,
        generate: answering({'task_name': 'Something', 'task_type': 'chore'}),
      );
      expect(r.taskType, isNull);
      expect(r.details['taskCategory'], settings.defaultCategory);
    });
  });

  group('without AI', () {
    test(
      'AI not set up: the local parser reads date, time and repeat',
      () async {
        final r = await ClipboardTask.build(
          'Gym every Mon and Wed 7pm',
          settings: settings,
          categories: categories,
          now: now,
          generate:
              ({required goal, required timeframe}) =>
                  throw const AiNotSetUpException(),
        );
        expect(r.usedAi, isFalse);
        expect(r.aiError, isA<AiNotSetUpException>());
        expect(r.details['taskName'], 'Gym');
        expect(r.details['rrule'], 'FREQ=WEEKLY;BYDAY=MO,WE');
        expect(r.details['dueTime'], '13:30', reason: '19:00 in Colombo');
      },
    );

    test('a bad AI answer also falls back', () async {
      final r = await ClipboardTask.build(
        'Call mum tomorrow',
        settings: settings,
        categories: categories,
        now: now,
        generate:
            ({required goal, required timeframe}) async => {
              'success': true,
              'tasks': [],
            },
      );
      expect(r.usedAi, isFalse);
      expect(r.details['taskName'], 'Call mum');
      expect(r.details['dueDate'], '2026-12-22');
    });

    test('a long copied text keeps its first line as the title', () {
      final d = ClipboardTask.fromText(
        'Renew passport\nForms are on the embassy site.\nBring two photos.',
        settings: settings,
        now: now,
      );
      expect(d['taskName'], 'Renew passport');
      expect(d['taskNote'], contains('Bring two photos.'));
      expect(d['repeatType'], 'none');
    });

    test('copied text is trimmed and capped', () {
      expect(ClipboardTask.clean('  hi \n'), 'hi');
      expect(ClipboardTask.clean('x' * 5000).length, ClipboardTask.maxLength);
    });
  });

  test('todoapp://aiadd is the AI add widget', () {
    expect(AppLink.parse(Uri.parse('todoapp://aiadd')), isA<AiAddLink>());
  });

  test('a declined notification prompt is remembered', () {
    final db = ToDoDataBase();
    expect(db.notificationPromptDeclined, isFalse);
    db.notificationPromptDeclined = true;
    expect(db.notificationPromptDeclined, isTrue);
  });

  testWidgets('a new task from the sheet does not repeat by default', (
    t,
  ) async {
    t.view.physicalSize = const Size(1080, 2400);
    t.view.devicePixelRatio = 2.5;
    addTearDown(t.view.reset);
    final saved = <Map<String, dynamic>>[];
    await t.pumpWidget(
      MaterialApp(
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
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
    await t.enterText(find.byType(TextField).first, 'Buy bread');
    await t.tap(find.text('Add Task'));
    await t.pumpAndSettle();
    expect(saved.single['repeatType'], 'none');
    expect(saved.single['rrule'], isNull);
  });
}
