import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/bloc/grade_band_form_bloc.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/bloc/grade_bands_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/grade_bands.dart';
import '../../helpers/mocks.dart';

const _overlap = ApiFailure(statusCode: 409, code: 'GRADE_BAND_OVERLAP', message: 'x');

void main() {
  late MockGradeBandsRepository repository;
  setUp(() => repository = MockGradeBandsRepository());

  group('GradeBandsBloc', () {
    GradeBandsBloc build() => GradeBandsBloc(repository, 'i1');

    blocTest<GradeBandsBloc, ListState<GradeBand>>(
      'loads the bands of its Institution',
      build: build,
      setUp: () => when(() => repository.bands('i1')).thenAnswer((_) async => [topBand, lowBand]),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<GradeBand>(),
        const ListLoaded<GradeBand>([topBand, lowBand]),
      ],
    );

    blocTest<GradeBandsBloc, ListState<GradeBand>>(
      'keeps the failure for the screen',
      build: build,
      setUp: () => when(() => repository.bands('i1')).thenThrow(const ApiFailure.network()),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [const ListLoading<GradeBand>(), const ListFailed<GradeBand>(ApiFailure.network())],
    );

    blocTest<GradeBandsBloc, ListState<GradeBand>>(
      'deactivates a band, then reads the bands again',
      build: build,
      setUp: () {
        var gone = false;
        when(() => repository.bands('i1')).thenAnswer((_) async => gone ? [topBand] : [topBand, lowBand]);
        when(() => repository.deactivate('g2')).thenAnswer((_) async => gone = true);
      },
      act: (bloc) async {
        bloc.add(const ListRequested());
        await bloc.stream.firstWhere((state) => state is ListLoaded<GradeBand>);
        bloc.add(const GradeBandDeactivated(lowBand));
      },
      skip: 2,
      expect: () => [
        const ListLoaded<GradeBand>([topBand, lowBand], busyId: 'g2'),
        const ListLoaded<GradeBand>([topBand], changed: lowBand),
      ],
    );

    blocTest<GradeBandsBloc, ListState<GradeBand>>(
      'keeps the bands and says why when a deactivation is refused',
      build: build,
      setUp: () {
        when(() => repository.bands('i1')).thenAnswer((_) async => [topBand, lowBand]);
        when(() => repository.deactivate('g1'))
            .thenThrow(const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'));
      },
      act: (bloc) async {
        bloc.add(const ListRequested());
        await bloc.stream.firstWhere((state) => state is ListLoaded<GradeBand>);
        bloc.add(const GradeBandDeactivated(topBand));
      },
      skip: 2,
      expect: () => [
        const ListLoaded<GradeBand>([topBand, lowBand], busyId: 'g1'),
        const ListLoaded<GradeBand>(
          [topBand, lowBand],
          actionFailure: ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'),
        ),
      ],
      verify: (_) => verify(() => repository.bands('i1')).called(2),
    );
  });

  group('GradeBandFormBloc', () {
    const fields = GradeBandFields(
      name: ' A1 ',
      minPercentage: '91',
      maxPercentage: '100',
      gradePoint: '10',
      description: ' Outstanding ',
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'adds a band with the numbers read and the text trimmed',
      build: () => GradeBandFormBloc(repository, 'i1'),
      setUp: () => when(
        () => repository.create(
          'i1',
          name: 'A1',
          minPercentage: 91,
          maxPercentage: 100,
          gradePoint: 10,
          description: 'Outstanding',
        ),
      ).thenAnswer((_) async => topBand),
      act: (bloc) => bloc.add(const GradeBandFormSubmitted(fields)),
      expect: () => [const GradeBandFormEditing(saving: true), const GradeBandFormSaved(topBand)],
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'leaves an empty grade point and description out',
      build: () => GradeBandFormBloc(repository, 'i1'),
      setUp: () => when(
        () => repository.create('i1', name: 'B2', minPercentage: 60.5, maxPercentage: 70.99),
      ).thenAnswer((_) async => lowBand),
      act: (bloc) => bloc.add(
        const GradeBandFormSubmitted(
          GradeBandFields(name: 'B2', minPercentage: '60.5', maxPercentage: '70.99', gradePoint: ' ', description: ' '),
        ),
      ),
      expect: () => [const GradeBandFormEditing(saving: true), const GradeBandFormSaved(lowBand)],
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'changes the band it was opened on, with the version it read, clearing what was emptied',
      build: () => GradeBandFormBloc(repository, 'i1', existing: topBand),
      setUp: () => when(
        () => repository.update(topBand, name: 'A1', minPercentage: 90, maxPercentage: 100),
      ).thenAnswer((_) async => topBand),
      act: (bloc) => bloc.add(
        const GradeBandFormSubmitted(
          GradeBandFields(name: 'A1', minPercentage: '90', maxPercentage: '100', gradePoint: '', description: ''),
        ),
      ),
      expect: () => [const GradeBandFormEditing(saving: true), const GradeBandFormSaved(topBand)],
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'sends a second Save while the first is on its way once only',
      build: () => GradeBandFormBloc(repository, 'i1'),
      setUp: () =>
          when(
            () => repository.create(
              'i1',
              name: 'A1',
              minPercentage: 91,
              maxPercentage: 100,
              gradePoint: 10,
              description: 'Outstanding',
            ),
          ).thenAnswer((_) async {
            await Future<void>.delayed(const Duration(milliseconds: 10));
            return topBand;
          }),
      act: (bloc) {
        bloc
          ..add(const GradeBandFormSubmitted(fields))
          ..add(const GradeBandFormSubmitted(fields));
      },
      wait: const Duration(milliseconds: 50),
      expect: () => [const GradeBandFormEditing(saving: true), const GradeBandFormSaved(topBand)],
      verify: (_) => verify(
        () => repository.create(
          'i1',
          name: 'A1',
          minPercentage: 91,
          maxPercentage: 100,
          gradePoint: 10,
          description: 'Outstanding',
        ),
      ).called(1),
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'refuses a percentage over 100, a highest below the lowest and a grade point over 10, without the server',
      build: () => GradeBandFormBloc(repository, 'i1'),
      act: (bloc) => bloc
        ..add(
          const GradeBandFormSubmitted(
            GradeBandFields(name: 'A1', minPercentage: '90', maxPercentage: '100.5', gradePoint: '', description: ''),
          ),
        )
        ..add(
          const GradeBandFormSubmitted(
            GradeBandFields(
              name: 'A1',
              minPercentage: '101',
              maxPercentage: '100.5',
              gradePoint: '10.5',
              description: '',
            ),
          ),
        )
        ..add(
          const GradeBandFormSubmitted(
            GradeBandFields(name: 'A1', minPercentage: '60', maxPercentage: '59.99', gradePoint: '', description: ''),
          ),
        ),
      expect: () => [
        isA<GradeBandFormEditing>().having(
          (state) => state.failure?.fieldErrors.map((error) => '${error.field}:${error.code}').toList(),
          'fields',
          ['maxPercentage:OUT_OF_RANGE'],
        ),
        isA<GradeBandFormEditing>().having(
          (state) => state.failure?.fieldErrors.map((error) => '${error.field}:${error.code}').toList(),
          'fields',
          ['minPercentage:OUT_OF_RANGE', 'maxPercentage:OUT_OF_RANGE', 'gradePoint:OUT_OF_RANGE'],
        ),
        isA<GradeBandFormEditing>().having(
          (state) => state.failure?.fieldErrors.map((error) => '${error.field}:${error.code}').toList(),
          'fields',
          ['maxPercentage:OUT_OF_RANGE'],
        ),
      ],
      verify: (_) => verifyNever(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          minPercentage: any(named: 'minPercentage'),
          maxPercentage: any(named: 'maxPercentage'),
        ),
      ),
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'takes 0 to 100 and a grade point up to 10, with a highest equal to the lowest',
      build: () => GradeBandFormBloc(repository, 'i1'),
      setUp: () => when(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          minPercentage: any(named: 'minPercentage'),
          maxPercentage: any(named: 'maxPercentage'),
          gradePoint: any(named: 'gradePoint'),
          description: any(named: 'description'),
        ),
      ).thenAnswer((_) async => topBand),
      act: (bloc) => bloc.add(
        const GradeBandFormSubmitted(
          GradeBandFields(name: 'A1', minPercentage: '100', maxPercentage: '100', gradePoint: '10', description: ''),
        ),
      ),
      expect: () => [const GradeBandFormEditing(saving: true), const GradeBandFormSaved(topBand)],
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'names what is missing or not a number without asking the server',
      build: () => GradeBandFormBloc(repository, 'i1'),
      act: (bloc) => bloc
        ..add(
          const GradeBandFormSubmitted(
            GradeBandFields(name: ' ', minPercentage: '', maxPercentage: '.', gradePoint: '.', description: ''),
          ),
        ),
      expect: () => [
        isA<GradeBandFormEditing>().having(
          (state) => state.failure?.fieldErrors.map((error) => '${error.field}:${error.code}').toList(),
          'fields',
          ['name:REQUIRED', 'minPercentage:REQUIRED', 'maxPercentage:INVALID_NUMBER', 'gradePoint:INVALID_NUMBER'],
        ),
      ],
      verify: (_) => verifyNever(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          minPercentage: any(named: 'minPercentage'),
          maxPercentage: any(named: 'maxPercentage'),
        ),
      ),
    );

    blocTest<GradeBandFormBloc, GradeBandFormState>(
      'keeps the form, with the refusal, so it can be fixed and sent again',
      build: () => GradeBandFormBloc(repository, 'i1'),
      setUp: () => when(
        () => repository.create(
          any(),
          name: any(named: 'name'),
          minPercentage: any(named: 'minPercentage'),
          maxPercentage: any(named: 'maxPercentage'),
          gradePoint: any(named: 'gradePoint'),
          description: any(named: 'description'),
        ),
      ).thenThrow(_overlap),
      act: (bloc) => bloc.add(const GradeBandFormSubmitted(fields)),
      expect: () => [const GradeBandFormEditing(saving: true), const GradeBandFormEditing(failure: _overlap)],
    );
  });
}
