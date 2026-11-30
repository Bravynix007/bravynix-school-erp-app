import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/student_results_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/results.dart';

void main() {
  late MockResultsRepository repository;
  setUp(() => repository = MockResultsRepository());

  StudentResultsBloc build() => StudentResultsBloc(repository, 's1');

  blocTest<StudentResultsBloc, ListState<ResultCard>>(
    'reads the results of the current year',
    build: build,
    setUp: () =>
        when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard, liveCard])),
    act: (bloc) => bloc.add(const ListRequested()),
    expect: () => [
      const ListLoading<ResultCard>(),
      const ListLoaded<ResultCard>([publishedCard, liveCard]),
    ],
    // The years to choose among come with the cards, for a parent as for staff.
    verify: (bloc) => expect(bloc.years, resultYears),
  );

  blocTest<StudentResultsBloc, ListState<ResultCard>>(
    'reads the year chosen, and the current one again when none is',
    build: build,
    setUp: () {
      when(() => repository.studentResults('s1')).thenAnswer((_) async => resultsOf([publishedCard]));
      when(() => repository.studentResults('s1', academicYearId: 'y0')).thenAnswer((_) async => resultsOf([]));
    },
    act: (bloc) async {
      bloc.add(const ResultYearChosen('y0'));
      await bloc.stream.firstWhere((state) => state is ListLoaded<ResultCard>);
      bloc.add(const ResultYearChosen(null));
    },
    expect: () => [
      const ListLoading<ResultCard>(),
      const ListLoaded<ResultCard>([]),
      const ListLoading<ResultCard>(),
      const ListLoaded<ResultCard>([publishedCard]),
    ],
    verify: (bloc) => expect(bloc.yearId, isNull),
  );

  blocTest<StudentResultsBloc, ListState<ResultCard>>(
    'keeps the refusal, to try again',
    build: build,
    setUp: () => when(() => repository.studentResults('s1')).thenAnswer(
      (_) async => throw const ApiFailure(statusCode: 422, code: 'CURRENT_YEAR_REQUIRED', message: 'x'),
    ),
    act: (bloc) => bloc.add(const ListRequested()),
    expect: () => [
      const ListLoading<ResultCard>(),
      const ListFailed<ResultCard>(ApiFailure(statusCode: 422, code: 'CURRENT_YEAR_REQUIRED', message: 'x')),
    ],
  );
}
