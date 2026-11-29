import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';

/// The academic years of one Institution (AY-01), for the year an exams list is read in.
class ExamYearsBloc extends ListBloc<AcademicYear> {
  new(this._years, this.institutionId);

  final AcademicYearsRepository _years;
  final String institutionId;

  @override
  Future<List<AcademicYear>> read() => _years.years(institutionId);
}
