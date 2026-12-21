import 'package:flutter/material.dart';
import 'package:to_do_app/components/ruled_paper.dart';
import 'package:to_do_app/data/database.dart';
import 'package:to_do_app/l10n/l10n.dart';
import 'package:to_do_app/models/sticky_note.dart';

/// Pinned sticky notes at the top of the task list: small sheets of ruled
/// paper, scrolling sideways. Nothing is shown when no note is pinned.
class PinnedNotesStrip extends StatelessWidget {
  final ToDoDataBase db;
  final void Function(StickyNote note) onOpen;

  const PinnedNotesStrip({super.key, required this.db, required this.onOpen});

  static const double _height = 118;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: db.stickyNotesRevision,
      builder: (context, _, __) {
        final notes = db.pinnedStickyNotes;
        if (notes.isEmpty) return const SizedBox.shrink();
        return Semantics(
          container: true,
          label: context.l10n.pinnedNotes,
          child: SizedBox(
            height: _height,
            child: ListView.separated(
              key: const ValueKey('pinned_notes'),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
              itemCount: notes.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder:
                  (context, i) => _MiniNote(
                    note: notes[i],
                    // A slight, alternating tilt, like notes stuck by hand.
                    angle: i.isEven ? -0.018 : 0.014,
                    onTap: () => onOpen(notes[i]),
                  ),
            ),
          ),
        );
      },
    );
  }
}

class _MiniNote extends StatelessWidget {
  final StickyNote note;
  final double angle;
  final VoidCallback onTap;

  const _MiniNote({
    required this.note,
    required this.angle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const spec = RuledPaperSpec.mini;
    final paper = RuledPaperColors.of(context);
    return Semantics(
      button: true,
      label: context.l10n.openNote(note.title),
      excludeSemantics: true,
      child: Transform.rotate(
        angle: angle,
        child: GestureDetector(
          onTap: onTap,
          child: SizedBox(
            width: 150,
            child: RuledPaper(
              spec: spec,
              radius: 4,
              header: Icon(Icons.push_pin, size: 11, color: paper.margin),
              child: Text(
                note.text.trim(),
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: spec.textStyle(paper.ink),
                strutStyle: spec.strut,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
