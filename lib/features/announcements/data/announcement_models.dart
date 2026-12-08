import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';

/// JSON ↔ domain for ANN-01 and ANN-02. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class AnnouncementModels {
  static AnnouncementAudiences audiences(Object? raw) {
    final json = jsonObject(raw);
    return AnnouncementAudiences(
      // A type this app version does not know is not offered.
      audienceTypes: [
        for (final code in jsonList(json['audienceTypes'])) ?AudienceType.fromCode(code),
      ],
      allInstitutions: json['allInstitutions'] as bool? ?? false,
      institutionIds: [for (final id in jsonList(json['institutionIds'])) id as String],
      sectionIds: [for (final id in jsonList(json['sectionIds'])) id as String],
    );
  }

  static SentAnnouncement sent(Object? raw) {
    final json = jsonObject(raw);
    return SentAnnouncement(id: json['id'] as String, recipientCount: (json['recipientCount'] as num?)?.toInt() ?? 0);
  }

  static Map<String, Object?> body(AnnouncementDraft draft) => {
    'audienceType': draft.audience.code,
    'institutionId': ?draft.institutionId,
    'targetSectionId': ?draft.sectionId,
    'targetStudentId': ?draft.studentId,
    'targetStaffMemberId': ?draft.staffMemberId,
    'title': draft.title.trim(),
    'body': draft.body.trim(),
  };
}
