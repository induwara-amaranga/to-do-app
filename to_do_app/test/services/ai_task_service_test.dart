import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/services/ai_breakdown.dart';
import 'package:to_do_app/services/ai_task_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiTaskService.isAppCheckFailure', () {
    test('recognises an App Check token failure on the device', () {
      expect(
        AiTaskService.isAppCheckFailure(Exception(
          '[firebase_app_check/unknown] Error returned from API. code: 403 '
          'body: App attestation failed.',
        )),
        isTrue,
      );
    });

    test('recognises Firebase rejecting a request without App Check', () {
      expect(
        AiTaskService.isAppCheckFailure(
          Exception('Firebase App Check token is invalid.'),
        ),
        isTrue,
      );
    });

    test('other errors are not App Check failures', () {
      expect(
        AiTaskService.isAppCheckFailure(
          Exception('Gemini Developer API is overloaded. Please try again later.'),
        ),
        isFalse,
      );
      expect(AiTaskService.isAppCheckFailure(const FormatException('bad json')), isFalse);
    });
  });

  group('AiTaskService.parseResponse', () {
    test('wraps the JSON array in the old Edge Function shape', () {
      final r = AiTaskService.parseResponse(
        '[{"task_name":"Plan trip","subtasks":[{"name":"Book hotel","done":false}]}]',
      );
      expect(r['success'], isTrue);
      expect((r['tasks'] as List).single['task_name'], 'Plan trip');
    });

    test('tolerates a Markdown fence and a single object', () {
      final r = AiTaskService.parseResponse('```json\n{"task_name":"Gym"}\n```');
      expect((r['tasks'] as List).single['task_name'], 'Gym');
    });

    test('accepts an object that already has a tasks list', () {
      final r = AiTaskService.parseResponse('{"tasks":[{"task_name":"A"},{"task_name":"B"}]}');
      expect((r['tasks'] as List).length, 2);
    });

    test('empty or invalid output is an error', () {
      expect(() => AiTaskService.parseResponse(null), throwsFormatException);
      expect(() => AiTaskService.parseResponse('  '), throwsFormatException);
      expect(() => AiTaskService.parseResponse('not json'), throwsFormatException);
    });

    test('Split into steps reads the parsed answer unchanged', () {
      final r = AiTaskService.parseResponse(
        '[{"task_name":"Move","subtasks":[{"name":"Pack"},{"name":"Call movers"}]}]',
      );
      expect(AiBreakdown.stepsFrom(r), ['Pack', 'Call movers']);
    });
  });

  test('the prompt carries the goal, timeframe and current time', () {
    final p = AiTaskService.buildPrompt(
      goal: 'Learn guitar',
      timeframe: 'next month',
      now: DateTime(2026, 12, 6, 9, 30),
    );
    expect(p, contains('Learn guitar'));
    expect(p, contains('next month'));
    expect(p, contains('2026-12-06 09:30'));
  });

  test('without a Firebase project the call fails with AiNotSetUpException', () async {
    await expectLater(
      AiTaskService.generateTasks(goal: 'x', timeframe: 'today'),
      throwsA(isA<AiNotSetUpException>()),
    );
  });
}
