import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';

/// A year chosen to read the results of, or null for the current one.
final class ResultYearChosen extends ListEvent {
  const new(this.yearId);

  final String? yearId;

  @override
  List<Object?> get props => [yearId];
}

/// One student's result cards (EXM-23), by exam, of the current year until another is chosen, and the years to choose
/// among: a parent's own child's too.
class StudentResultsBloc extends ListBloc<ResultCard> {
  new(this._results, this.studentId) {
    on<ResultYearChosen>((event, emit) {
      yearId = event.yearId;
      add(const ListRequested());
    });
  }

  final ResultsRepository _results;
  final String studentId;

  /// The year read; null while the Institution's current year is.
  String? yearId;

  /// The years of the student's Institution to choose among, as the last read gave them.
  List<ResultYear> years = const [];

  @override
  Future<List<ResultCard>> read() async {
    final read = await _results.studentResults(studentId, academicYearId: yearId);
    years = read.years;
    return read.cards;
  }
}
