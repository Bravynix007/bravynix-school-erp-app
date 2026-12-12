import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:equatable/equatable.dart';

sealed class EnquiryFiltersEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the filters, and Try again after the years could not be read.
final class EnquiryFiltersStarted extends EnquiryFiltersEvent {
  const new();
}

/// A year was chosen, or null for every year.
final class EnquiryFiltersYearChosen extends EnquiryFiltersEvent {
  const new(this.yearId);

  final String? yearId;

  @override
  List<Object?> get props => [yearId];
}

final class EnquiryFiltersGroupChosen extends EnquiryFiltersEvent {
  const new(this.group);

  final EnquiryGroup group;

  @override
  List<Object?> get props => [group];
}

sealed class EnquiryFiltersState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class EnquiryFiltersLoading extends EnquiryFiltersState {
  const new();
}

final class EnquiryFiltersFailed extends EnquiryFiltersState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The years to choose from, and what is chosen.
final class EnquiryFiltersReady extends EnquiryFiltersState {
  const new(this.years, {this.filter = const EnquiryFilter()});

  final List<AcademicYear> years;
  final EnquiryFilter filter;

  @override
  List<Object?> get props => [years, filter];
}

/// The year and status group the list of enquiries is narrowed to. The years are those of the Institution.
class EnquiryFiltersBloc extends Bloc<EnquiryFiltersEvent, EnquiryFiltersState> {
  new(this._years, this.institutionId) : super(const EnquiryFiltersLoading()) {
    on<EnquiryFiltersStarted>(_onStarted);
    on<EnquiryFiltersYearChosen>(
      (event, emit) => _ready(
        (ready) =>
            emit(EnquiryFiltersReady(ready.years, filter: ready.filter.copyWith(academicYearId: () => event.yearId))),
      ),
    );
    on<EnquiryFiltersGroupChosen>(
      (event, emit) =>
          _ready((ready) => emit(EnquiryFiltersReady(ready.years, filter: ready.filter.copyWith(group: event.group)))),
    );
  }

  final AcademicYearsRepository _years;
  final String institutionId;

  void _ready(void Function(EnquiryFiltersReady ready) work) {
    if (state case final EnquiryFiltersReady ready) work(ready);
  }

  Future<void> _onStarted(EnquiryFiltersStarted event, Emitter<EnquiryFiltersState> emit) async {
    emit(const EnquiryFiltersLoading());
    try {
      emit(EnquiryFiltersReady(await _years.years(institutionId)));
    } on ApiFailure catch (failure) {
      emit(EnquiryFiltersFailed(failure));
    }
  }
}
