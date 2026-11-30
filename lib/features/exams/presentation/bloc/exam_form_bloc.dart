import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:equatable/equatable.dart';

/// What the form holds: the name as typed, the kind chosen (null until chosen) and the two school days chosen
/// (`YYYY-MM-DD`, empty until chosen).
class ExamFields extends Equatable {
  const new({required this.name, required this.type, required this.startDate, required this.endDate});

  final String name;
  final ExamType? type;
  final String startDate;
  final String endDate;

  @override
  List<Object?> get props => [name, type, startDate, endDate];
}

sealed class ExamFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class ExamFormSubmitted extends ExamFormEvent {
  const new(this.fields);

  final ExamFields fields;

  @override
  List<Object?> get props => [fields];
}

sealed class ExamFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The form is open. [failure] is why the last save was refused.
class ExamFormEditing extends ExamFormState {
  const new({this.saving = false, this.failure});

  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [saving, failure];
}

class ExamFormSaved extends ExamFormState {
  const new(this.exam);

  final Exam exam;

  @override
  List<Object?> get props => [exam];
}

/// Adds an exam (EXM-02) to [institutionId], in [academicYearId] or the current year, or, with [existing], changes that
/// exam (EXM-03).
class ExamFormBloc extends Bloc<ExamFormEvent, ExamFormState> {
  new(this._exams, this.institutionId, {this.academicYearId, this.existing}) : super(const ExamFormEditing()) {
    on<ExamFormSubmitted>(_onSubmitted);
  }

  final ExamsRepository _exams;
  final String institutionId;
  final String? academicYearId;
  final Exam? existing;

  Future<void> _onSubmitted(ExamFormSubmitted event, Emitter<ExamFormState> emit) async {
    if (state case final ExamFormEditing editing when !editing.saving) {
      final fields = event.fields;
      final problems = FieldProblems()
        ..requireText('name', fields.name)
        ..requireChoice('examType', fields.type)
        ..requireText('startDate', fields.startDate)
        ..requireText('endDate', fields.endDate);
      // `YYYY-MM-DD` sorts as the days do, so the strings compare as dates.
      if (fields.startDate.isNotEmpty && fields.endDate.isNotEmpty && fields.endDate.compareTo(fields.startDate) < 0) {
        problems.add('endDate', 'OUT_OF_RANGE');
      }
      if (problems.failure case final failure?) {
        emit(ExamFormEditing(failure: failure));
        return;
      }
      emit(const ExamFormEditing(saving: true));
      final name = fields.name.trim();
      try {
        emit(
          ExamFormSaved(
            existing == null
                ? await _exams.create(
                    institutionId,
                    name: name,
                    type: fields.type!,
                    startDate: fields.startDate,
                    endDate: fields.endDate,
                    academicYearId: academicYearId,
                  )
                : await _exams.update(
                    existing!,
                    name: name,
                    type: fields.type!,
                    startDate: fields.startDate,
                    endDate: fields.endDate,
                  ),
          ),
        );
      } on ApiFailure catch (failure) {
        emit(ExamFormEditing(failure: failure));
      }
    }
  }
}
