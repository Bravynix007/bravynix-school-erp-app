import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/students/domain/student_prefill.dart';
import 'package:equatable/equatable.dart';

sealed class EnquiryEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the enquiry, Try again, and the read after a follow-up or a conversion changed it.
final class EnquiryStarted extends EnquiryEvent {
  const new();
}

/// Convert to student was pressed: reads the Add Student form the enquiry fills in (ADM-07).
final class EnquiryConvertRequested extends EnquiryEvent {
  const new();
}

/// The screen opened the form the draft was read for, so the draft is let go.
final class EnquiryPrefillTaken extends EnquiryEvent {
  const new();
}

sealed class EnquiryState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class EnquiryLoading extends EnquiryState {
  const new();
}

class EnquiryFailed extends EnquiryState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The enquiry as last read. [converting]: its student draft is being read. [prefill] is that draft, once read, until the
/// screen has opened the form with it. [failure] is why the last conversion was refused.
class EnquiryShown extends EnquiryState {
  const new(this.enquiry, {this.converting = false, this.prefill, this.failure});

  final Enquiry enquiry;
  final bool converting;
  final StudentPrefill? prefill;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [enquiry, converting, prefill, failure];
}

/// One admission enquiry (ADM-03) and the way on to a student (ADM-07): read, and its Add Student draft read on Convert.
class EnquiryBloc extends Bloc<EnquiryEvent, EnquiryState> {
  new(this._admissions, this.enquiryId) : super(const EnquiryLoading()) {
    on<EnquiryStarted>(_onStarted);
    on<EnquiryConvertRequested>(_onConvertRequested);
    on<EnquiryPrefillTaken>(_onPrefillTaken);
  }

  final AdmissionsRepository _admissions;
  final String enquiryId;

  Future<void> _onStarted(EnquiryStarted event, Emitter<EnquiryState> emit) async {
    // A read again keeps the enquiry on screen.
    if (state is! EnquiryShown) emit(const EnquiryLoading());
    try {
      emit(EnquiryShown(await _admissions.enquiry(enquiryId)));
    } on ApiFailure catch (failure) {
      if (state is! EnquiryShown) emit(EnquiryFailed(failure));
    }
  }

  Future<void> _onConvertRequested(EnquiryConvertRequested event, Emitter<EnquiryState> emit) async {
    if (state case final EnquiryShown shown when !shown.converting && shown.enquiry.canConvert) {
      emit(EnquiryShown(shown.enquiry, converting: true));
      try {
        emit(EnquiryShown(shown.enquiry, prefill: await _admissions.studentDraft(enquiryId)));
      } on ApiFailure catch (failure) {
        emit(EnquiryShown(shown.enquiry, failure: failure));
      }
    }
  }

  void _onPrefillTaken(EnquiryPrefillTaken event, Emitter<EnquiryState> emit) {
    if (state case final EnquiryShown shown when shown.prefill != null) emit(EnquiryShown(shown.enquiry));
  }
}
