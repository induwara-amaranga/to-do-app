import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/services/ai_settings.dart';
import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/services/crash_reporting.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiSettings (Remote Config)', () {
    tearDown(AiSettings.reset);

    test('without Remote Config the built-in defaults are used', () {
      final s = AiSettings.current();
      expect(s.enabled, isTrue);
      expect(s.model, AiSettings.defaultModel);
      expect(s.promptTemplate, isEmpty);
    });

    test('an empty model falls back to the default model', () {
      const s = AiSettings(enabled: true, model: '', promptTemplate: '');
      expect(s.sanitized().model, AiSettings.defaultModel);
    });

    test('a --dart-define model override wins', () {
      const s = AiSettings(enabled: true, model: 'remote-model', promptTemplate: '');
      expect(s.sanitized(modelOverride: 'local-model').model, 'local-model');
      expect(s.sanitized().model, 'remote-model');
    });

    test('a remote prompt without {goal} is ignored', () {
      const bad = AiSettings(enabled: true, model: 'm', promptTemplate: 'Make a task');
      const good = AiSettings(enabled: true, model: 'm', promptTemplate: 'Task for {goal}');
      expect(bad.sanitized().promptTemplate, isEmpty);
      expect(good.sanitized().promptTemplate, 'Task for {goal}');
    });

    test('the off switch is kept', () {
      const s = AiSettings(enabled: false, model: 'm', promptTemplate: '');
      expect(s.sanitized().enabled, isFalse);
    });
  });

  group('AiTaskService.buildPrompt', () {
    final now = DateTime(2026, 12, 6, 9, 30);

    test('fills a remote template', () {
      final p = AiTaskService.buildPrompt(
        goal: 'Learn guitar',
        timeframe: 'next month',
        now: now,
        template: 'Goal {goal}; by {timeframe}; now {now}; again {goal}',
      );
      expect(p, 'Goal Learn guitar; by next month; now $now; again Learn guitar');
    });

    test('an empty template uses the built-in prompt', () {
      final p = AiTaskService.buildPrompt(goal: 'Learn guitar', timeframe: 'soon', now: now);
      expect(p, AiTaskService.builtInPrompt(goal: 'Learn guitar', timeframe: 'soon', now: now));
      expect(p, contains('JSON array'));
    });
  });

  group('CrashReporting (Crashlytics)', () {
    setUp(CrashReporting.reset);
    tearDown(CrashReporting.reset);

    test('errors before Firebase is ready are queued, not lost', () async {
      expect(CrashReporting.enabled, isFalse);
      await CrashReporting.report(StateError('early'), StackTrace.current);
      expect(CrashReporting.pendingCount, 1);
    });

    test('the queue is capped so a crash loop cannot grow it forever', () async {
      for (var i = 0; i < 50; i++) {
        await CrashReporting.report(StateError('$i'), null);
      }
      expect(CrashReporting.pendingCount, 20);
    });

    test('installHandlers keeps the previous FlutterError handler', () {
      final saved = FlutterError.onError;
      var called = 0;
      FlutterError.onError = (_) => called++;
      try {
        CrashReporting.installHandlers();
        FlutterError.onError!(FlutterErrorDetails(exception: StateError('x')));
        expect(called, 1);
        expect(CrashReporting.pendingCount, 1);
      } finally {
        FlutterError.onError = saved;
      }
    });
  });
}
