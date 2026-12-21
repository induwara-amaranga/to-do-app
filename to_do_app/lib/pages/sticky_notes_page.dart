import 'dart:async';

import 'package:flutter/material.dart';
import 'package:to_do_app/components/ruled_paper.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/settings.dart';
import 'package:to_do_app/models/sticky_note.dart';
import 'package:to_do_app/themes/app_colors.dart';
import 'package:to_do_app/utils/date_time_utils.dart';

/// All sticky notes, one per page on ruled paper: swipe left and right to
/// move between them. Notes save as you type; a note left empty is dropped.
class StickyNotesPage extends StatefulWidget {
  final ToDoDataBase db;

  /// Opens on this note (a pinned note tapped on the task list).
  final String? initialNoteId;

  /// Starts a new blank note, ready to type (quick add).
  final bool createNew;

  const StickyNotesPage({
    super.key,
    required this.db,
    this.initialNoteId,
    this.createNew = false,
  });

  @override
  State<StickyNotesPage> createState() => _StickyNotesPageState();
}

class _StickyNotesPageState extends State<StickyNotesPage> {
  ToDoDataBase get db => widget.db;

  /// The pages, in order. A new note is here before it has any text, but
  /// only reaches the database once it does.
  late List<StickyNote> _notes;
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, FocusNode> _focus = {};
  late PageController _pager;
  int _page = 0;
  Timer? _saveTimer;
  String? _dirtyId;

  @override
  void initState() {
    super.initState();
    _notes = [...db.stickyNotes];
    var start = 0;
    if (widget.createNew) {
      _notes.insert(0, StickyNote.blank());
    } else if (widget.initialNoteId != null) {
      start = _notes
          .indexWhere((n) => n.id == widget.initialNoteId)
          .clamp(0, _notes.isEmpty ? 0 : _notes.length - 1);
    }
    _page = start;
    _pager = PageController(initialPage: start);
    if (widget.createNew) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusFor(_notes.first.id).requestFocus(),
      );
    }
  }

  /// Set in dispose: database writes then wait a microtask, because they
  /// notify the task list, which can't rebuild while this route is being
  /// torn down.
  bool _disposing = false;

  void _dbWrite(VoidCallback write) =>
      _disposing ? scheduleMicrotask(write) : write();

  @override
  void dispose() {
    _disposing = true;
    _flush();
    _dropEmpty();
    _pager.dispose();
    for (final c in _controllers.values) {
      c.dispose();
    }
    for (final f in _focus.values) {
      f.dispose();
    }
    super.dispose();
  }

  TextEditingController _controllerFor(StickyNote note) =>
      _controllers.putIfAbsent(note.id, () {
        final c = TextEditingController(text: note.text);
        c.addListener(() => _onEdited(note.id));
        return c;
      });

  FocusNode _focusFor(String id) => _focus.putIfAbsent(id, FocusNode.new);

  StickyNote? get _current =>
      _notes.isEmpty ? null : _notes[_page.clamp(0, _notes.length - 1)];

  // ─── Saving ─────────────────────────────────────────────────────────

  void _onEdited(String id) {
    if (_dirtyId != null && _dirtyId != id) _flush();
    _dirtyId = id;
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(milliseconds: 400), _flush);
  }

  /// Writes the note being typed in, if it changed.
  void _flush() {
    _saveTimer?.cancel();
    final id = _dirtyId;
    _dirtyId = null;
    if (id == null) return;
    final i = _notes.indexWhere((n) => n.id == id);
    final text = _controllers[id]?.text;
    if (i < 0 || text == null || text == _notes[i].text) return;
    final updated = _notes[i].copyWith(text: text);
    _notes[i] = updated;
    final saved = db.stickyNotes.any((n) => n.id == id);
    // A note with no text yet stays out of the database.
    if (saved || !updated.isEmpty) _dbWrite(() => db.putStickyNote(updated));
  }

  /// Removes notes left without text (also from the database).
  void _dropEmpty() {
    for (final n in _notes.where((n) => n.isEmpty).toList()) {
      if (db.stickyNotes.any((s) => s.id == n.id)) {
        _dbWrite(() => db.removeStickyNote(n.id));
      }
    }
  }

  // ─── Actions ────────────────────────────────────────────────────────

  void _onPageChanged(int page) {
    _flush();
    setState(() => _page = page);
  }

  void _newNote() {
    _flush();
    // Reuse a blank note already at the front instead of stacking blanks.
    if (_notes.isEmpty || !_notes.first.isEmpty) {
      setState(() => _notes.insert(0, StickyNote.blank()));
    }
    final id = _notes.first.id;
    if (_pager.hasClients && _page != 0) {
      _pager
          .animateToPage(
            0,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
          )
          .then((_) => _focusFor(id).requestFocus());
    } else {
      setState(() => _page = 0);
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _focusFor(id).requestFocus(),
      );
    }
  }

  void _togglePin() {
    _flush();
    final note = _current;
    if (note == null) return;
    if (note.isEmpty) return; // nothing to show on the task list yet
    final updated = note.copyWith(pinned: !note.pinned);
    setState(() => _notes[_page] = updated);
    db.putStickyNote(updated);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            updated.pinned
                ? context.l10n.notePinned
                : context.l10n.noteUnpinned,
          ),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _delete() {
    _flush();
    final note = _current;
    if (note == null) return;
    final page = _page;
    final wasSaved = db.stickyNotes.any((n) => n.id == note.id);
    final dbIndex = wasSaved ? db.removeStickyNote(note.id) : -1;
    setState(() {
      _notes.removeAt(page);
      _page = page.clamp(0, _notes.isEmpty ? 0 : _notes.length - 1);
    });
    if (!wasSaved || note.isEmpty) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(context.l10n.noteDeleted),
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: context.l10n.undo,
            onPressed: () {
              if (!mounted) return;
              db.restoreStickyNote(note, dbIndex);
              setState(() {
                _notes.insert(page.clamp(0, _notes.length), note);
                _page = page.clamp(0, _notes.length - 1);
              });
              if (_pager.hasClients) _pager.jumpToPage(_page);
            },
          ),
        ),
      );
  }

  // ─── UI ─────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final colors = context.appColors;
    final note = _current;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.stickyNotes),
            if (_notes.length > 1)
              Text(
                l.noteCounter(_page + 1, _notes.length),
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(color: colors.muted),
              ),
          ],
        ),
        actions: [
          if (note != null) ...[
            IconButton(
              key: const ValueKey('note_pin'),
              tooltip: note.pinned ? l.unpinFromTasks : l.pinToTasks,
              isSelected: note.pinned,
              icon: const Icon(Icons.push_pin_outlined),
              selectedIcon: Icon(Icons.push_pin, color: colors.accent),
              // Always enabled: whether the note has text is only known after
              // the typed text is saved, which _togglePin does first.
              onPressed: _togglePin,
            ),
            IconButton(
              key: const ValueKey('note_delete'),
              tooltip: l.deleteNote,
              icon: const Icon(Icons.delete_outline),
              onPressed: _delete,
            ),
          ],
        ],
      ),
      floatingActionButton: FloatingActionButton(
        key: const ValueKey('note_new'),
        heroTag: 'New_Note',
        tooltip: l.newNote,
        backgroundColor: colors.accent,
        foregroundColor: colors.onAccent,
        onPressed: _newNote,
        child: const Icon(Icons.add_rounded),
      ),
      body: _notes.isEmpty ? _buildEmpty(context) : _buildPages(context),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    final l = context.l10n;
    final colors = context.appColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.sticky_note_2_outlined, size: 56, color: colors.muted),
            const SizedBox(height: 12),
            Text(
              l.noStickyNotes,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              l.noStickyNotesHint,
              textAlign: TextAlign.center,
              style: TextStyle(color: colors.muted),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: colors.onAccent,
              ),
              onPressed: _newNote,
              icon: const Icon(Icons.add_rounded),
              label: Text(l.newNote),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPages(BuildContext context) {
    return PageView.builder(
      controller: _pager,
      itemCount: _notes.length,
      onPageChanged: _onPageChanged,
      itemBuilder: (context, i) {
        final note = _notes[i];
        return Padding(
          // Room at the bottom for the + button.
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 88),
          child: _NoteSheet(
            key: ValueKey(note.id),
            note: note,
            controller: _controllerFor(note),
            focusNode: _focusFor(note.id),
            settings: db.settings,
          ),
        );
      },
    );
  }
}

/// One note: an editable sheet of ruled paper that fills the page; the
/// rules grow with the text.
class _NoteSheet extends StatelessWidget {
  final StickyNote note;
  final TextEditingController controller;
  final FocusNode focusNode;
  final AppSettings settings;

  const _NoteSheet({
    super.key,
    required this.note,
    required this.controller,
    required this.focusNode,
    required this.settings,
  });

  @override
  Widget build(BuildContext context) {
    const spec = RuledPaperSpec.page;
    final paper = RuledPaperColors.of(context);
    final created = DateTime.tryParse(note.createdAt)?.toLocal();
    return LayoutBuilder(
      builder: (context, box) {
        return GestureDetector(
          // Tapping blank paper below the text puts the cursor at the end.
          onTap: () {
            focusNode.requestFocus();
            controller.selection = TextSelection.collapsed(
              offset: controller.text.length,
            );
          },
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: RuledPaper(
                spec: spec,
                header: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (note.pinned)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: Icon(
                          Icons.push_pin,
                          size: 16,
                          color: paper.margin,
                        ),
                      ),
                    if (created != null)
                      Text(
                        DateTimeUtilsHelper.displayDateFriendly(
                          created,
                          settings,
                        ),
                        style: TextStyle(fontSize: 12.5, color: paper.faintInk),
                      ),
                  ],
                ),
                child: TextField(
                  key: ValueKey('note_text_${note.id}'),
                  controller: controller,
                  focusNode: focusNode,
                  maxLines: null,
                  minLines: 1,
                  keyboardType: TextInputType.multiline,
                  textCapitalization: TextCapitalization.sentences,
                  style: spec.textStyle(paper.ink),
                  strutStyle: spec.strut,
                  cursorColor: paper.margin,
                  decoration: InputDecoration(
                    hintText: context.l10n.noteHint,
                    hintStyle: spec.textStyle(paper.faintInk),
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
