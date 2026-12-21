import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/app_localizations.dart';
import 'package:to_do_app/models/sticky_note.dart';
import 'package:to_do_app/pages/sticky_notes_page.dart';
import 'package:to_do_app/services/widget_service.dart';
import 'package:to_do_app/themes/light_mode.dart';

import '../helpers/test_data.dart';
import 'task_page_test.dart' show newDb, pumpTaskPage;

StickyNote _note(String text, {bool pinned = false}) =>
    StickyNote.blank().copyWith(text: text, pinned: pinned);

Future<void> _pumpNotes(
  WidgetTester t,
  ToDoDataBase db, {
  bool createNew = false,
  String? initialNoteId,
}) async {
  t.view.physicalSize = const Size(1080, 2400);
  t.view.devicePixelRatio = 2.75;
  addTearDown(t.view.reset);
  await t.pumpWidget(
    MaterialApp(
      theme: lightMode,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Builder(
        builder:
            (context) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed:
                      () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (_) => StickyNotesPage(
                                db: db,
                                createNew: createNew,
                                initialNoteId: initialNoteId,
                              ),
                        ),
                      ),
                  child: const Text('open'),
                ),
              ),
            ),
      ),
    ),
  );
  await t.tap(find.text('open'));
  await t.pumpAndSettle();
}

Future<void> _leave(WidgetTester t) async {
  await t.pageBack();
  await t.pumpAndSettle();
}

void main() {
  setUpAll(initTestTimeZone);

  group('StickyNote', () {
    test('round-trips through a map', () {
      final n = _note('Milk\nEggs', pinned: true);
      final back = StickyNote.fromMap(n.toMap())!;
      expect(back.id, n.id);
      expect(back.text, 'Milk\nEggs');
      expect(back.pinned, isTrue);
      expect(back.title, 'Milk');
    });

    test('ignores entries that are not notes', () {
      expect(StickyNote.fromMap('x'), isNull);
      expect(StickyNote.fromMap({'text': 'no id'}), isNull);
    });
  });

  group('database', () {
    test('notes are kept newest first, updated in place, and undoable', () {
      final db = newDb();
      final a = _note('a'), b = _note('b');
      db.putStickyNote(a);
      db.putStickyNote(b);
      expect(db.stickyNotes.map((n) => n.text), ['b', 'a']);

      db.putStickyNote(a.copyWith(text: 'a2'));
      expect(db.stickyNotes.map((n) => n.text), ['b', 'a2']);

      final at = db.removeStickyNote(b.id);
      expect(db.stickyNotes.map((n) => n.text), ['a2']);
      db.restoreStickyNote(b, at);
      expect(db.stickyNotes.map((n) => n.text), ['b', 'a2']);
    });

    test('only pinned notes with text are pinned to the task list', () {
      final db =
          newDb()
            ..putStickyNote(_note('shown', pinned: true))
            ..putStickyNote(_note('not pinned'))
            ..putStickyNote(_note('  ', pinned: true));
      expect(db.pinnedStickyNotes.map((n) => n.text), ['shown']);
    });

    test('notes are saved to disk and read back', () async {
      final env = await TestDb.open();
      env.db.putStickyNote(_note('Call the bank', pinned: true));
      await Hive.box('meta').flush();
      await Hive.close();
      Hive.init(env.dir.path);
      final fresh = ToDoDataBase();
      await fresh.openBoxes();
      expect(fresh.stickyNotes.single.text, 'Call the bank');
      expect(fresh.stickyNotes.single.pinned, isTrue);
      await env.dispose();
    });
  });

  test('todoapp://note starts a new note', () {
    expect(AppLink.parse(Uri.parse('todoapp://note')), isA<NewNoteLink>());
  });

  group('notes page', () {
    testWidgets('quick add opens a new note ready to type and saves it', (
      t,
    ) async {
      final db = newDb();
      await _pumpNotes(t, db, createNew: true);
      final field = find.byType(TextField);
      expect(field, findsOneWidget);
      expect(
        t.widget<TextField>(field).focusNode!.hasFocus,
        isTrue,
        reason: 'the keyboard should be up for quick capture',
      );
      await t.enterText(field, 'Buy stamps');
      await t.pump(const Duration(milliseconds: 500));
      expect(db.stickyNotes.single.text, 'Buy stamps');
    });

    testWidgets('a new note left empty is not kept', (t) async {
      final db = newDb();
      await _pumpNotes(t, db, createNew: true);
      await _leave(t);
      expect(db.stickyNotes, isEmpty);
    });

    testWidgets('text typed just before leaving is saved', (t) async {
      final db = newDb();
      await _pumpNotes(t, db, createNew: true);
      await t.enterText(find.byType(TextField), 'Quick one');
      await _leave(t); // before the save delay runs out
      await t.pump();
      expect(db.stickyNotes.single.text, 'Quick one');
    });

    testWidgets('swiping moves between notes', (t) async {
      final db =
          newDb()
            ..putStickyNote(_note('Second'))
            ..putStickyNote(_note('First'));
      await _pumpNotes(t, db);
      expect(find.text('1 of 2'), findsOneWidget);
      expect(find.text('First'), findsOneWidget);

      await t.fling(find.byType(PageView), const Offset(-600, 0), 2000);
      await t.pumpAndSettle();
      expect(find.text('2 of 2'), findsOneWidget);
      expect(find.text('Second'), findsOneWidget);
    });

    testWidgets('opens on the note it was asked for', (t) async {
      final second = _note('Second');
      final db =
          newDb()
            ..putStickyNote(second)
            ..putStickyNote(_note('First'));
      await _pumpNotes(t, db, initialNoteId: second.id);
      expect(find.text('2 of 2'), findsOneWidget);
    });

    testWidgets('pinning marks the note for the task list', (t) async {
      final db = newDb()..putStickyNote(_note('Pin me'));
      await _pumpNotes(t, db);
      await t.tap(find.byKey(const ValueKey('note_pin')));
      await t.pumpAndSettle();
      expect(db.pinnedStickyNotes.single.text, 'Pin me');
    });

    testWidgets('a note can be pinned right after typing it', (t) async {
      // The pin button used to stay disabled until the typed text was saved.
      final db = newDb();
      await _pumpNotes(t, db, createNew: true);
      await t.enterText(find.byType(TextField), 'Gate code 4512');
      await t.tap(find.byKey(const ValueKey('note_pin')));
      await t.pumpAndSettle();
      expect(db.pinnedStickyNotes.single.text, 'Gate code 4512');
    });

    testWidgets('deleting can be undone', (t) async {
      final db = newDb()..putStickyNote(_note('Keep me'));
      await _pumpNotes(t, db);
      await t.tap(find.byKey(const ValueKey('note_delete')));
      await t.pumpAndSettle();
      expect(db.stickyNotes, isEmpty);
      expect(find.text('No sticky notes yet'), findsOneWidget);

      await t.tap(find.text('Undo'));
      await t.pumpAndSettle();
      expect(db.stickyNotes.single.text, 'Keep me');
      expect(find.text('Keep me'), findsOneWidget);
    });
  });

  group('task page', () {
    testWidgets('shows pinned notes and opens one when tapped', (t) async {
      final db =
          newDb()
            ..putStickyNote(_note('Not pinned'))
            ..putStickyNote(_note('Gate code 4512', pinned: true));
      await pumpTaskPage(t, db);
      expect(find.byKey(const ValueKey('pinned_notes')), findsOneWidget);
      expect(find.text('Gate code 4512'), findsOneWidget);
      expect(find.text('Not pinned'), findsNothing);

      await t.tap(find.text('Gate code 4512'));
      await t.pumpAndSettle();
      expect(find.byType(StickyNotesPage), findsOneWidget);
    });

    testWidgets('no strip when nothing is pinned', (t) async {
      await pumpTaskPage(t, newDb()..putStickyNote(_note('Loose')));
      expect(find.byKey(const ValueKey('pinned_notes')), findsNothing);
    });

    testWidgets('the app bar note button starts a new note', (t) async {
      await pumpTaskPage(t, newDb());
      await t.tap(find.byKey(const ValueKey('sticky_note_button')));
      await t.pumpAndSettle();
      expect(find.byType(StickyNotesPage), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
    });
  });
}
