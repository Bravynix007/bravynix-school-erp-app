import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';
import 'package:equatable/equatable.dart';

/// The most a percentage can be, and the most a grade point can be (API design 9.4).
const maxPercentageLimit = 100;
const maxGradePoint = 10;

/// What the form holds, as typed: the percentages and the grade point are read when it is sent.
class GradeBandFields extends Equatable {
  const new({
    required this.name,
    required this.minPercentage,
    required this.maxPercentage,
    required this.gradePoint,
    required this.description,
  });

  final String name;
  final String minPercentage;
  final String maxPercentage;
  final String gradePoint;
  final String description;

  @override
  List<Object?> get props => [name, minPercentage, maxPercentage, gradePoint, description];
}

sealed class GradeBandFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class GradeBandFormSubmitted extends GradeBandFormEvent {
  const new(this.fields);

  final GradeBandFields fields;

  @override
  List<Object?> get props => [fields];
}

sealed class GradeBandFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The form is open. [failure] is why the last save was refused.
class GradeBandFormEditing extends GradeBandFormState {
  const new({this.saving = false, this.failure});

  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [saving, failure];
}

class GradeBandFormSaved extends GradeBandFormState {
  const new(this.band);

  final GradeBand band;

  @override
  List<Object?> get props => [band];
}

/// Adds a grade band (GRD-02) to [institutionId], or, with [existing], changes that band (GRD-03).
class GradeBandFormBloc extends Bloc<GradeBandFormEvent, GradeBandFormState> {
  new(this._bands, this.institutionId, {this.existing}) : super(const GradeBandFormEditing()) {
    on<GradeBandFormSubmitted>(_onSubmitted);
  }

  final GradeBandsRepository _bands;
  final String institutionId;
  final GradeBand? existing;

  Future<void> _onSubmitted(GradeBandFormSubmitted event, Emitter<GradeBandFormState> emit) async {
    if (state case final GradeBandFormEditing editing when !editing.saving) {
      final fields = event.fields;
      final problems = FieldProblems();
      // The fields take digits and a point only, so a number that does not read is a lone point.
      final min = double.tryParse(fields.minPercentage.trim());
      final max = double.tryParse(fields.maxPercentage.trim());
      final point = double.tryParse(fields.gradePoint.trim());
      problems.requireText('name', fields.name);
      for (final (field, text, number) in [
        ('minPercentage', fields.minPercentage, min),
        ('maxPercentage', fields.maxPercentage, max),
      ]) {
        problems.requireText(field, text);
        if (text.trim().isNotEmpty && number == null) problems.add(field, 'INVALID_NUMBER');
      }
      if (fields.gradePoint.trim().isNotEmpty && point == null) problems.add('gradePoint', 'INVALID_NUMBER');
      // What the API would refuse with OUT_OF_RANGE (API design 9.4): a percentage over 100, a highest below the lowest, and
      // a grade point over 10. The fields take no minus sign, so none is below 0.
      if (min != null && min > maxPercentageLimit) problems.add('minPercentage', 'OUT_OF_RANGE');
      if (max != null && (max > maxPercentageLimit || (min != null && max < min))) {
        problems.add('maxPercentage', 'OUT_OF_RANGE');
      }
      if (point != null && point > maxGradePoint) problems.add('gradePoint', 'OUT_OF_RANGE');
      if (problems.failure case final failure?) {
        emit(GradeBandFormEditing(failure: failure));
        return;
      }
      emit(const GradeBandFormEditing(saving: true));
      // An empty description is none: left out on add, cleared on edit.
      final description = fields.description.trim().isEmpty ? null : fields.description.trim();
      try {
        emit(
          GradeBandFormSaved(
            existing == null
                ? await _bands.create(
                    institutionId,
                    name: fields.name.trim(),
                    minPercentage: min!,
                    maxPercentage: max!,
                    gradePoint: point,
                    description: description,
                  )
                : await _bands.update(
                    existing!,
                    name: fields.name.trim(),
                    minPercentage: min!,
                    maxPercentage: max!,
                    gradePoint: point,
                    description: description,
                  ),
          ),
        );
      } on ApiFailure catch (failure) {
        emit(GradeBandFormEditing(failure: failure));
      }
    }
  }
}
