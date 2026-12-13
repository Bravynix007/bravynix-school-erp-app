import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';

/// Whether the role runs admissions (adds, edits, converts and deletes enquiries); a teacher only reads the enquiries
/// given to them and records follow-ups (ADM-01 to ADM-07).
bool canManageAdmissions(RoleCode? role) => role == RoleCode.societyOwner || role == RoleCode.institutionAdmin;
