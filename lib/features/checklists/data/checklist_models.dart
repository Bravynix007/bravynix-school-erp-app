import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';

/// JSON → domain for CHK-01 to CHK-09. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class ChecklistModels {
  static ChecklistItem item(Object? raw) {
    final json = jsonObject(raw);
    final doneAt = json['doneAt'] as String?;
    return ChecklistItem(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      text: json['text'] as String,
      isDone: json['isDone'] as bool? ?? false,
      doneAt: doneAt == null ? null : DateTime.parse(doneAt),
    );
  }

  static Checklist checklist(Object? raw) {
    final json = jsonObject(raw);
    final progress = jsonObject(json['progress']);
    return Checklist(
      id: json['id'] as String,
      title: json['title'] as String,
      done: (progress['done'] as num).toInt(),
      total: (progress['total'] as num).toInt(),
      percent: (progress['percent'] as num).toInt(),
      status: ChecklistStatus.fromCode(json['status']),
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
      items: [for (final entry in json['items'] is List ? jsonList(json['items']) : const []) item(entry)],
    );
  }

  static List<Checklist> checklists(Object? raw) => [for (final entry in jsonList(raw)) checklist(entry)];
}
