import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';

abstract interface class AuditRepository {
  /// AUD-01: a page of the Society's log, newest first. [cursor] is the one the page before answered, and goes with
  /// the same [filter]. Throws an `ApiFailure`: 404 for an Institution out of reach, 400 `INVALID_VALUE` on `to` when
  /// it is before `from`, 400 `CURSOR_INVALID` for a cursor read with other filters.
  Future<AuditEntriesPage> entries(AuditFilter filter, {String? cursor});
}
