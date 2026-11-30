import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';

/// The papers of one exam for a child's section, in the order they are sat (EXM-05 for a parent).
class ChildDatesheetBloc extends ListBloc<ExamPaper> {
  new(this._papers, this.examId, this.studentId);

  final ExamPapersRepository _papers;
  final String examId;
  final String studentId;

  @override
  Future<List<ExamPaper>> read() => _papers.papersOfChild(examId, studentId);
}
