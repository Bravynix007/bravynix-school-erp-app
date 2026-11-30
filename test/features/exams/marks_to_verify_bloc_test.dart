import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_to_verify_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/marks_sheets.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockMarksSheetsRepository repository;
  setUpAll(() => registerFallbackValue(SheetStatus.draft));
  setUp(() => repository = MockMarksSheetsRepository());

  MarksToVerifyBloc build() => MarksToVerifyBloc(repository, 'i1');

  blocTest<MarksToVerifyBloc, ListState<SheetSummary>>(
    'lists the sheets submitted for checking until another status is chosen',
    build: build,
    setUp: () => when(
      () => repository.sheets('i1', status: SheetStatus.submitted),
    ).thenAnswer((_) async => [submittedMaths]),
    act: (bloc) => bloc.add(const ListRequested()),
    expect: () => [
      const ListLoading<SheetSummary>(),
      const ListLoaded<SheetSummary>([submittedMaths]),
    ],
    verify: (bloc) => expect(bloc.status, SheetStatus.submitted),
  );

  blocTest<MarksToVerifyBloc, ListState<SheetSummary>>(
    'reads the status chosen, and reads it again on a refresh',
    build: build,
    setUp: () => when(() => repository.sheets('i1', status: SheetStatus.locked)).thenAnswer((_) async => []),
    act: (bloc) async {
      bloc.add(const VerifyStatusChosen(SheetStatus.locked));
      await bloc.stream.firstWhere((state) => state is ListLoaded<SheetSummary>);
      bloc.add(const ListRequested());
    },
    expect: () => [
      const ListLoading<SheetSummary>(),
      const ListLoaded<SheetSummary>([]),
      const ListLoading<SheetSummary>(),
      const ListLoaded<SheetSummary>([]),
    ],
    verify: (bloc) {
      expect(bloc.status, SheetStatus.locked);
      verify(() => repository.sheets('i1', status: SheetStatus.locked)).called(2);
      verifyNever(() => repository.sheets('i1', status: SheetStatus.submitted));
    },
  );

  blocTest<MarksToVerifyBloc, ListState<SheetSummary>>(
    'keeps the refusal for the screen',
    build: build,
    setUp: () => when(() => repository.sheets('i1', status: SheetStatus.submitted)).thenThrow(
      const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'),
    ),
    act: (bloc) => bloc.add(const ListRequested()),
    expect: () => [
      const ListLoading<SheetSummary>(),
      const ListFailed<SheetSummary>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
    ],
  );
}
