import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';

Map<String, Object?> auditJson({
  String id = 'a1',
  String action = 'student.update',
  int outcome = 1,
  bool viaSupportAccess = false,
  Object? roleCode = 3,
}) => {
  'id': id,
  'createdAt': '2026-12-10T04:45:00.000Z',
  'societyId': 's1',
  'institutionId': 'i1',
  'actor': {'userId': 'u1', 'roleCode': roleCode, 'displayName': 'Meera Iyer', 'viaSupportAccess': viaSupportAccess},
  'action': action,
  'entityType': 'student',
  'entityId': 'st1',
  'outcome': outcome,
  'reason': outcome == 1 ? null : 'Not allowed',
  'requestId': 'req-9',
  'oldValues': {
    'firstName': 'Asha',
    'rollNumber': 4,
    'tags': ['a'],
  },
  'newValues': {
    'firstName': 'Asha K',
    'rollNumber': 4,
    'tags': ['a'],
    'note': null,
  },
};

AuditEntry auditEntry({
  String id = 'a1',
  String action = 'student.update',
  AuditOutcome outcome = AuditOutcome.success,
  bool viaSupportAccess = false,
  int? roleCode = 3,
}) => AuditEntry(
  id: id,
  createdAt: DateTime.utc(2026, 12, 10, 4, 45),
  institutionId: 'i1',
  actor: AuditActor(userId: 'u1', displayName: 'Meera Iyer', roleCode: roleCode, viaSupportAccess: viaSupportAccess),
  action: action,
  entityType: 'student',
  entityId: 'st1',
  outcome: outcome,
  reason: outcome == AuditOutcome.success ? null : 'Not allowed',
  requestId: 'req-9',
  oldValues: const {
    'firstName': 'Asha',
    'rollNumber': 4,
    'tags': ['a'],
  },
  newValues: const {
    'firstName': 'Asha K',
    'rollNumber': 4,
    'tags': ['a'],
    'note': null,
  },
);
