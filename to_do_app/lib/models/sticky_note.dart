import 'package:uuid/uuid.dart';

/// A quick sticky note: free text on ruled paper, kept apart from tasks.
///
/// Stored as plain maps in the `meta` box (key `stickyNotes`, see
/// `ToDoDataBase.stickyNotes`), like task templates, so it needs no Hive
/// adapter. Not part of Drive backups or calendar sync.
class StickyNote {
  final String id;
  final String text;

  /// Pinned notes are also shown in a strip at the top of the task list.
  final bool pinned;

  /// UTC, ISO 8601.
  final String createdAt;
  final String updatedAt;

  const StickyNote({
    required this.id,
    required this.text,
    required this.createdAt,
    required this.updatedAt,
    this.pinned = false,
  });

  /// A new empty note, stamped now.
  factory StickyNote.blank() {
    final now = DateTime.now().toUtc().toIso8601String();
    return StickyNote(
      id: const Uuid().v4(),
      text: '',
      createdAt: now,
      updatedAt: now,
    );
  }

  bool get isEmpty => text.trim().isEmpty;

  /// First non-empty line, for previews.
  String get title => text
      .split('\n')
      .map((l) => l.trim())
      .firstWhere((l) => l.isNotEmpty, orElse: () => '');

  StickyNote copyWith({String? text, bool? pinned}) => StickyNote(
    id: id,
    text: text ?? this.text,
    pinned: pinned ?? this.pinned,
    createdAt: createdAt,
    updatedAt: DateTime.now().toUtc().toIso8601String(),
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'text': text,
    'pinned': pinned,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };

  /// Null for anything that isn't a stored note.
  static StickyNote? fromMap(dynamic raw) {
    if (raw is! Map) return null;
    final id = raw['id'];
    if (id is! String || id.isEmpty) return null;
    final created = raw['createdAt'] as String? ?? '';
    return StickyNote(
      id: id,
      text: raw['text'] as String? ?? '',
      pinned: raw['pinned'] == true,
      createdAt: created,
      updatedAt: raw['updatedAt'] as String? ?? created,
    );
  }
}
