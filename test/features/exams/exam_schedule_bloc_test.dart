import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/child_datesheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/child_exams_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/my_papers_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/exam_papers.dart';
import '../../helpers/exams.dart';
import '../../helpers/mocks.dart';

void main() {
  const failure = ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');
  const mine = MyPaper(paper: mathsPaper, examName: 'Term 1', duties: [PaperDuty.marks]);

  group('MyPapersBloc', () {
    late MockExamPapersRepository repository;
    setUp(() => repository = MockExamPapersRepository());

    blocTest<MyPapersBloc, ListState<MyPaper>>(
      "loads the caller's papers of its Institution",
      build: () => MyPapersBloc(repository, 'i1'),
      setUp: () => when(() => repository.mine('i1')).thenAnswer((_) async => [mine]),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<MyPaper>(),
        const ListLoaded<MyPaper>([mine]),
      ],
    );

    blocTest<MyPapersBloc, ListState<MyPaper>>(
      'keeps the refusal, to try again',
      build: () => MyPapersBloc(repository, 'i1'),
      setUp: () => when(() => repository.mine('i1')).thenThrow(failure),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [const ListLoading<MyPaper>(), const ListFailed<MyPaper>(failure)],
    );
  });

  group('ChildExamsBloc', () {
    late MockExamsRepository repository;
    setUp(() => repository = MockExamsRepository());

    blocTest<ChildExamsBloc, ListState<Exam>>(
      "loads the exams at the child's school",
      build: () => ChildExamsBloc(repository, 's1'),
      setUp: () => when(() => repository.examsOfChild('s1')).thenAnswer((_) async => [termOne, termTwo]),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<Exam>(),
        const ListLoaded<Exam>([termOne, termTwo]),
      ],
    );
  });

  group('ChildDatesheetBloc', () {
    late MockExamPapersRepository repository;
    setUp(() => repository = MockExamPapersRepository());

    blocTest<ChildDatesheetBloc, ListState<ExamPaper>>(
      "loads the exam's papers for the child's section",
      build: () => ChildDatesheetBloc(repository, 'e1', 's1'),
      setUp: () => when(() => repository.papersOfChild('e1', 's1')).thenAnswer((_) async => [mathsPaper]),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [
        const ListLoading<ExamPaper>(),
        const ListLoaded<ExamPaper>([mathsPaper]),
      ],
    );

    blocTest<ChildDatesheetBloc, ListState<ExamPaper>>(
      'keeps the refusal, to try again',
      build: () => ChildDatesheetBloc(repository, 'e1', 's1'),
      setUp: () => when(() => repository.papersOfChild('e1', 's1')).thenThrow(failure),
      act: (bloc) => bloc.add(const ListRequested()),
      expect: () => [const ListLoading<ExamPaper>(), const ListFailed<ExamPaper>(failure)],
    );
  });
}
