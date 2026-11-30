import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';

final class ExamDeactivated extends ListEvent {
  const new(this.exam);

  final Exam exam;

  @override
  List<Object?> get props => [exam];
}

/// An academic year picked to read the exams of, instead of the Institution's current one.
final class ExamYearChosen extends ListEvent {
  const new(this.academicYearId);

  final String academicYearId;

  @override
  List<Object?> get props => [academicYearId];
}

/// The exams of one Institution's academic year (EXM-01), and deactivating one (EXM-04). It reads the current year until
/// one is chosen.
class ExamsBloc extends ListBloc<Exam> {
  new(this._exams, this.institutionId) {
    on<ExamDeactivated>(
      (event, emit) => change(emit, event.exam, event.exam.id, () => _exams.deactivate(event.exam.id)),
    );
    on<ExamYearChosen>((event, emit) {
      academicYearId = event.academicYearId;
      add(const ListRequested());
    });
  }

  final ExamsRepository _exams;
  final String institutionId;

  /// The year chosen; null while the Institution's current year is the one read.
  String? academicYearId;

  @override
  Future<List<Exam>> read() => _exams.exams(institutionId, academicYearId: academicYearId);
}
