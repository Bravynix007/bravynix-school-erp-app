import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/bloc/send_notification_bloc.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/announcements.dart';
import '../../helpers/classes.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/sections.dart';

void main() {
  late MockAnnouncementsRepository announcements;
  late MockInstitutionsRepository institutions;
  late MockAcademicYearsRepository years;
  late MockClassesRepository classes;
  late MockSectionsRepository sections;
  final first = summary();
  final second = summary(id: 'i2', name: 'Green Valley');
  const written = AnnouncementDraft(audience: AudienceType.all, title: 'Holiday', body: 'Closed on Friday.');
  const changed = AnnouncementDraft(audience: AudienceType.all, title: 'Holiday', body: 'Closed on Thursday.');
  const sent = SentAnnouncement(id: 'a1', recipientCount: 12);

  setUpAll(() => registerFallbackValue(written));
  setUp(() {
    announcements = MockAnnouncementsRepository();
    institutions = MockInstitutionsRepository();
    years = MockAcademicYearsRepository();
    classes = MockClassesRepository();
    sections = MockSectionsRepository();
  });

  SendNotificationBloc build({NotifyTarget? target, String Function()? newKey}) => SendNotificationBloc(
    announcements,
    institutions,
    SectionOptionsSource(years: years, classes: classes, sections: sections),
    target: target,
    newKey: newKey,
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'an Owner is offered the three groups, every Institution at once, and the Institutions of the answer',
    build: () {
      when(() => announcements.audiences()).thenAnswer((_) async => ownerAudiences);
      when(() => institutions.institutions()).thenAnswer((_) async => [first, second, summary(id: 'i3')]);
      return build();
    },
    act: (bloc) => bloc.add(const SendNotificationStarted()),
    expect: () => [
      const SendNotificationLoading(),
      SendNotificationEditing(
        SendOptions(
          audiences: const [AudienceType.all, AudienceType.teachers, AudienceType.students],
          allInstitutions: true,
          institutions: [first, second],
        ),
      ),
    ],
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'a teacher is offered Everyone and the sections they lead or teach, by name',
    build: () {
      when(() => announcements.audiences()).thenAnswer((_) async => teacherAudiences);
      when(() => years.years('i1')).thenAnswer((_) async => const []);
      when(() => classes.classes('i1')).thenAnswer((_) async => [class1]);
      when(() => sections.sections('k1')).thenAnswer((_) async => [sectionA, sectionB]);
      return build();
    },
    act: (bloc) => bloc.add(const SendNotificationStarted()),
    expect: () => [
      const SendNotificationLoading(),
      SendNotificationEditing(
        SendOptions(
          audiences: const [AudienceType.all, AudienceType.section],
          sections: [SectionChoice.inClass(id: 'e1', className: 'Class 1', sectionName: 'Section A', classId: 'k1')],
        ),
      ),
    ],
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'a teacher the answer gives no Institution still gets the form, with no sections to choose',
    build: () {
      when(() => announcements.audiences()).thenAnswer(
        (_) async => const AnnouncementAudiences(
          audienceTypes: [AudienceType.all, AudienceType.section],
          allInstitutions: false,
          institutionIds: [],
          sectionIds: [],
        ),
      );
      return build();
    },
    act: (bloc) => bloc.add(const SendNotificationStarted()),
    expect: () => [
      const SendNotificationLoading(),
      const SendNotificationEditing(SendOptions(audiences: [AudienceType.all, AudienceType.section])),
    ],
    verify: (_) => verifyNever(() => years.years(any())),
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'a message to one person has nothing to read',
    build: () => build(
      target: const NotifyTarget.student(id: 's1', name: 'Asha Rao'),
    ),
    act: (bloc) => bloc.add(const SendNotificationStarted()),
    expect: () => [const SendNotificationLoading(), const SendNotificationEditing(SendOptions())],
    verify: (_) => verifyNever(() => announcements.audiences()),
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'says why what it offers could not be read',
    build: () {
      when(() => announcements.audiences()).thenThrow(const ApiFailure.network());
      return build();
    },
    act: (bloc) => bloc.add(const SendNotificationStarted()),
    expect: () => [const SendNotificationLoading(), const SendNotificationLoadFailed(ApiFailure.network())],
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'sends the announcement and says how many people it goes to',
    build: () {
      when(() => announcements.send(any(), idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) async => sent);
      return build(newKey: () => 'key-1');
    },
    seed: () => const SendNotificationEditing(SendOptions()),
    act: (bloc) => bloc.add(const SendNotificationSubmitted(written)),
    expect: () => [const SendNotificationEditing(SendOptions(), sending: true), const SendNotificationSent(sent)],
    verify: (_) => verify(() => announcements.send(written, idempotencyKey: 'key-1')).called(1),
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'a title, a text and a section left empty are named before anything is sent',
    build: build,
    seed: () => const SendNotificationEditing(SendOptions()),
    act: (bloc) => bloc.add(
      const SendNotificationSubmitted(AnnouncementDraft(audience: AudienceType.section, title: '  ', body: '')),
    ),
    expect: () => [
      isA<SendNotificationEditing>().having(
        (state) => [for (final error in state.failure!.fieldErrors) error.field],
        'fields',
        ['title', 'body', 'targetSectionId'],
      ),
    ],
    verify: (_) => verifyNever(() => announcements.send(any(), idempotencyKey: any(named: 'idempotencyKey'))),
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'the same message tried again keeps its key, and a changed one gets a new one',
    build: () {
      var made = 0;
      var refused = 0;
      when(() => announcements.send(any(), idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) async {
        if (refused++ < 2) throw const ApiFailure.network();
        return sent;
      });
      return build(newKey: () => 'key-${++made}');
    },
    seed: () => const SendNotificationEditing(SendOptions()),
    act: (bloc) async {
      bloc
        ..add(const SendNotificationSubmitted(written))
        ..add(const SendNotificationSubmitted(written));
      await Future<void>.delayed(Duration.zero);
      bloc.add(const SendNotificationSubmitted(changed));
    },
    wait: const Duration(milliseconds: 20),
    verify: (_) {
      verify(() => announcements.send(written, idempotencyKey: 'key-1')).called(2);
      verify(() => announcements.send(changed, idempotencyKey: 'key-2')).called(1);
    },
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'spaces added around the text after a lost answer are the same message, sent with the same key and trimmed',
    build: () {
      var made = 0;
      var refused = 0;
      when(() => announcements.send(any(), idempotencyKey: any(named: 'idempotencyKey'))).thenAnswer((_) async {
        if (refused++ < 1) throw const ApiFailure.network();
        return sent;
      });
      return build(newKey: () => 'key-${++made}');
    },
    seed: () => const SendNotificationEditing(SendOptions()),
    act: (bloc) async {
      bloc.add(const SendNotificationSubmitted(written));
      await Future<void>.delayed(Duration.zero);
      bloc.add(
        const SendNotificationSubmitted(
          AnnouncementDraft(audience: AudienceType.all, title: ' Holiday ', body: 'Closed on Friday. '),
        ),
      );
    },
    wait: const Duration(milliseconds: 20),
    verify: (_) => verify(() => announcements.send(written, idempotencyKey: 'key-1')).called(2),
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'a refused send keeps the form open and says why',
    build: () {
      when(
        () => announcements.send(any(), idempotencyKey: any(named: 'idempotencyKey')),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'AUDIENCE_NOT_ALLOWED', message: 'x'));
      return build();
    },
    seed: () => const SendNotificationEditing(SendOptions()),
    act: (bloc) => bloc.add(const SendNotificationSubmitted(written)),
    expect: () => [
      const SendNotificationEditing(SendOptions(), sending: true),
      const SendNotificationEditing(
        SendOptions(),
        failure: ApiFailure(statusCode: 403, code: 'AUDIENCE_NOT_ALLOWED', message: 'x'),
      ),
    ],
  );

  blocTest<SendNotificationBloc, SendNotificationState>(
    'a second tap while one is on its way is ignored',
    build: build,
    seed: () => const SendNotificationEditing(SendOptions(), sending: true),
    act: (bloc) => bloc.add(const SendNotificationSubmitted(written)),
    expect: () => <SendNotificationState>[],
  );
}
