import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';

const ownerAudiences = AnnouncementAudiences(
  audienceTypes: [
    AudienceType.all,
    AudienceType.teachers,
    AudienceType.students,
    AudienceType.student,
    AudienceType.staffMember,
  ],
  allInstitutions: true,
  institutionIds: ['i1', 'i2'],
  sectionIds: [],
);

const adminAudiences = AnnouncementAudiences(
  audienceTypes: [
    AudienceType.all,
    AudienceType.teachers,
    AudienceType.students,
    AudienceType.student,
    AudienceType.staffMember,
  ],
  allInstitutions: false,
  institutionIds: ['i1'],
  sectionIds: [],
);

const teacherAudiences = AnnouncementAudiences(
  audienceTypes: [AudienceType.all, AudienceType.section, AudienceType.student, AudienceType.staffMember],
  allInstitutions: false,
  institutionIds: ['i1'],
  sectionIds: ['e1', 'e9'],
);

Map<String, Object?> audiencesJson() => {
  'audienceTypes': [1, 4, 5, 6, 99],
  'allInstitutions': false,
  'institutionIds': ['i1'],
  'sectionIds': ['sec1'],
};
