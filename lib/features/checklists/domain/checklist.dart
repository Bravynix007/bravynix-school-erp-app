import 'package:equatable/equatable.dart';

/// The state of a checklist (CHK-01): Completed once every point is ticked; a checklist with no points is In Progress.
enum ChecklistStatus {
  inProgress(1),
  completed(2);

  new(this.code);

  final int code;

  static ChecklistStatus fromCode(Object? code) => code == completed.code ? completed : inProgress;
}

/// One point of a checklist.
class ChecklistItem extends Equatable {
  const new({required this.id, required this.position, required this.text, required this.isDone, this.doneAt});

  final String id;
  final int position;
  final String text;
  final bool isDone;
  final DateTime? doneAt;

  @override
  List<Object?> get props => [id, position, text, isDone, doneAt];
}

/// One of the person's own checklists (CHK-01, CHK-03): private, so no other person or role reads it. A card of the
/// list has no [items]; one read by its ID has them.
class Checklist extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.done,
    required this.total,
    required this.percent,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.items = const [],
  });

  final String id;
  final String title;

  /// The points ticked, all the points, and the share ticked, 0 to 100.
  final int done;
  final int total;
  final int percent;
  final ChecklistStatus status;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<ChecklistItem> items;

  bool get isCompleted => status == ChecklistStatus.completed;

  @override
  List<Object?> get props => [id, title, done, total, percent, status, createdAt, updatedAt, items];
}
