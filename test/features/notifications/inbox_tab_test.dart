import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('each role sees the tabs of PRD 7.17', () {
    expect(InboxTab.of(RoleCode.societyOwner), InboxTab.values);
    expect(InboxTab.of(RoleCode.institutionAdmin), InboxTab.values);
    expect(InboxTab.of(RoleCode.teacherStaff), [InboxTab.onlyForYou, InboxTab.all, InboxTab.allTeachers]);
    expect(InboxTab.of(RoleCode.studentParent), [InboxTab.onlyForYou, InboxTab.all, InboxTab.allStudents]);
    expect(InboxTab.of(null), [InboxTab.onlyForYou, InboxTab.all]);
  });

  test('a category the app does not know is shown as other', () {
    expect(NotificationCategory.fromCode(2), NotificationCategory.diary);
    expect(NotificationCategory.fromCode(4), NotificationCategory.exam);
    expect(NotificationCategory.fromCode(5), NotificationCategory.fees);
    expect(NotificationCategory.fromCode(9), NotificationCategory.aiReport);
    expect(NotificationCategory.fromCode(10), NotificationCategory.platformDue);
    expect(NotificationCategory.fromCode(0), NotificationCategory.other);
    expect(NotificationCategory.fromCode(77), NotificationCategory.other);
  });

  test('only the ten categories of DDD 9.8 can be switched off', () {
    final settable = [
      for (final category in NotificationCategory.values)
        if (category.isSettable) category.code,
    ];
    expect(settable.toList()..sort(), [1, 2, 3, 4, 5, 6, 7, 8, 9, 10]);
    expect(NotificationCategory.other.isSettable, isFalse);
  });

  test('each role is shown the categories it can receive, and only those', () {
    expect(NotificationCategory.receivedBy(RoleCode.studentParent), [
      NotificationCategory.attendance,
      NotificationCategory.diary,
      NotificationCategory.event,
      NotificationCategory.exam,
      NotificationCategory.fees,
      NotificationCategory.announcement,
    ]);
    expect(NotificationCategory.receivedBy(RoleCode.teacherStaff), [
      NotificationCategory.event,
      NotificationCategory.exam,
      NotificationCategory.admission,
      NotificationCategory.announcement,
    ]);
    expect(
      NotificationCategory.receivedBy(RoleCode.institutionAdmin),
      isNot(contains(NotificationCategory.platformDue)),
    );
    expect(NotificationCategory.receivedBy(RoleCode.societyOwner), contains(NotificationCategory.platformDue));
    // The follow-up reminder goes to the assigned staff member only, so an Owner is not offered it.
    expect(NotificationCategory.receivedBy(RoleCode.societyOwner), isNot(contains(NotificationCategory.admission)));
    expect(NotificationCategory.receivedBy(RoleCode.institutionAdmin), contains(NotificationCategory.admission));
    expect(NotificationCategory.receivedBy(null), hasLength(10));
    expect(NotificationCategory.receivedBy(null), isNot(contains(NotificationCategory.other)));
  });

  test('the target types a notice can open include the ones Phase 8 adds', () {
    expect(NotificationTargetType.fromCode(11), NotificationTargetType.platformDue);
    expect(NotificationTargetType.fromCode(12), NotificationTargetType.announcement);
    expect(NotificationTargetType.fromCode(13), NotificationTargetType.institutionFees);
    expect(NotificationTargetType.fromCode(8), NotificationTargetType.enquiry);
    expect(NotificationTargetType.fromCode(10), NotificationTargetType.aiReport);
    // A target the app does not know is not openable.
    expect(NotificationTargetType.fromCode(99), isNull);
  });
}
