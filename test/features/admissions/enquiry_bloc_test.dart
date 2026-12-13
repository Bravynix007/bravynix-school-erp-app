import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/follow_up_bloc.dart';
import 'package:bravynix_school_erp/features/students/domain/student_prefill.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/admissions.dart';
import '../../helpers/mocks.dart';

const _down = ApiFailure(statusCode: 503, code: 'UNAVAILABLE', message: 'x');
const _gone = ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');
const _converted = ApiFailure(statusCode: 409, code: 'ENQUIRY_ALREADY_CONVERTED', message: 'x');
const _prefill = StudentPrefill(
  fromEnquiryId: 'q1',
  firstName: 'Asha',
  mobile: Phone(countryCode: '91', number: '9876543210'),
  academicYearId: 'y1',
  classId: 'k1',
);

void main() {
  late MockAdmissionsRepository admissions;

  setUpAll(() {
    registerFallbackValue(enquiry());
    registerFallbackValue(const FollowUpDraft(status: EnquiryStatus.visited));
  });
  setUp(() => admissions = MockAdmissionsRepository());

  group('EnquiryBloc', () {
    final admitted = enquiry(status: EnquiryStatus.admitted, canConvert: true);

    blocTest<EnquiryBloc, EnquiryState>(
      'reads the enquiry',
      build: () {
        when(() => admissions.enquiry('q1')).thenAnswer((_) async => enquiry());
        return EnquiryBloc(admissions, 'q1');
      },
      act: (bloc) => bloc.add(const EnquiryStarted()),
      expect: () => [const EnquiryLoading(), EnquiryShown(enquiry())],
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'says why it could not be read, and reads again on Try again',
      build: () {
        var calls = 0;
        when(() => admissions.enquiry('q1')).thenAnswer((_) async {
          if (calls++ == 0) throw _down;
          return enquiry();
        });
        return EnquiryBloc(admissions, 'q1');
      },
      act: (bloc) async {
        bloc.add(const EnquiryStarted());
        await bloc.stream.firstWhere((state) => state is EnquiryFailed);
        bloc.add(const EnquiryStarted());
      },
      expect: () => [
        const EnquiryLoading(),
        const EnquiryFailed(_down),
        const EnquiryLoading(),
        EnquiryShown(enquiry()),
      ],
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'keeps the enquiry on screen while it is read again, even when that read fails',
      build: () {
        when(() => admissions.enquiry('q1')).thenThrow(_down);
        return EnquiryBloc(admissions, 'q1');
      },
      seed: () => EnquiryShown(enquiry()),
      act: (bloc) => bloc.add(const EnquiryStarted()),
      expect: () => <EnquiryState>[],
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'reads the student draft of an Admitted enquiry and hands it over once',
      build: () {
        when(() => admissions.studentDraft('q1')).thenAnswer((_) async => _prefill);
        return EnquiryBloc(admissions, 'q1');
      },
      seed: () => EnquiryShown(admitted),
      act: (bloc) async {
        bloc.add(const EnquiryConvertRequested());
        await bloc.stream.firstWhere((state) => state is EnquiryShown && state.prefill != null);
        bloc.add(const EnquiryPrefillTaken());
      },
      expect: () => [
        EnquiryShown(admitted, converting: true),
        EnquiryShown(admitted, prefill: _prefill),
        EnquiryShown(admitted),
      ],
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'says why the draft was refused, and keeps the enquiry',
      build: () {
        when(() => admissions.studentDraft('q1')).thenThrow(_converted);
        return EnquiryBloc(admissions, 'q1');
      },
      seed: () => EnquiryShown(admitted),
      act: (bloc) => bloc.add(const EnquiryConvertRequested()),
      expect: () => [
        EnquiryShown(admitted, converting: true),
        EnquiryShown(admitted, failure: _converted),
      ],
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'reads no draft for an enquiry that cannot be converted, or while one is being read',
      build: () => EnquiryBloc(admissions, 'q1'),
      seed: () => EnquiryShown(enquiry()),
      act: (bloc) => bloc.add(const EnquiryConvertRequested()),
      expect: () => <EnquiryState>[],
      verify: (_) => verifyNever(() => admissions.studentDraft(any())),
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'sends nothing for a second Convert while the draft is on its way',
      build: () => EnquiryBloc(admissions, 'q1'),
      seed: () => EnquiryShown(admitted, converting: true),
      act: (bloc) => bloc.add(const EnquiryConvertRequested()),
      expect: () => <EnquiryState>[],
      verify: (_) => verifyNever(() => admissions.studentDraft(any())),
    );

    blocTest<EnquiryBloc, EnquiryState>(
      'an enquiry that is gone says so',
      build: () {
        when(() => admissions.enquiry('q1')).thenThrow(_gone);
        return EnquiryBloc(admissions, 'q1');
      },
      act: (bloc) => bloc.add(const EnquiryStarted()),
      expect: () => [const EnquiryLoading(), const EnquiryFailed(_gone)],
    );
  });

  group('FollowUpBloc', () {
    FollowUpBloc build({Enquiry? of}) => FollowUpBloc(admissions, of ?? enquiry(), today: '2026-12-09');

    test('starts on the status the enquiry has and the date it has, if that is not past', () {
      expect(build().state, const FollowUpEditing(EnquiryStatus.interested, followUpDate: '2026-12-20'));
      // An old date would only be refused, so it is let go.
      expect(
        build(of: enquiry(followUpDate: '2026-12-01')).state,
        const FollowUpEditing(EnquiryStatus.interested),
      );
      expect(
        build(of: enquiry(followUpDate: '2026-12-09')).state,
        const FollowUpEditing(EnquiryStatus.interested, followUpDate: '2026-12-09'),
      );
    });

    blocTest<FollowUpBloc, FollowUpState>(
      'asks for a date while the status is open only',
      build: build,
      act: (bloc) => bloc
        ..add(const FollowUpStatusChosen(EnquiryStatus.admitted))
        ..add(const FollowUpStatusChosen(EnquiryStatus.visited)),
      verify: (bloc) {
        expect((bloc.state as FollowUpEditing).asksForDate, isTrue);
        expect(const FollowUpEditing(EnquiryStatus.admitted).asksForDate, isFalse);
        expect(const FollowUpEditing(EnquiryStatus.notInterested).asksForDate, isFalse);
        expect(const FollowUpEditing(EnquiryStatus.closed).asksForDate, isFalse);
      },
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'records the follow-up with the status, the date and the remark trimmed, and says it was saved',
      build: () {
        when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry(status: EnquiryStatus.visited));
        return build();
      },
      act: (bloc) => bloc
        ..add(const FollowUpStatusChosen(EnquiryStatus.visited))
        ..add(const FollowUpDateChosen('2026-12-30'))
        ..add(const FollowUpSubmitted('  Visit on Friday  ')),
      expect: () => [
        const FollowUpEditing(EnquiryStatus.visited, followUpDate: '2026-12-20'),
        const FollowUpEditing(EnquiryStatus.visited, followUpDate: '2026-12-30'),
        const FollowUpEditing(EnquiryStatus.visited, followUpDate: '2026-12-30', saving: true),
        FollowUpSaved(enquiry(status: EnquiryStatus.visited)),
      ],
      verify: (_) => verify(
        () => admissions.followUp(
          enquiry(),
          const FollowUpDraft(status: EnquiryStatus.visited, followUpDate: '2026-12-30', remarks: 'Visit on Friday'),
        ),
      ).called(1),
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'sends no date for an ended enquiry, and no remark when there is none',
      build: () {
        when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry(status: EnquiryStatus.closed));
        return build();
      },
      act: (bloc) => bloc
        ..add(const FollowUpStatusChosen(EnquiryStatus.closed))
        ..add(const FollowUpSubmitted('   ')),
      verify: (_) => verify(
        () => admissions.followUp(enquiry(), const FollowUpDraft(status: EnquiryStatus.closed)),
      ).called(1),
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'clears the date and the remark the enquiry had when the person took them away',
      build: () {
        when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry());
        return build(of: enquiry(remarks: 'Call after lunch'));
      },
      act: (bloc) => bloc
        ..add(const FollowUpDateChosen(null))
        ..add(const FollowUpSubmitted('  ')),
      verify: (_) => verify(
        () => admissions.followUp(
          enquiry(remarks: 'Call after lunch'),
          const FollowUpDraft(status: EnquiryStatus.interested, clearsFollowUpDate: true, clearsRemarks: true),
        ),
      ).called(1),
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'clears nothing for an ended enquiry, whose date the server clears itself, or when the enquiry held none',
      build: () {
        when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry());
        return build(of: enquiry(followUpDate: null));
      },
      act: (bloc) => bloc.add(const FollowUpSubmitted('')),
      verify: (_) => verify(
        () => admissions.followUp(
          enquiry(followUpDate: null),
          const FollowUpDraft(status: EnquiryStatus.interested),
        ),
      ).called(1),
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'an ended status does not send the date as cleared',
      build: () {
        when(() => admissions.followUp(any(), any())).thenAnswer((_) async => enquiry(status: EnquiryStatus.closed));
        return build();
      },
      act: (bloc) => bloc
        ..add(const FollowUpStatusChosen(EnquiryStatus.closed))
        ..add(const FollowUpSubmitted('')),
      verify: (_) => verify(
        () => admissions.followUp(enquiry(), const FollowUpDraft(status: EnquiryStatus.closed)),
      ).called(1),
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'refuses a date before today and a remark that is too long before sending anything',
      build: build,
      act: (bloc) => bloc
        ..add(const FollowUpDateChosen('2026-12-08'))
        ..add(FollowUpSubmitted('x' * (maxFollowUpRemarks + 1))),
      verify: (bloc) {
        final failure = (bloc.state as FollowUpEditing).failure!;
        expect(failure.fieldError('followUpDate')?.code, 'OUT_OF_RANGE');
        expect(failure.fieldError('remarks')?.code, 'TOO_LONG');
        verifyNever(() => admissions.followUp(any(), any()));
      },
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'says why a follow-up was refused, and lets it be sent again',
      build: () {
        when(() => admissions.followUp(any(), any())).thenThrow(_converted);
        return build();
      },
      act: (bloc) => bloc.add(const FollowUpSubmitted('')),
      expect: () => [
        const FollowUpEditing(EnquiryStatus.interested, followUpDate: '2026-12-20', saving: true),
        const FollowUpEditing(EnquiryStatus.interested, followUpDate: '2026-12-20', failure: _converted),
      ],
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'sends nothing for a second Save while one is on its way',
      build: build,
      seed: () => const FollowUpEditing(EnquiryStatus.interested, saving: true),
      act: (bloc) => bloc.add(const FollowUpSubmitted('')),
      expect: () => <FollowUpState>[],
      verify: (_) => verifyNever(() => admissions.followUp(any(), any())),
    );

    blocTest<FollowUpBloc, FollowUpState>(
      'a status chosen clears the last refusal, and the choices wait while Save is going',
      build: build,
      seed: () => const FollowUpEditing(EnquiryStatus.interested, failure: _converted),
      act: (bloc) => bloc.add(const FollowUpStatusChosen(EnquiryStatus.visited)),
      expect: () => [const FollowUpEditing(EnquiryStatus.visited)],
    );
  });
}
