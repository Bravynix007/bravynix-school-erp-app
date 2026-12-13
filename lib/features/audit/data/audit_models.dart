import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';

/// JSON → domain for AUD-01. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class AuditModels {
  static AuditEntry entry(Object? raw) {
    final json = jsonObject(raw);
    final actor = jsonObject(json['actor']);
    return AuditEntry(
      id: json['id'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      institutionId: json['institutionId'] as String?,
      actor: AuditActor(
        userId: actor['userId'] as String?,
        displayName: actor['displayName'] as String?,
        roleCode: (actor['roleCode'] as num?)?.toInt(),
        viaSupportAccess: actor['viaSupportAccess'] as bool? ?? false,
      ),
      action: json['action'] as String,
      entityType: json['entityType'] as String?,
      entityId: json['entityId'] as String?,
      // An outcome the app does not know reads as a failure, which is the safer thing to show.
      outcome: AuditOutcome.fromCode(json['outcome']) ?? AuditOutcome.failed,
      reason: json['reason'] as String?,
      requestId: json['requestId'] as String?,
      oldValues: _values(json['oldValues']),
      newValues: _values(json['newValues']),
    );
  }

  static List<AuditEntry> entries(Object? raw) => [for (final item in jsonList(raw)) entry(item)];

  static Map<String, Object?>? _values(Object? raw) => raw == null ? null : Map<String, Object?>.of(jsonObject(raw));
}
