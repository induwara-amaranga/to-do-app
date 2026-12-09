import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:to_do_app/components/lock_gate.dart';
import 'package:to_do_app/services/app_lock.dart';
import 'package:to_do_app/themes/light_mode.dart';

void main() {
  late bool enabled;
  late bool pass;
  late int prompts;
  late DateTime now;

  setUp(() {
    enabled = true;
    pass = true;
    prompts = 0;
    now = DateTime(2026, 12, 10, 9);
    AppLock.authenticateOverride = (_) async {
      prompts++;
      return pass;
    };
  });
  tearDown(() => AppLock.authenticateOverride = null);

  Future<void> pump(WidgetTester tester) => tester.pumpWidget(
    MaterialApp(
      theme: lightMode,
      builder:
          (_, child) => LockGate(
            enabled: () => enabled,
            clock: () => now,
            child: child!,
          ),
      home: const Scaffold(body: Text('my tasks')),
    ),
  );

  final lockScreen = find.byKey(const ValueKey('lock_screen'));

  void lifecycle(WidgetTester tester, AppLifecycleState s) =>
      tester.binding.handleAppLifecycleStateChanged(s);

  testWidgets('off: the app opens without a prompt', (tester) async {
    enabled = false;
    await pump(tester);
    await tester.pump();
    expect(lockScreen, findsNothing);
    expect(prompts, 0);
  });

  testWidgets('on: asks at launch and opens after unlocking', (tester) async {
    await pump(tester);
    await tester.pump();
    expect(prompts, 1);
    await tester.pump();
    expect(lockScreen, findsNothing);
  });

  testWidgets('a failed unlock keeps the lock screen; Unlock asks again', (tester) async {
    pass = false;
    await pump(tester);
    await tester.pump();
    expect(lockScreen, findsOneWidget);
    pass = true;
    await tester.tap(find.byKey(const ValueKey('unlock_button')));
    await tester.pump();
    expect(prompts, 2);
    expect(lockScreen, findsNothing);
  });

  testWidgets('locks again only after a minute in the background', (tester) async {
    await pump(tester);
    await tester.pump();
    expect(prompts, 1);

    // A short trip (share sheet, file picker): stays open.
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.paused);
    now = now.add(const Duration(seconds: 20));
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(prompts, 1);

    // Away for two minutes: locked, asks again.
    pass = false;
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.paused);
    now = now.add(const Duration(minutes: 2));
    lifecycle(tester, AppLifecycleState.hidden);
    lifecycle(tester, AppLifecycleState.inactive);
    lifecycle(tester, AppLifecycleState.resumed);
    await tester.pump();
    expect(prompts, 2);
    expect(lockScreen, findsOneWidget);
  });
}
