import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';

/// The exams of the year at a child's school, the earliest first (EXM-01 for a parent).
class ChildExamsBloc extends ListBloc<Exam> {
  new(this._exams, this.studentId);

  final ExamsRepository _exams;
  final String studentId;

  @override
  Future<List<Exam>> read() => _exams.examsOfChild(studentId);
}
