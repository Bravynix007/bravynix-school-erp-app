import 'package:equatable/equatable.dart';

/// How the action ended (API design 9.10).
enum AuditOutcome {
  success(1),
  denied(2),
  failed(3);

  new(this.code);

  final int code;

  /// The outcome the API names, or null for one the app does not know.
  static AuditOutcome? fromCode(Object? code) {
    for (final outcome in values) {
      if (outcome.code == code) return outcome;
    }
    return null;
  }
}

/// Who did it.
class AuditActor extends Equatable {
  const new({this.userId, this.displayName, this.roleCode, this.viaSupportAccess = false});

  /// The person's account; null for work no person did (a background import).
  final String? userId;

  /// The name the person had when they acted; null for work no person did (a background import).
  final String? displayName;

  /// 1 Super Admin to 5 Parent; null when the person acted with no role (a login).
  final int? roleCode;

  /// A Super Admin who acted inside the Society from a support session.
  final bool viaSupportAccess;

  @override
  List<Object?> get props => [userId, displayName, roleCode, viaSupportAccess];
}

/// One entry of the Society's audit log (AUD-01): who did what to which record, when, and what it held before and after.
class AuditEntry extends Equatable {
  const new({
    required this.id,
    required this.createdAt,
    required this.actor,
    required this.action,
    required this.outcome,
    this.entityType,
    this.requestId,
    this.institutionId,
    this.entityId,
    this.reason,
    this.oldValues,
    this.newValues,
  });

  final String id;
  final DateTime createdAt;
  final String? institutionId;
  final AuditActor actor;

  /// `area.verb`, as the API writes it: `student.create`.
  final String action;
  final String? entityType;
  final String? entityId;
  final AuditOutcome outcome;

  /// Why a denied or failed action was, when the server says.
  final String? reason;
  final String? requestId;

  /// What the record held before and after, as the API shows it (secrets are already masked there).
  final Map<String, Object?>? oldValues;
  final Map<String, Object?>? newValues;

  @override
  List<Object?> get props => [
    id,
    createdAt,
    institutionId,
    actor,
    action,
    entityType,
    entityId,
    outcome,
    reason,
    requestId,
    oldValues,
    newValues,
  ];
}

/// What the log is narrowed by. A filter left empty narrows nothing.
class AuditFilter extends Equatable {
  const new({this.institutionId, this.from, this.to});

  final String? institutionId;

  /// The first and last day, `YYYY-MM-DD`, in India time.
  final String? from;
  final String? to;

  bool get isEmpty => institutionId == null && from == null && to == null;

  AuditFilter copyWith({
    String? Function()? institutionId,
    String? Function()? from,
    String? Function()? to,
  }) => AuditFilter(
    institutionId: institutionId == null ? this.institutionId : institutionId(),
    from: from == null ? this.from : from(),
    to: to == null ? this.to : to(),
  );

  @override
  List<Object?> get props => [institutionId, from, to];
}

/// One page of the log, newest first, read by cursor (API design 7.5).
class AuditEntriesPage extends Equatable {
  const new(this.items, {this.nextCursor});

  final List<AuditEntry> items;

  /// Null on the last page.
  final String? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}
