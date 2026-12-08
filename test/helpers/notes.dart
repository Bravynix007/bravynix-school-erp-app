import 'package:bravynix_school_erp/features/notes/domain/note.dart';

Note note({
  String id = 'n1',
  String? title = 'Parent meeting',
  String content = 'Bring the progress cards.',
  bool isPinned = false,
}) => Note(
  id: id,
  title: title,
  content: content,
  isPinned: isPinned,
  createdAt: DateTime.utc(2026, 12, 1, 4, 30),
  updatedAt: DateTime.utc(2026, 12, 2, 4, 45),
);

Map<String, Object?> noteJson({String id = 'n1', Object? title = 'Parent meeting', bool isPinned = false}) => {
  'id': id,
  'title': title,
  'content': 'Bring the progress cards.',
  'isPinned': isPinned,
  'createdAt': '2026-12-01T04:30:00.000Z',
  'updatedAt': '2026-12-02T04:45:00.000Z',
};
