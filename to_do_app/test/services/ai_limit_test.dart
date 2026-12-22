import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart' show QuotaExceeded, ServerException;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/components/split_steps_sheet.dart';
import 'package:to_do_app/l10n/app_localizations.dart';
import 'package:to_do_app/l10n/app_localizations_en.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/services/ai_task_service.dart';
import 'package:to_do_app/services/clipboard_task.dart';

import '../helpers/test_data.dart';

/// What happens when the AI usage limit is reached or the model is busy.
void main() {
  setUpAll(initTestTimeZone);
  final AppLocalizations l = AppLocalizationsEn();

  group('limitKind', () {
    test('usage limit errors', () {
      for (final e in [
        QuotaExceeded('Quota exceeded for quota metric ...'),
        Exception('Error during AI call: RESOURCE_EXHAUSTED'),
        Exception('HTTP 429 Too Many Requests'),
        const AiQuotaException(),
      ]) {
        expect(AiTaskService.limitKind(e), isA<AiQuotaException>(), reason: '$e');
      }
    });

    test('busy model errors', () {
      for (final e in [
        ServerException('The model is overloaded. Please try again later.'),
        Exception('503 Service Unavailable'),
        const AiBusyException(),
      ]) {
        expect(AiTaskService.limitKind(e), isA<AiBusyException>(), reason: '$e');
      }
    });

    test('other errors are neither', () {
      for (final e in [
        Exception('SocketException: Failed host lookup'),
        const AiTimeoutException(),
        const AiNotSetUpException(),
        const FormatException('bad JSON'),
      ]) {
        expect(AiTaskService.limitKind(e), isNull, reason: '$e');
      }
    });
  });

  group('pause after the usage limit', () {
    var now = DateTime(2026, 12, 22, 10);
    setUp(() {
      now = DateTime(2026, 12, 22, 10);
      AiTaskService.clock = () => now;
      AiTaskService.resetPause();
    });
    tearDown(() {
      AiTaskService.clock = DateTime.now;
      AiTaskService.resetPause();
    });

    test('a usage-limit error pauses AI for a few minutes', () {
      expect(
        () => AiTaskService.throwIfLimited(QuotaExceeded('quota'), 'm'),
        throwsA(isA<AiQuotaException>()),
      );
      expect(AiTaskService.isPaused, isTrue);
      now = now.add(AiTaskService.quotaPause - const Duration(seconds: 1));
      expect(AiTaskService.isPaused, isTrue);
      now = now.add(const Duration(seconds: 2));
      expect(AiTaskService.isPaused, isFalse);
    });

    test('a busy model does not pause AI', () {
      expect(
        () => AiTaskService.throwIfLimited(ServerException('overloaded'), 'm'),
        throwsA(isA<AiBusyException>()),
      );
      expect(AiTaskService.isPaused, isFalse);
    });

    test('other errors pass through', () {
      AiTaskService.throwIfLimited(Exception('offline'), 'm');
      expect(AiTaskService.isPaused, isFalse);
    });
  });

  test('messageFor names the reason', () {
    expect(AiTaskService.messageFor(const AiQuotaException(), l), l.aiQuotaReached);
    expect(AiTaskService.messageFor(const AiBusyException(), l), l.aiBusy);
    expect(AiTaskService.messageFor(TimeoutException('x'), l), l.aiTimedOut);
    expect(AiTaskService.messageFor(Exception('offline'), l), l.aiButtonNetworkError);
  });

  group('AI add says why it went without AI', () {
    Future<ClipboardTaskResult> build(Object error) => ClipboardTask.build(
      'Call mum tomorrow',
      settings: const AppSettings(),
      categories: const ['None'],
      generate: ({required goal, required timeframe}) async => throw error,
    );

    test('usage limit', () async {
      final r = await build(const AiQuotaException());
      expect(r.usedAi, isFalse);
      expect(r.doneMessage(l), l.aiAddDoneQuota('Call mum'));
      expect(r.doneMessage(l), contains('usage limit'));
    });

    test('busy', () async {
      final r = await build(ServerException('The model is overloaded.'));
      expect(r.doneMessage(l), l.aiAddDoneBusy('Call mum'));
    });

    test('other failures keep the general message', () async {
      final r = await build(Exception('offline'));
      expect(r.doneMessage(l), l.aiAddDoneWithoutAi('Call mum'));
    });
  });

  testWidgets('Split into steps shows the usage-limit message', (t) async {
    await t.pumpWidget(MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: SplitStepsSheet(
          taskName: 'Plan trip',
          load: () async => throw const AiQuotaException(),
        ),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text(l.aiQuotaReached), findsOneWidget);
  });
}
