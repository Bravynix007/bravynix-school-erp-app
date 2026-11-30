import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_results_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';
import '../../helpers/results.dart';

void main() {
  late MockResultsRepository repository;
  setUp(() => repository = MockResultsRepository());

  ExamResultsBloc build() => ExamResultsBloc(repository, 'e1', 'sec1');

  void reads({PublishPreview preview = readyPreview}) {
    when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
    when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => preview);
  }

  const conflict = ApiFailure(statusCode: 409, code: 'ALREADY_PUBLISHED', message: 'x');

  group('reading', () {
    blocTest<ExamResultsBloc, ExamResultsState>(
      'reads the results and the preview of the section',
      build: build,
      setUp: reads,
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [const ExamResultsLoading(), const ExamResultsReady(sectionResult, readyPreview)],
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'keeps the refusal of either read, to try again',
      build: build,
      setUp: () {
        when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
        // Refused after the request went out, as the network does it.
        when(() => repository.preview('e1', 'sec1')).thenAnswer(
          (_) async => throw const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'),
        );
      },
      act: (bloc) => bloc.add(const ResultsRequested()),
      expect: () => [
        const ExamResultsLoading(),
        const ExamResultsFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
      ],
    );
  });

  group('publishing', () {
    blocTest<ExamResultsBloc, ExamResultsState>(
      'publishes the section, reads the results again and says it went through',
      build: build,
      setUp: () {
        when(() => repository.results('e1', 'sec1')).thenAnswer((_) async => sectionResult);
        when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => readyPreview);
        when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {
          when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => publishedPreview);
        });
      },
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsPublishRequested());
      },
      expect: () => [
        const ExamResultsLoading(),
        const ExamResultsReady(sectionResult, readyPreview),
        const ExamResultsReady(sectionResult, readyPreview, work: ResultsWork.publishing),
        const ExamResultsReady(sectionResult, publishedPreview, notice: ResultsNotice.published),
      ],
      verify: (_) => verify(() => repository.publish('e1', 'sec1')).called(1),
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'keeps the refusal and reads the section again, which moved on',
      build: build,
      setUp: () {
        reads();
        when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {
          when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => publishedPreview);
          throw conflict;
        });
      },
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsPublishRequested());
      },
      skip: 2,
      expect: () => [
        const ExamResultsReady(sectionResult, readyPreview, work: ResultsWork.publishing),
        const ExamResultsReady(sectionResult, publishedPreview, failure: conflict),
      ],
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'does not publish while something stands in the way, or when it is out already',
      build: build,
      setUp: () => reads(preview: blockedPreview),
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsPublishRequested());
      },
      skip: 2,
      expect: () => <ExamResultsState>[],
      verify: (_) => verifyNever(() => repository.publish(any(), any())),
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'a second tap while it publishes publishes once',
      build: build,
      setUp: () {
        reads();
        when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {});
      },
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc
          ..add(const ResultsPublishRequested())
          ..add(const ResultsPublishRequested());
      },
      verify: (_) => verify(() => repository.publish('e1', 'sec1')).called(1),
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'says the section cannot be read again when the publishing went through but the read failed',
      build: build,
      setUp: () {
        reads();
        when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {
          when(() => repository.preview('e1', 'sec1')).thenThrow(
            const ApiFailure(statusCode: 0, code: ApiFailure.networkError, message: 'x'),
          );
        });
      },
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsPublishRequested());
      },
      skip: 2,
      expect: () => [
        const ExamResultsReady(sectionResult, readyPreview, work: ResultsWork.publishing),
        const ExamResultsFailed(ApiFailure(statusCode: 0, code: ApiFailure.networkError, message: 'x')),
      ],
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'keeps the section shown with the refusal when the publishing was refused and the read after it failed',
      build: build,
      setUp: () {
        reads();
        when(() => repository.publish('e1', 'sec1')).thenAnswer((_) async {
          when(() => repository.results('e1', 'sec1')).thenThrow(
            const ApiFailure(statusCode: 0, code: ApiFailure.networkError, message: 'x'),
          );
          throw conflict;
        });
      },
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsPublishRequested());
      },
      skip: 2,
      expect: () => [
        const ExamResultsReady(sectionResult, readyPreview, work: ResultsWork.publishing),
        const ExamResultsReady(sectionResult, readyPreview, failure: conflict),
      ],
    );
  });

  group('withdrawing', () {
    blocTest<ExamResultsBloc, ExamResultsState>(
      'withdraws the live publication with the reason, and reads the section again',
      build: build,
      setUp: () {
        reads(preview: publishedPreview);
        when(() => repository.withdraw('pub1', 'Wrong marks')).thenAnswer((_) async {
          when(() => repository.preview('e1', 'sec1')).thenAnswer((_) async => readyPreview);
        });
      },
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsWithdrawRequested('Wrong marks'));
      },
      skip: 2,
      expect: () => [
        const ExamResultsReady(sectionResult, publishedPreview, work: ResultsWork.withdrawing),
        const ExamResultsReady(sectionResult, readyPreview, notice: ResultsNotice.withdrawn),
      ],
    );

    blocTest<ExamResultsBloc, ExamResultsState>(
      'has nothing to withdraw when the section is not published',
      build: build,
      setUp: reads,
      act: (bloc) async {
        bloc.add(const ResultsRequested());
        await bloc.stream.firstWhere((state) => state is ExamResultsReady);
        bloc.add(const ResultsWithdrawRequested('Wrong marks'));
      },
      skip: 2,
      expect: () => <ExamResultsState>[],
      verify: (_) => verifyNever(() => repository.withdraw(any(), any())),
    );
  });
}
