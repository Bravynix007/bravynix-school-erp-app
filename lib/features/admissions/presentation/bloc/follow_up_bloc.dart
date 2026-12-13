import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:equatable/equatable.dart';

/// The most a follow-up remark holds (API design 10.29).
const maxFollowUpRemarks = 2000;

sealed class FollowUpEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class FollowUpStatusChosen extends FollowUpEvent {
  const new(this.status);

  final EnquiryStatus status;

  @override
  List<Object?> get props => [status];
}

/// The next day to follow up was chosen (`YYYY-MM-DD`), or taken away (null).
final class FollowUpDateChosen extends FollowUpEvent {
  const new(this.day);

  final String? day;

  @override
  List<Object?> get props => [day];
}

final class FollowUpSubmitted extends FollowUpEvent {
  const new(this.remarks);

  /// As typed; empty for none.
  final String remarks;

  @override
  List<Object?> get props => [remarks];
}

sealed class FollowUpState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The follow-up as it is being filled in. The date applies to an open status only: once the enquiry is Admitted or
/// ended there is nothing left to follow up.
class FollowUpEditing extends FollowUpState {
  const new(this.status, {this.followUpDate, this.saving = false, this.failure});

  final EnquiryStatus status;
  final String? followUpDate;
  final bool saving;
  final ApiFailure? failure;

  /// The next day can be set: the status is New, Follow up, Visited or Interested.
  bool get asksForDate => status.isOpen;

  FollowUpEditing copyWith({
    EnquiryStatus? status,
    String? Function()? followUpDate,
    bool? saving,
    ApiFailure? Function()? failure,
  }) => FollowUpEditing(
    status ?? this.status,
    followUpDate: followUpDate == null ? this.followUpDate : followUpDate(),
    saving: saving ?? this.saving,
    failure: failure == null ? this.failure : failure(),
  );

  @override
  List<Object?> get props => [status, followUpDate, saving, failure];
}

class FollowUpSaved extends FollowUpState {
  const new(this.enquiry);

  final Enquiry enquiry;

  @override
  List<Object?> get props => [enquiry];
}

/// Records a follow-up on [enquiry] (ADM-05): its new status, the next day to follow up, and a remark. [today] is
/// `YYYY-MM-DD`; a day before it is refused before anything is sent, as the server would.
class FollowUpBloc extends Bloc<FollowUpEvent, FollowUpState> {
  new(this._admissions, this.enquiry, {required this.today})
    : super(
        FollowUpEditing(
          enquiry.status,
          // An old date would only be refused as past.
          followUpDate: enquiry.followUpDate != null && enquiry.followUpDate!.compareTo(today) >= 0
              ? enquiry.followUpDate
              : null,
        ),
      ) {
    on<FollowUpStatusChosen>(
      (event, emit) => _editing((editing) => emit(editing.copyWith(status: event.status, failure: () => null))),
    );
    on<FollowUpDateChosen>(
      (event, emit) => _editing((editing) => emit(editing.copyWith(followUpDate: () => event.day))),
    );
    on<FollowUpSubmitted>(_onSubmitted);
  }

  final AdmissionsRepository _admissions;
  final Enquiry enquiry;
  final String today;

  void _editing(void Function(FollowUpEditing editing) work) {
    if (state case final FollowUpEditing editing when !editing.saving) work(editing);
  }

  Future<void> _onSubmitted(FollowUpSubmitted event, Emitter<FollowUpState> emit) async {
    if (state case final FollowUpEditing editing when !editing.saving) {
      final date = editing.asksForDate ? editing.followUpDate : null;
      final remarks = event.remarks.trim();
      final problems = FieldProblems();
      if (date != null && date.compareTo(today) < 0) problems.add('followUpDate', 'OUT_OF_RANGE');
      if (remarks.length > maxFollowUpRemarks) problems.add('remarks', 'TOO_LONG');
      if (problems.failure case final failure?) {
        emit(editing.copyWith(failure: () => failure));
        return;
      }
      emit(editing.copyWith(saving: true, failure: () => null));
      try {
        emit(
          FollowUpSaved(
            await _admissions.followUp(
              enquiry,
              FollowUpDraft(
                status: editing.status,
                followUpDate: date,
                remarks: remarks.isEmpty ? null : remarks,
                // What the enquiry held and the form no longer shows is cleared, not left as it was.
                clearsFollowUpDate: editing.asksForDate && date == null && enquiry.followUpDate != null,
                clearsRemarks: remarks.isEmpty && enquiry.remarks != null,
              ),
            ),
          ),
        );
      } on ApiFailure catch (failure) {
        emit(editing.copyWith(saving: false, failure: () => failure));
      }
    }
  }
}
