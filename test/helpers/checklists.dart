import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';

ChecklistItem point({String id = 'p1', int position = 1, String text = 'Print the circular', bool isDone = false}) =>
    ChecklistItem(
      id: id,
      position: position,
      text: text,
      isDone: isDone,
      doneAt: isDone ? DateTime.utc(2026, 12, 2, 5) : null,
    );

/// A checklist read by its ID, with its [items]; its progress follows them.
Checklist checklist({
  String id = 'c1',
  String title = 'Sports day',
  List<ChecklistItem>? items,
  bool card = false,
}) {
  final points = items ?? [point(), point(id: 'p2', position: 2, text: 'Book the ground', isDone: true)];
  final done = points.where((item) => item.isDone).length;
  return Checklist(
    id: id,
    title: title,
    done: done,
    total: points.length,
    percent: points.isEmpty ? 0 : (done * 100 / points.length).round(),
    status: points.isNotEmpty && done == points.length ? ChecklistStatus.completed : ChecklistStatus.inProgress,
    createdAt: DateTime.utc(2026, 12, 1, 4, 30),
    updatedAt: DateTime.utc(2026, 12, 2, 4, 45),
    items: card ? const [] : points,
  );
}

Map<String, Object?> checklistJson({String id = 'c1', bool withItems = true, int status = 1}) => {
  'id': id,
  'title': 'Sports day',
  'progress': {'done': 1, 'total': 2, 'percent': 50},
  'status': status,
  'createdAt': '2026-12-01T04:30:00.000Z',
  'updatedAt': '2026-12-02T04:45:00.000Z',
  if (withItems)
    'items': [
      {'id': 'p1', 'position': 1, 'text': 'Print the circular', 'isDone': false, 'doneAt': null},
      {'id': 'p2', 'position': 2, 'text': 'Book the ground', 'isDone': true, 'doneAt': '2026-12-02T05:00:00.000Z'},
    ],
};
