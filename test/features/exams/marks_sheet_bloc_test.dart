import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/marks_sheets.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockMarksSheetsRepository repository;
  setUpAll(() => registerFallbackValue(<MarkLine>[]));
  setUp(() => repository = MockMarksSheetsRepository());

  MarksSheetBloc build() => MarksSheetBloc(repository, 'p1');

  const typed = [
    MarkEntry(enrolmentId: 'n1', marks: '40', isAbsent: false),
    MarkEntry(enrolmentId: 'n2', marks: '', isAbsent: true),
    MarkEntry(enrolmentId: 'n3', marks: '87.5', isAbsent: false),
  ];
  const typedLines = [
    MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40),
    MarkLine(enrolmentId: 'n2', isAbsent: true),
    MarkLine(enrolmentId: 'n3', isAbsent: false, marks: 87.5),
  ];

  /// What the bloc says under the students for [failure]: `field:code`.
  Matcher refusing(List<String> fields) => isA<MarksSheetReady>().having(
    (state) => state.failure?.fieldErrors.map((error) => '${error.field}:${error.code}').toList(),
    'fields',
    fields,
  );

  group('reading', () {
    blocTest<MarksSheetBloc, MarksSheetState>(
      'reads the sheet of the paper',
      build: build,
      setUp: () => when(() => repository.sheet('p1')).thenAnswer((_) async => notStarted),
      act: (bloc) => bloc.add(const MarksSheetRequested()),
      expect: () => [const MarksSheetLoading(), const MarksSheetReady(notStarted)],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'keeps the refusal, to try again',
      build: build,
      setUp: () => when(() => repository.sheet('p1')).thenThrow(
        const ApiFailure(statusCode: 403, code: 'NOT_ASSIGNED', message: 'x'),
      ),
      act: (bloc) => bloc.add(const MarksSheetRequested()),
      expect: () => [
        const MarksSheetLoading(),
        const MarksSheetFailed(ApiFailure(statusCode: 403, code: 'NOT_ASSIGNED', message: 'x')),
      ],
    );
  });

  group('saving a draft', () {
    blocTest<MarksSheetBloc, MarksSheetState>(
      'creates the Draft on the first save, with no version, Absent as no marks',
      build: build,
      seed: () => const MarksSheetReady(notStarted),
      setUp: () => when(
        () => repository.save('p1', lines: typedLines),
      ).thenAnswer((_) async => sheetOf(SheetStatus.draft)),
      act: (bloc) => bloc.add(const MarksSaveRequested(typed)),
      expect: () => [
        const MarksSheetReady(notStarted, work: MarksWork.saving),
        MarksSheetReady(sheetOf(SheetStatus.draft), notice: MarksNotice.saved),
      ],
      verify: (_) => verify(() => repository.save('p1', lines: typedLines)).called(1),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'sends back the remark on a line, whether the student is marked or Absent, so a save does not wipe it',
      build: build,
      seed: () => MarksSheetReady(
        sheetOf(
          SheetStatus.draft,
          version: 4,
          lines: const [
            MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40, remarks: 'Re-checked'),
            MarkLine(enrolmentId: 'n2', isAbsent: true, remarks: 'Medical leave'),
          ],
        ),
      ),
      setUp: () => when(
        () => repository.save('p1', lines: any(named: 'lines'), version: 4),
      ).thenAnswer((_) async => sheetOf(SheetStatus.draft, version: 5)),
      act: (bloc) => bloc.add(const MarksSaveRequested(typed)),
      verify: (_) => verify(
        () => repository.save(
          'p1',
          lines: const [
            MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 40, remarks: 'Re-checked'),
            MarkLine(enrolmentId: 'n2', isAbsent: true, remarks: 'Medical leave'),
            MarkLine(enrolmentId: 'n3', isAbsent: false, marks: 87.5),
          ],
          version: 4,
        ),
      ).called(1),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'saves a correction of a Submitted sheet without submitting it again',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3)),
      setUp: () => when(
        () => repository.save('p1', lines: typedLines, version: 3),
      ).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 4)),
      act: (bloc) => bloc.add(const MarksSaveRequested(typed)),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3), work: MarksWork.saving),
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 4), notice: MarksNotice.saved),
      ],
      verify: (_) => verifyNever(() => repository.submit(any(), any())),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'does not save a correction of a Submitted sheet that leaves a student without marks, as the server would refuse it',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3)),
      act: (bloc) => bloc.add(
        const MarksSaveRequested([
          MarkEntry(enrolmentId: 'n1', marks: '40', isAbsent: false),
          MarkEntry(enrolmentId: 'n2', marks: '', isAbsent: true),
          MarkEntry(enrolmentId: 'n3', marks: '', isAbsent: false),
        ]),
      ),
      expect: () => [
        refusing(['mark.n3:REQUIRED']),
      ],
      verify: (_) => verifyNever(
        () => repository.save(
          any(),
          lines: any(named: 'lines'),
          version: any(named: 'version'),
        ),
      ),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'sends the version it read on a later save, and leaves a student with nothing typed out',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft, version: 4)),
      setUp: () => when(
        () => repository.save('p1', lines: any(named: 'lines'), version: 4),
      ).thenAnswer((_) async => sheetOf(SheetStatus.draft, version: 5)),
      act: (bloc) => bloc.add(
        const MarksSaveRequested([
          MarkEntry(enrolmentId: 'n1', marks: '41', isAbsent: false),
          MarkEntry(enrolmentId: 'n2', marks: '', isAbsent: false),
          MarkEntry(enrolmentId: 'n3', marks: '', isAbsent: false),
        ]),
      ),
      expect: () => [
        isA<MarksSheetReady>().having((state) => state.work, 'work', MarksWork.saving),
        isA<MarksSheetReady>().having((state) => state.sheet.info!.version, 'version', 5),
      ],
      verify: (_) => verify(
        () => repository.save('p1', lines: const [MarkLine(enrolmentId: 'n1', isAbsent: false, marks: 41)], version: 4),
      ).called(1),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'refuses marks that are not a number or above the most, without asking the server, and takes the most itself',
      build: build,
      seed: () => const MarksSheetReady(notStarted),
      setUp: () => when(
        () => repository.save('p1', lines: any(named: 'lines')),
      ).thenAnswer((_) async => sheetOf(SheetStatus.draft)),
      act: (bloc) => bloc
        ..add(
          const MarksSaveRequested([
            MarkEntry(enrolmentId: 'n1', marks: '.', isAbsent: false),
            MarkEntry(enrolmentId: 'n2', marks: '100.5', isAbsent: false),
            MarkEntry(enrolmentId: 'n3', marks: '100', isAbsent: false),
          ]),
        )
        ..add(
          const MarksSaveRequested([MarkEntry(enrolmentId: 'n3', marks: '100', isAbsent: false)]),
        ),
      expect: () => [
        refusing(['mark.n1:INVALID_NUMBER', 'mark.n2:MARKS_ABOVE_MAX']),
        const MarksSheetReady(notStarted, work: MarksWork.saving),
        isA<MarksSheetReady>().having((state) => state.notice, 'notice', MarksNotice.saved),
      ],
      verify: (_) => verify(() => repository.save('p1', lines: any(named: 'lines'))).called(1),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'says there is nothing to save when no student has marks or is Absent, without asking the server',
      build: build,
      seed: () => const MarksSheetReady(notStarted),
      act: (bloc) => bloc.add(
        const MarksSaveRequested([MarkEntry(enrolmentId: 'n1', marks: ' ', isAbsent: false)]),
      ),
      expect: () => [
        isA<MarksSheetReady>().having((state) => state.failure?.code, 'code', MarksSheetBloc.noMarksCode),
      ],
      verify: (_) => verifyNever(() => repository.save(any(), lines: any(named: 'lines'))),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'shows a refusal under the student it names, by the line it was sent as',
      build: build,
      seed: () => const MarksSheetReady(notStarted),
      setUp: () => when(() => repository.save('p1', lines: any(named: 'lines'))).thenThrow(
        const ApiFailure(
          statusCode: 422,
          code: 'MARKS_ABOVE_MAX',
          message: 'x',
          fieldErrors: [FieldError(field: 'lines[1].obtainedMarks', code: 'MARKS_ABOVE_MAX', message: 'x')],
        ),
      ),
      // n2 is left out, so the second line sent is n3.
      act: (bloc) => bloc.add(
        const MarksSaveRequested([
          MarkEntry(enrolmentId: 'n1', marks: '40', isAbsent: false),
          MarkEntry(enrolmentId: 'n2', marks: '', isAbsent: false),
          MarkEntry(enrolmentId: 'n3', marks: '90', isAbsent: false),
        ]),
      ),
      expect: () => [
        const MarksSheetReady(notStarted, work: MarksWork.saving),
        refusing(['mark.n3:MARKS_ABOVE_MAX']),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'keeps a refusal that names no line as it came, with the sheet it had',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft)),
      setUp: () => when(() => repository.save('p1', lines: any(named: 'lines'), version: 1)).thenThrow(
        const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'),
      ),
      act: (bloc) => bloc.add(const MarksSaveRequested(typed)),
      expect: () => [
        isA<MarksSheetReady>().having((state) => state.work, 'work', MarksWork.saving),
        MarksSheetReady(
          sheetOf(SheetStatus.draft),
          failure: const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'),
        ),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'takes a second save while the first is on its way once only',
      build: build,
      seed: () => const MarksSheetReady(notStarted),
      setUp: () => when(() => repository.save('p1', lines: any(named: 'lines'))).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return sheetOf(SheetStatus.draft);
      }),
      act: (bloc) => bloc
        ..add(const MarksSaveRequested(typed))
        ..add(const MarksSaveRequested(typed)),
      wait: const Duration(milliseconds: 50),
      verify: (_) => verify(() => repository.save('p1', lines: any(named: 'lines'))).called(1),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'changes nothing on a sheet that is Locked or Cancelled',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.locked)),
      act: (bloc) => bloc
        ..add(const MarksSaveRequested(typed))
        ..add(const MarksSubmitRequested(typed)),
      expect: () => <MarksSheetState>[],
      verify: (_) => verifyNever(() => repository.save(any(), lines: any(named: 'lines'))),
    );
  });

  group('correcting a Submitted sheet', () {
    blocTest<MarksSheetBloc, MarksSheetState>(
      'saves the corrections and stays Submitted',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3)),
      setUp: () => when(
        () => repository.save('p1', lines: typedLines, version: 3),
      ).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 4)),
      act: (bloc) => bloc.add(const MarksSaveRequested(typed)),
      expect: () => [
        isA<MarksSheetReady>().having((state) => state.work, 'work', MarksWork.saving),
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 4), notice: MarksNotice.saved),
      ],
      verify: (_) => verifyNever(() => repository.submit(any(), any())),
    );
  });

  group('submitting', () {
    blocTest<MarksSheetBloc, MarksSheetState>(
      'saves what is typed, then submits the sheet with the version that save gave',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft, version: 2)),
      setUp: () {
        when(
          () => repository.save('p1', lines: typedLines, version: 2),
        ).thenAnswer((_) async => sheetOf(SheetStatus.draft, version: 3));
        when(() => repository.submit('m1', 3)).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 4));
      },
      act: (bloc) => bloc.add(const MarksSubmitRequested(typed)),
      expect: () => [
        isA<MarksSheetReady>().having((state) => state.work, 'work', MarksWork.submitting),
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 4), notice: MarksNotice.submitted),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'asks every student to be marked first, naming those left, without asking the server',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft)),
      act: (bloc) => bloc.add(
        const MarksSubmitRequested([
          MarkEntry(enrolmentId: 'n1', marks: '40', isAbsent: false),
          MarkEntry(enrolmentId: 'n2', marks: '', isAbsent: false),
          MarkEntry(enrolmentId: 'n3', marks: ' ', isAbsent: false),
        ]),
      ),
      expect: () => [
        refusing(['mark.n2:REQUIRED', 'mark.n3:REQUIRED']),
      ],
      verify: (_) {
        verifyNever(
          () => repository.save(
            any(),
            lines: any(named: 'lines'),
            version: any(named: 'version'),
          ),
        );
        verifyNever(() => repository.submit(any(), any()));
      },
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'keeps the save that went through when the submit is refused, so the next try sends its version',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft, version: 2)),
      setUp: () {
        when(
          () => repository.save('p1', lines: typedLines, version: 2),
        ).thenAnswer((_) async => sheetOf(SheetStatus.draft, version: 3));
        when(() => repository.submit('m1', 3)).thenThrow(
          const ApiFailure(statusCode: 422, code: 'MARKS_INCOMPLETE', message: 'x', details: {'missing': 1}),
        );
      },
      act: (bloc) => bloc.add(const MarksSubmitRequested(typed)),
      expect: () => [
        isA<MarksSheetReady>().having((state) => state.work, 'work', MarksWork.submitting),
        isA<MarksSheetReady>()
            .having((state) => state.sheet.info!.version, 'version', 3)
            .having((state) => state.failure?.code, 'code', 'MARKS_INCOMPLETE')
            .having((state) => state.work, 'work', MarksWork.none),
      ],
    );
  });

  group('verifying', () {
    const refused = ApiFailure(statusCode: 409, code: 'INVALID_STATE', message: 'x');

    blocTest<MarksSheetBloc, MarksSheetState>(
      'locks a Submitted sheet with the version it read, and shows it Locked with who verified it',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3)),
      setUp: () => when(
        () => repository.lock('m1', 3),
      ).thenAnswer((_) async => sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair')),
      act: (bloc) => bloc.add(const MarksLockRequested()),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3), work: MarksWork.locking),
        MarksSheetReady(
          sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair'),
          notice: MarksNotice.locked,
        ),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'keeps the sheet as it was and says why when the lock is refused',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3)),
      setUp: () => when(() => repository.lock('m1', 3)).thenThrow(
        const ApiFailure(statusCode: 422, code: 'MARKS_INCOMPLETE', message: 'x', details: {'missing': 1}),
      ),
      act: (bloc) => bloc.add(const MarksLockRequested()),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3), work: MarksWork.locking),
        isA<MarksSheetReady>()
            .having((state) => state.failure?.code, 'code', 'MARKS_INCOMPLETE')
            .having((state) => state.sheet.info!.status, 'status', SheetStatus.submitted),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'does not lock a sheet that is not Submitted',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft)),
      act: (bloc) => bloc.add(const MarksLockRequested()),
      expect: () => <MarksSheetState>[],
      verify: (_) => verifyNever(() => repository.lock(any(), any())),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'does not lock a paper whose sheet is not started',
      build: build,
      seed: () => const MarksSheetReady(notStarted),
      act: (bloc) => bloc.add(const MarksLockRequested()),
      expect: () => <MarksSheetState>[],
      verify: (_) => verifyNever(() => repository.lock(any(), any())),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'cancels a Draft or Submitted sheet with the reason, then reads the paper again for its blank sheet',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3)),
      setUp: () {
        when(() => repository.cancel('m1', 3, 'Wrong paper')).thenAnswer((_) async => sheetOf(SheetStatus.cancelled));
        when(() => repository.sheet('p1')).thenAnswer((_) async => notStarted);
      },
      act: (bloc) => bloc.add(const MarksCancelRequested('Wrong paper')),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 3), work: MarksWork.cancelling),
        const MarksSheetLoading(),
        const MarksSheetReady(notStarted, notice: MarksNotice.cancelled),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'keeps the sheet when the cancel is refused, and reads nothing again',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft)),
      setUp: () => when(() => repository.cancel('m1', 1, 'Wrong paper')).thenThrow(refused),
      act: (bloc) => bloc.add(const MarksCancelRequested('Wrong paper')),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.draft), work: MarksWork.cancelling),
        MarksSheetReady(sheetOf(SheetStatus.draft), failure: refused),
      ],
      verify: (_) => verifyNever(() => repository.sheet(any())),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'says why the paper could not be read again after the cancel',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.draft)),
      setUp: () {
        when(() => repository.cancel('m1', 1, 'Wrong paper')).thenAnswer((_) async => sheetOf(SheetStatus.cancelled));
        when(() => repository.sheet('p1')).thenThrow(const ApiFailure.network());
      },
      act: (bloc) => bloc.add(const MarksCancelRequested('Wrong paper')),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.draft), work: MarksWork.cancelling),
        const MarksSheetLoading(),
        const MarksSheetFailed(ApiFailure.network()),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'does not cancel a Locked sheet',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.locked)),
      act: (bloc) => bloc.add(const MarksCancelRequested('Wrong paper')),
      expect: () => <MarksSheetState>[],
      verify: (_) => verifyNever(() => repository.cancel(any(), any(), any())),
    );
  });

  group('unlocking', () {
    blocTest<MarksSheetBloc, MarksSheetState>(
      'takes a Locked sheet back to Submitted with the reason and the version it read',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair')),
      setUp: () => when(
        () => repository.unlock('m1', 4, 'A mark was wrong'),
      ).thenAnswer((_) async => sheetOf(SheetStatus.submitted, version: 5)),
      act: (bloc) => bloc.add(const MarksUnlockRequested('A mark was wrong')),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.locked, version: 4, lockedBy: 'Priya Nair'), work: MarksWork.unlocking),
        MarksSheetReady(sheetOf(SheetStatus.submitted, version: 5), notice: MarksNotice.unlocked),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'keeps the sheet Locked and says why while the result is published',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.locked, version: 4)),
      setUp: () => when(
        () => repository.unlock('m1', 4, 'A mark was wrong'),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'RESULT_PUBLISHED', message: 'x')),
      act: (bloc) => bloc.add(const MarksUnlockRequested('A mark was wrong')),
      expect: () => [
        MarksSheetReady(sheetOf(SheetStatus.locked, version: 4), work: MarksWork.unlocking),
        isA<MarksSheetReady>()
            .having((state) => state.failure?.code, 'code', 'RESULT_PUBLISHED')
            .having((state) => state.sheet.info!.status, 'status', SheetStatus.locked),
      ],
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'does not unlock a sheet that is not Locked',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.submitted)),
      act: (bloc) => bloc.add(const MarksUnlockRequested('A mark was wrong')),
      expect: () => <MarksSheetState>[],
      verify: (_) => verifyNever(() => repository.unlock(any(), any(), any())),
    );

    blocTest<MarksSheetBloc, MarksSheetState>(
      'does nothing while another step is on its way',
      build: build,
      seed: () => MarksSheetReady(sheetOf(SheetStatus.locked), work: MarksWork.unlocking),
      act: (bloc) => bloc.add(const MarksUnlockRequested('A mark was wrong')),
      expect: () => <MarksSheetState>[],
      verify: (_) => verifyNever(() => repository.unlock(any(), any(), any())),
    );
  });
}
