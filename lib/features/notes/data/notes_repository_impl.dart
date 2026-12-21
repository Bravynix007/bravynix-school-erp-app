import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/notes/data/note_models.dart';
import 'package:bravynix_school_erp/features/notes/domain/note.dart';
import 'package:bravynix_school_erp/features/notes/domain/notes_repository.dart';

class NotesRepositoryImpl implements NotesRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<Note>> notes() => _api.data(APIEndpoint.notes, parse: NoteModels.notes);

  @override
  Future<Note> create({required String content, String? title}) => _api.data(
    APIEndpoint.notes,
    method: HttpMethod.post,
    body: {'title': ?_clean(title), 'content': content.trim()},
    parse: NoteModels.note,
  );

  /// The title is sent as `null` to take it away: an empty title is no title.
  @override
  Future<Note> change(String id, {required String content, String? title}) => _api.data(
    APIEndpoint.note(id),
    method: HttpMethod.patch,
    body: {'title': _clean(title), 'content': content.trim()},
    parse: NoteModels.note,
  );

  @override
  Future<Note> pin(String id, {required bool pinned}) =>
      _api.data(APIEndpoint.note(id), method: HttpMethod.patch, body: {'isPinned': pinned}, parse: NoteModels.note);

  @override
  Future<void> delete(String id) => _api.data(APIEndpoint.note(id), method: HttpMethod.delete, parse: (_) {});

  static String? _clean(String? title) {
    final trimmed = title?.trim();
    return trimmed == null || trimmed.isEmpty ? null : trimmed;
  }
}
