import 'package:bravynix_school_erp/features/admissions/domain/admissions_access.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('only the Owner and the Institution Admin manage admissions', () {
    expect(canManageAdmissions(RoleCode.societyOwner), isTrue);
    expect(canManageAdmissions(RoleCode.institutionAdmin), isTrue);
    expect(canManageAdmissions(RoleCode.teacherStaff), isFalse);
    expect(canManageAdmissions(RoleCode.studentParent), isFalse);
    expect(canManageAdmissions(RoleCode.superAdmin), isFalse);
    expect(canManageAdmissions(null), isFalse);
  });
}
