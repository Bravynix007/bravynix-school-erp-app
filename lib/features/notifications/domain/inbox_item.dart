import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:equatable/equatable.dart';

/// The tabs of the inbox (API design 10.4h, PRD 7.17).
enum InboxTab {
  onlyForYou(1),
  all(2),
  allTeachers(3),
  allStudents(4);

  new(this.code);

  final int code;

  /// The tabs a role sees (PRD 7.17): the Owner and the Admins all four, a teacher no students' tab, a parent no
  /// teachers' tab. Before a role is chosen only the two every role has.
  static List<InboxTab> of(RoleCode? role) => switch (role) {
    RoleCode.superAdmin || RoleCode.societyOwner || RoleCode.institutionAdmin => values,
    RoleCode.teacherStaff => const [onlyForYou, all, allTeachers],
    RoleCode.studentParent => const [onlyForYou, all, allStudents],
    null => const [onlyForYou, all],
  };
}

/// What a notice is about, so the app can open it (API design 10.4h). Types the app does not know are not openable.
enum NotificationTargetType {
  attendance(1),
  diary(2),
  event(3),
  exam(4),
  result(5),

  /// A fee reminder: opens the Fees tab of the child.
  feeAccount(6),

  /// A payment recorded: opens the Fees tab, where the receipt is.
  receipt(7),

  /// An admission follow-up that is due: opens that enquiry (API design 10.29).
  enquiry(8),
  marksSheet(9),

  /// A new AI report for the school: opens that report (AI-06).
  aiReport(10),

  /// A platform due raised for the Society: opens that due (BIL-02).
  platformDue(11),

  /// An announcement or a "Notify" message: opens the notice itself, read in full.
  announcement(12),

  /// The weekly list of overdue fees: opens Manage Fees of the Institution the target names.
  institutionFees(13);

  new(this.code);

  final int code;

  static NotificationTargetType? fromCode(Object? code) {
    for (final type in values) {
      if (type.code == code) return type;
    }
    return null;
  }
}

class NotificationTarget extends Equatable {
  const new({required this.type, required this.id, this.day});

  final NotificationTargetType type;
  final String id;

  /// The day the screen opens on (`YYYY-MM-DD`), for a notice about a day: the date of a diary entry.
  final String? day;

  @override
  List<Object?> get props => [type, id, day];
}

/// What kind of notice it is, for its icon and its place in the settings (DDD 9.8): the codes 1 to 10 are the ones a
/// person can switch off; 0 is the account and any code the server adds later.
enum NotificationCategory {
  attendance(1),
  diary(2),
  event(3),
  exam(4),
  fees(5),
  admission(6),
  marksSheet(7),
  announcement(8),
  aiReport(9),
  platformDue(10),
  other(0);

  new(this.code);

  final int code;

  /// Whether the person can switch its push off (ME-05, ME-06): every one but [other].
  bool get isSettable => this != other;

  static NotificationCategory fromCode(Object? code) {
    for (final category in values) {
      if (category.code == code) return category;
    }
    return other;
  }

  /// The categories a role can receive, in the order of the settings screen (PRD 10). The server answers all ten for
  /// everyone, and a stored setting for a category a role never receives does nothing (slice decision 10).
  static List<NotificationCategory> receivedBy(RoleCode? role) => switch (role) {
    RoleCode.studentParent => const [attendance, diary, event, exam, fees, announcement],
    RoleCode.teacherStaff => const [event, exam, admission, announcement],
    RoleCode.institutionAdmin => const [event, fees, admission, marksSheet, announcement, aiReport],
    RoleCode.societyOwner => const [event, fees, marksSheet, announcement, aiReport, platformDue],
    RoleCode.superAdmin || null => [
      for (final category in values)
        if (category.isSettable) category,
    ],
  };
}

/// One notice in the person's inbox (NTF-01).
class InboxItem extends Equatable {
  const new({
    required this.id,
    required this.createdAt,
    required this.category,
    required this.title,
    required this.body,
    required this.isRead,
    this.senderDisplayName,
    this.institutionId,
    this.studentId,
    this.target,
  });

  final String id;
  final DateTime createdAt;
  final NotificationCategory category;
  final String title;
  final String body;
  final String? senderDisplayName;

  /// The Institution the notice comes from, and for a guardian the child it is about; null when it is for no one child.
  final String? institutionId;
  final String? studentId;

  /// Null for a notice that is only to read, or about something this app version cannot open.
  final NotificationTarget? target;
  final bool isRead;

  @override
  List<Object?> get props => [
    id,
    createdAt,
    category,
    title,
    body,
    senderDisplayName,
    institutionId,
    studentId,
    target,
    isRead,
  ];
}

/// One page of the inbox, newest first, read by cursor (API design 7.5).
class InboxPage extends Equatable {
  const new(this.items, {this.nextCursor});

  final List<InboxItem> items;

  /// Null on the last page.
  final String? nextCursor;

  bool get hasMore => nextCursor != null;

  @override
  List<Object?> get props => [items, nextCursor];
}
