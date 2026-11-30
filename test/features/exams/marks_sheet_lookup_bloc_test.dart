import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_lookup_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/marks_sheets.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockMarksSheetsRepository repository;
  setUp(() => repository = MockMarksSheetsRepository());

  blocTest<MarksSheetLookupBloc, ListState<SheetSummary>>(
    'reads the sheet the notice names, by its ID',
    build: () => MarksSheetLookupBloc(repository, 'm1'),
    setUp: () => when(() => repository.summary('m1')).thenAnswer((_) async => submittedMaths),
    act: (bloc) => bloc.add(const ListRequested()),
    expect: () => [
      const ListLoading<SheetSummary>(),
      const ListLoaded<SheetSummary>([submittedMaths]),
    ],
  );

  blocTest<MarksSheetLookupBloc, ListState<SheetSummary>>(
    'fails with what the server refused, a sheet out of reach being 404',
    build: () => MarksSheetLookupBloc(repository, 'm1'),
    setUp: () => when(
      () => repository.summary('m1'),
    ).thenAnswer((_) async => throw const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
    act: (bloc) => bloc.add(const ListRequested()),
    expect: () => [
      const ListLoading<SheetSummary>(),
      const ListFailed<SheetSummary>(ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
    ],
  );
}
