import 'package:flutter/semantics.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:to_do_app/components/task_page_bottom_nav_bar.dart';
import 'package:to_do_app/components/task_tile.dart';
import 'package:to_do_app/l10n/app_language.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/providers/language_provider.dart';
import 'package:to_do_app/themes/light_mode.dart';

Widget _app(Widget home, {Locale? locale, double textScale = 1}) => MaterialApp(
  theme: lightMode,
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: const [
    AppLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  home: MediaQuery(
    data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
    child: home,
  ),
);

TaskTile _tile({bool completed = false, bool starred = false}) => TaskTile(
  source: 'manual',
  disableCompleted: () {},
  initialSubtasks: const [],
  onEdit: null,
  onChanged: null,
  deleteFunction: null,
  index: 0,
  isStarred: starred,
  taskName: 'Buy milk',
  taskCompleted: completed,
  taskNote: '',
  dueDate: null,
  dueTime: null,
  taskCategory: 'None',
  taskPriority: 'Medium',
  repeatType: 'none',
  remainderAmount: 0,
  remainderType: 'none',
  repeatTypes: const ['none'],
  priorityTypes: const ['Low', 'Medium', 'High'],
  remainderTypes: const ['none'],
  categoryTypes: const ['None'],
  playCompletionTone: false,
  playCompletionAnimation: false,
  settings: const AppSettings(),
);

void main() {
  group('languages', () {
    test('every language has every string', () {
      final en = lookupAppLocalizations(const Locale('en'));
      for (final name in AppLanguage.all) {
        final l = lookupAppLocalizations(AppLanguage.localeOf(name));
        expect(l.addTask, isNotEmpty);
        if (name != AppLanguage.english) {
          expect(l.addTask, isNot(en.addTask), reason: '$name is translated');
        }
        expect(l.widgetLeft('3'), contains('3'));
        expect(l.taskMarkedDone('Gym'), contains('Gym'));
      }
    });

    test('every offered language has a locale and a native name', () {
      expect(AppLanguage.all, [
        'English', 'Sinhala', 'Tamil', 'Spanish', 'Japanese', 'Chinese', 'Hindi',
      ]);
      final codes = AppLanguage.all.map((n) => AppLanguage.localeOf(n).languageCode);
      expect(codes, ['en', 'si', 'ta', 'es', 'ja', 'zh', 'hi']);
      final supported = AppLocalizations.supportedLocales.map((l) => l.languageCode);
      expect(supported, containsAll(codes));
      expect(AppLanguage.all.map(AppLanguage.nativeName).toSet().length, 7);
    });

    test('settings from older versions fall back to English', () {
      expect(AppLanguage.normalize('German'), AppLanguage.english);
      expect(AppLanguage.localeOf('Arabic'), const Locale('en'));
      final saved = <String>[];
      final p = LanguageProvider(initial: 'Arabic', onChanged: saved.add);
      expect(p.locale, const Locale('en'));
      p.set('Tamil');
      expect(p.locale, const Locale('ta'));
      expect(saved, ['Tamil']);
    });

    for (final (locale, calendar) in [
      (const Locale('en'), 'Calendar'),
      (const Locale('si'), 'දින දර්ශනය'),
      (const Locale('ta'), 'நாட்காட்டி'),
      (const Locale('es'), 'Calendario'),
      (const Locale('ja'), 'カレンダー'),
      (const Locale('zh'), '日历'),
      (const Locale('hi'), 'कैलेंडर'),
    ]) {
      testWidgets('bottom bar in ${locale.languageCode}', (t) async {
        await t.pumpWidget(
          _app(
            const Scaffold(bottomNavigationBar: TaskBottomNavBar(current: 1)),
            locale: locale,
          ),
        );
        await t.pumpAndSettle();
        expect(find.text(calendar), findsOneWidget);
      });
    }

    testWidgets('a page shown without localizations falls back to English', (
      t,
    ) async {
      await t.pumpWidget(
        MaterialApp(
          home: Builder(builder: (context) => Text(context.l10n.addTask)),
        ),
      );
      expect(find.text('Add task'), findsOneWidget);
    });

    testWidgets('switching the language rebuilds the app', (t) async {
      final lang = LanguageProvider(initial: 'English', onChanged: (_) {});
      await t.pumpWidget(
        ChangeNotifierProvider.value(
          value: lang,
          child: Builder(
            builder:
                (context) => _app(
                  Builder(builder: (context) => Text(context.l10n.settings)),
                  locale: context.watch<LanguageProvider>().locale,
                ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.text('Settings'), findsOneWidget);
      lang.set('Sinhala');
      await t.pumpAndSettle();
      expect(find.text('සැකසුම්'), findsOneWidget);
    });
  });

  group('accessibility', () {
    testWidgets('a task\'s tick box is read with the task name and state', (
      t,
    ) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_app(Scaffold(body: _tile(starred: true))));
      expect(
        t.getSemantics(find.byType(Checkbox)),
        matchesSemantics(
          label: 'Buy milk, not done',
          hint: 'Mark as done',
          hasCheckedState: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Starred')), findsOneWidget);
      // The task's actions (no ⋮ button) are a long-press on the row.
      final row = find.ancestor(
        of: find.text('Buy milk'),
        matching: find.byType(InkWell),
      );
      expect(
        t.getSemantics(row.first).getSemanticsData().hasAction(
          SemanticsAction.longPress,
        ),
        isTrue,
      );
      handle.dispose();
    });

    testWidgets('a done task says so', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(_app(Scaffold(body: _tile(completed: true))));
      expect(find.bySemanticsLabel(RegExp('Buy milk, done')), findsOneWidget);
      handle.dispose();
    });

    for (final locale in const [Locale('en'), Locale('si'), Locale('ta')]) {
      testWidgets('large text fits (${locale.languageCode})', (t) async {
        t.view.physicalSize = const Size(360 * 3, 740 * 3);
        t.view.devicePixelRatio = 3;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          _app(
            Scaffold(
              body: ListView(
                children: [_tile(starred: true), _tile(completed: true)],
              ),
              bottomNavigationBar: const TaskBottomNavBar(current: 1),
            ),
            locale: locale,
            textScale: 2,
          ),
        );
        await t.pumpAndSettle();
        expect(t.takeException(), isNull, reason: 'no overflow at 200% text');
      });
    }

    testWidgets('meets the tap-target and label guidelines', (t) async {
      final handle = t.ensureSemantics();
      await t.pumpWidget(
        _app(
          Scaffold(
            body: _tile(starred: true),
            bottomNavigationBar: const TaskBottomNavBar(current: 1),
          ),
        ),
      );
      await expectLater(t, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(t, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });
  });
}
