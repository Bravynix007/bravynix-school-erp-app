import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:equatable/equatable.dart';

sealed class FeeStructureFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Reads the years, classes and sections to choose from, and again on Try again.
final class FeeStructureFormStarted extends FeeStructureFormEvent {
  const new();
}

/// Save, with the form as it was checked. [confirmAffectsPaidAccounts] is sent for an edit the person confirmed after
/// being told that students have paid on the structure.
final class FeeStructureFormSubmitted extends FeeStructureFormEvent {
  const new(this.fields, {this.confirmAffectsPaidAccounts = false});

  final FeeFormFields fields;
  final bool confirmAffectsPaidAccounts;

  @override
  List<Object?> get props => [fields, confirmAffectsPaidAccounts];
}

sealed class FeeStructureFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class FeeStructureFormLoading extends FeeStructureFormState {
  const new();
}

/// The years, classes and sections could not be read.
final class FeeStructureFormFailed extends FeeStructureFormState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form is open. [failure] is why the last save was refused.
final class FeeStructureFormEditing extends FeeStructureFormState {
  const new(this.options, {this.saving = false, this.failure});

  final SectionOptions options;
  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [options, saving, failure];
}

final class FeeStructureFormSaved extends FeeStructureFormState {
  const new(this.structure);

  final FeeStructure structure;

  @override
  List<Object?> get props => [structure];
}

/// Adds a fee structure to [institutionId] (FEE-02), or, with [existing], replaces that structure's categories and
/// instalment plan (FEE-04).
class FeeStructureFormBloc extends Bloc<FeeStructureFormEvent, FeeStructureFormState> {
  new(this._fees, this._options, this.institutionId, {this.existing}) : super(const FeeStructureFormLoading()) {
    on<FeeStructureFormStarted>(_onStarted);
    on<FeeStructureFormSubmitted>(_onSubmitted);
  }

  final FeesRepository _fees;
  final SectionOptionsSource _options;
  final String institutionId;
  final FeeStructure? existing;

  Future<void> _onStarted(FeeStructureFormStarted event, Emitter<FeeStructureFormState> emit) async {
    emit(const FeeStructureFormLoading());
    try {
      emit(FeeStructureFormEditing(await _options.read(institutionId)));
    } on ApiFailure catch (failure) {
      emit(FeeStructureFormFailed(failure));
    }
  }

  Future<void> _onSubmitted(FeeStructureFormSubmitted event, Emitter<FeeStructureFormState> emit) async {
    if (state case final FeeStructureFormEditing editing when !editing.saving) {
      emit(FeeStructureFormEditing(editing.options, saving: true));
      final fields = event.fields;
      final dates = [for (final date in fields.instalmentDates) date!];
      try {
        final structure = existing == null
            ? await _fees.add(
                FeeStructureDraft(
                  institutionId: institutionId,
                  academicYearId: fields.academicYearId!,
                  classId: fields.classId!,
                  applyTo: fields.applyTo,
                  sectionId: fields.sectionId,
                  categories: feeCategoriesOf(fields),
                  instalmentDates: dates,
                ),
              )
            : await _fees.edit(
                existing!,
                categories: feeCategoriesOf(fields),
                instalmentDates: dates,
                confirmAffectsPaidAccounts: event.confirmAffectsPaidAccounts,
              );
        emit(FeeStructureFormSaved(structure));
      } on ApiFailure catch (failure) {
        emit(FeeStructureFormEditing(editing.options, failure: failure));
      }
    }
  }
}
