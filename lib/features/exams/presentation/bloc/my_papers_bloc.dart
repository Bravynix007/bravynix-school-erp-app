import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';

/// A teacher's papers to mark and invigilate in one Institution's current year (EXM-10), in the order they are sat.
class MyPapersBloc extends ListBloc<MyPaper> {
  new(this._papers, this.institutionId);

  final ExamPapersRepository _papers;
  final String institutionId;

  @override
  Future<List<MyPaper>> read() => _papers.mine(institutionId);
}
