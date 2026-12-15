import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/bloc/ai_report_bloc.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/bloc/ai_reports_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ai_reports.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAiReportsRepository repository;
  final first = aiReport();
  final second = aiReport(id: 'r2');

  setUpAll(() => registerFallbackValue(AiReportStatus.fresh));
  setUp(() => repository = MockAiReportsRepository());

  group('the list', () {
    AiReportsBloc bloc() => AiReportsBloc(repository);

    blocTest<AiReportsBloc, AiReportsState>(
      'reads the first page for every status, newest first',
      build: bloc,
      setUp: () => when(() => repository.reports()).thenAnswer((_) async => AiReportsBatch([first], nextCursor: 'c2')),
      act: (b) => b.add(const AiReportsRequested()),
      expect: () => [
        const AiReportsLoading(null),
        AiReportsLoaded(null, [first], nextCursor: 'c2'),
      ],
    );

    blocTest<AiReportsBloc, AiReportsState>(
      'a status chosen reads that status again from the start',
      build: bloc,
      setUp: () => when(
        () => repository.reports(status: AiReportStatus.resolved),
      ).thenAnswer((_) async => AiReportsBatch([second])),
      act: (b) => b.add(const AiReportsRequested(status: AiReportStatus.resolved)),
      expect: () => [
        const AiReportsLoading(AiReportStatus.resolved),
        AiReportsLoaded(AiReportStatus.resolved, [second]),
      ],
    );

    blocTest<AiReportsBloc, AiReportsState>(
      'Load more adds the next page, with the cursor and under the same status',
      build: bloc,
      setUp: () {
        when(
          () => repository.reports(status: AiReportStatus.inReview),
        ).thenAnswer((_) async => AiReportsBatch([first], nextCursor: 'c2'));
        when(
          () => repository.reports(status: AiReportStatus.inReview, cursor: 'c2'),
        ).thenAnswer((_) async => AiReportsBatch([second]));
      },
      act: (b) async {
        b.add(const AiReportsRequested(status: AiReportStatus.inReview));
        await b.stream.firstWhere((s) => s is AiReportsLoaded);
        b.add(const AiReportsMoreRequested());
      },
      skip: 2,
      expect: () => [
        AiReportsLoaded(AiReportStatus.inReview, [first], nextCursor: 'c2', loadingMore: true),
        AiReportsLoaded(AiReportStatus.inReview, [first, second]),
      ],
    );

    blocTest<AiReportsBloc, AiReportsState>(
      'a second Load more while one is on its way asks for nothing',
      build: bloc,
      setUp: () {
        final held = Completer<AiReportsBatch>();
        when(() => repository.reports()).thenAnswer((_) async => AiReportsBatch([first], nextCursor: 'c2'));
        when(() => repository.reports(cursor: 'c2')).thenAnswer((_) => held.future);
      },
      act: (b) async {
        b.add(const AiReportsRequested());
        await b.stream.firstWhere((s) => s is AiReportsLoaded);
        b
          ..add(const AiReportsMoreRequested())
          ..add(const AiReportsMoreRequested());
        await Future<void>.delayed(Duration.zero);
      },
      verify: (_) => verify(() => repository.reports(cursor: 'c2')).called(1),
    );

    blocTest<AiReportsBloc, AiReportsState>(
      'a failed Load more keeps the reports and says why',
      build: bloc,
      setUp: () {
        when(() => repository.reports()).thenAnswer((_) async => AiReportsBatch([first], nextCursor: 'c2'));
        when(() => repository.reports(cursor: 'c2')).thenThrow(const ApiFailure.network());
      },
      act: (b) async {
        b.add(const AiReportsRequested());
        await b.stream.firstWhere((s) => s is AiReportsLoaded);
        b.add(const AiReportsMoreRequested());
      },
      skip: 3,
      expect: () => [
        AiReportsLoaded(null, [first], nextCursor: 'c2', moreFailure: const ApiFailure.network()),
      ],
    );

    blocTest<AiReportsBloc, AiReportsState>(
      'a failure is kept with the status that was asked',
      build: bloc,
      setUp: () => when(() => repository.reports(status: AiReportStatus.fresh)).thenThrow(const ApiFailure.network()),
      act: (b) => b.add(const AiReportsRequested(status: AiReportStatus.fresh)),
      expect: () => [
        const AiReportsLoading(AiReportStatus.fresh),
        const AiReportsFailed(AiReportStatus.fresh, ApiFailure.network()),
      ],
    );

    blocTest<AiReportsBloc, AiReportsState>(
      'the answer to an earlier ask is dropped once another status was asked',
      build: bloc,
      setUp: () {
        when(() => repository.reports()).thenAnswer((_) async {
          await Future<void>.delayed(const Duration(milliseconds: 20));
          return AiReportsBatch([first]);
        });
        when(() => repository.reports(status: AiReportStatus.resolved))
            .thenAnswer((_) async => AiReportsBatch([second]));
      },
      act: (b) {
        b
          ..add(const AiReportsRequested())
          ..add(const AiReportsRequested(status: AiReportStatus.resolved));
      },
      wait: const Duration(milliseconds: 60),
      verify: (b) => expect(b.state, AiReportsLoaded(AiReportStatus.resolved, [second])),
    );
  });

  group('one report', () {
    blocTest<AiReportBloc, AiReportState>(
      'reads the report by its ID',
      build: () => AiReportBloc(repository, id: 'r1'),
      setUp: () => when(() => repository.report('r1')).thenAnswer((_) async => first),
      act: (b) => b.add(const AiReportRequested()),
      expect: () => [const AiReportLoading(), AiReportLoaded(first)],
    );

    blocTest<AiReportBloc, AiReportState>(
      'a report outside the schools is a failure, and Try again reads it once more',
      build: () => AiReportBloc(repository, id: 'r1'),
      setUp: () => when(
        () => repository.report('r1'),
      ).thenThrow(const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
      act: (b) => b.add(const AiReportRequested()),
      expect: () => [
        const AiReportLoading(),
        const AiReportFailed(ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')),
      ],
    );
  });
}
