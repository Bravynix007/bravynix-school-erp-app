import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_structure_form_bloc.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';
import '../../helpers/students.dart';

class _MockOptions extends Mock implements SectionOptionsSource;

const _fields = FeeFormFields(
  academicYearId: 'y1',
  classId: 'c1',
  categories: [FeeCategoryFields(name: 'Tuition', amount: '30000', discount: '2000')],
  instalmentDates: ['2026-06-15', '2026-11-15'],
);

const _draft = FeeStructureDraft(
  institutionId: 'i1',
  academicYearId: 'y1',
  classId: 'c1',
  applyTo: FeeApplyTo.wholeClass,
  categories: [FeeCategory(name: 'Tuition', amount: '30000.00', discountAmount: '2000.00')],
  instalmentDates: ['2026-06-15', '2026-11-15'],
);

const _exists = ApiFailure(statusCode: 409, code: 'FEE_STRUCTURE_EXISTS', message: 'x');

void main() {
  late MockFeesRepository repository;
  late _MockOptions options;
  setUpAll(() {
    registerFallbackValue(_draft);
    registerFallbackValue(<FeeCategory>[]);
    registerFallbackValue(<String>[]);
  });
  setUp(() {
    repository = MockFeesRepository();
    options = _MockOptions();
    when(() => options.read('i1')).thenAnswer((_) async => studentOptions);
  });

  FeeStructureFormBloc build({FeeStructure? existing}) =>
      FeeStructureFormBloc(repository, options, 'i1', existing: existing);

  group('FeeStructureFormBloc', () {
    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'reads the years, classes and sections to choose from',
      build: build,
      act: (bloc) => bloc.add(const FeeStructureFormStarted()),
      expect: () => [const FeeStructureFormLoading(), const FeeStructureFormEditing(studentOptions)],
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'keeps the failure when they cannot be read, and Try again reads them again',
      build: build,
      setUp: () => when(() => options.read('i1')).thenThrow(const ApiFailure.network()),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormFailed);
        when(() => options.read('i1')).thenAnswer((_) async => studentOptions);
        bloc.add(const FeeStructureFormStarted());
      },
      expect: () => [
        const FeeStructureFormLoading(),
        const FeeStructureFormFailed(ApiFailure.network()),
        const FeeStructureFormLoading(),
        const FeeStructureFormEditing(studentOptions),
      ],
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'adds a structure with the amounts written the way the API takes them',
      build: build,
      setUp: () => when(() => repository.add(_draft)).thenAnswer((_) async => feeStructure),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormEditing);
        bloc.add(const FeeStructureFormSubmitted(_fields));
      },
      skip: 2,
      expect: () => [
        const FeeStructureFormEditing(studentOptions, saving: true),
        const FeeStructureFormSaved(feeStructure),
      ],
      verify: (_) => verify(() => repository.add(_draft)).called(1),
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'sends the section only for a whole-section structure',
      build: build,
      setUp: () => when(() => repository.add(any())).thenAnswer((_) async => sectionFeeStructure),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormEditing);
        bloc.add(
          const FeeStructureFormSubmitted(
            FeeFormFields(
              academicYearId: 'y1',
              classId: 'c1',
              applyTo: FeeApplyTo.wholeSection,
              sectionId: 'e1',
              categories: [FeeCategoryFields(name: 'Tuition', amount: '38000')],
              instalmentDates: ['2026-06-15'],
            ),
          ),
        );
      },
      verify: (_) {
        final draft = verify(() => repository.add(captureAny())).captured.single as FeeStructureDraft;
        expect((draft.applyTo, draft.sectionId), (FeeApplyTo.wholeSection, 'e1'));
      },
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'keeps the form and says why when the structure is refused',
      build: build,
      setUp: () => when(() => repository.add(_draft)).thenThrow(_exists),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormEditing);
        bloc.add(const FeeStructureFormSubmitted(_fields));
      },
      skip: 2,
      expect: () => [
        const FeeStructureFormEditing(studentOptions, saving: true),
        const FeeStructureFormEditing(studentOptions, failure: _exists),
      ],
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'edits the structure it was opened on, keeping the IDs of its categories and sending the confirmation when given',
      build: () => build(existing: feeStructure),
      setUp: () => when(
        () => repository.edit(
          feeStructure,
          categories: any(named: 'categories'),
          instalmentDates: any(named: 'instalmentDates'),
          confirmAffectsPaidAccounts: any(named: 'confirmAffectsPaidAccounts'),
        ),
      ).thenAnswer((_) async => feeStructure),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormEditing);
        bloc.add(
          const FeeStructureFormSubmitted(
            FeeFormFields(
              categories: [FeeCategoryFields(id: 'k1', name: 'Tuition', amount: '30000')],
              instalmentDates: ['2026-06-15'],
            ),
            confirmAffectsPaidAccounts: true,
          ),
        );
      },
      verify: (_) {
        verifyNever(() => repository.add(any()));
        verify(
          () => repository.edit(
            feeStructure,
            categories: const [FeeCategory(id: 'k1', name: 'Tuition', amount: '30000.00')],
            instalmentDates: const ['2026-06-15'],
            confirmAffectsPaidAccounts: true,
          ),
        ).called(1);
      },
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'hands the failure to the form when an edit needs confirming, so it can ask',
      build: () => build(existing: feeStructure),
      setUp: () =>
          when(
            () => repository.edit(
              feeStructure,
              categories: any(named: 'categories'),
              instalmentDates: any(named: 'instalmentDates'),
              confirmAffectsPaidAccounts: any(named: 'confirmAffectsPaidAccounts'),
            ),
          ).thenThrow(
            const ApiFailure(
              statusCode: 409,
              code: 'CONFIRMATION_REQUIRED',
              message: 'x',
              details: {'paidAccountCount': 3},
            ),
          ),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormEditing);
        bloc.add(const FeeStructureFormSubmitted(_fields));
      },
      skip: 2,
      expect: () => [
        const FeeStructureFormEditing(studentOptions, saving: true),
        isA<FeeStructureFormEditing>().having(
          (state) => state.failure?.details['paidAccountCount'],
          'paidAccountCount',
          3,
        ),
      ],
    );

    blocTest<FeeStructureFormBloc, FeeStructureFormState>(
      'ignores a second save while one is on its way',
      build: build,
      setUp: () => when(() => repository.add(_draft)).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 20));
        return feeStructure;
      }),
      act: (bloc) async {
        bloc.add(const FeeStructureFormStarted());
        await bloc.stream.firstWhere((state) => state is FeeStructureFormEditing);
        bloc
          ..add(const FeeStructureFormSubmitted(_fields))
          ..add(const FeeStructureFormSubmitted(_fields));
      },
      wait: const Duration(milliseconds: 60),
      verify: (_) => verify(() => repository.add(_draft)).called(1),
    );
  });
}
