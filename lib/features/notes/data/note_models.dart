import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';

/// JSON → domain for NOTE-01 to NOTE-03. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class NoteModels {
  static Note note(Object? raw) {
    final json = jsonObject(raw);
    return Note(
      id: json['id'] as String,
      title: json['title'] as String?,
      content: json['content'] as String,
      isPinned: json['isPinned'] as bool? ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  static List<Note> notes(Object? raw) => [for (final entry in jsonList(raw)) note(entry)];
}
