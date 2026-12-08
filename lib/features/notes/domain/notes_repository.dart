import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';

/// The person's own notes (API design 10, NOTE-01 to NOTE-04). Methods throw [ApiFailure].
abstract class NotesRepository {
  /// NOTE-01: every note of the person, pinned first and then the one changed last. Not paged.
  Future<List<Note>> notes();

  /// NOTE-02: adds a note; [title] is optional.
  Future<Note> create({required String content, String? title});

  /// NOTE-03: changes the title (null takes it away) and the text.
  Future<Note> change(String id, {required String content, String? title});

  /// NOTE-03: pins the note, or takes the pin off.
  Future<Note> pin(String id, {required bool pinned});

  /// NOTE-04: deletes the note for good.
  Future<void> delete(String id);
}
