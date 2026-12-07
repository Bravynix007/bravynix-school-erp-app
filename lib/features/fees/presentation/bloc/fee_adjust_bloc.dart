import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_adjust.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:equatable/equatable.dart';

sealed class FeeAdjustEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Set the additional discount, as typed, with the note that goes with it (FEE-08).
final class FeeConcessionSaved extends FeeAdjustEvent {
  const new(this.amount, {this.note});

  final String amount;
  final String? note;

  @override
  List<Object?> get props => [amount, note];
}

/// Take the additional discount and its note off, after the confirmation (FEE-09).
final class FeeConcessionReverted extends FeeAdjustEvent {
  const new();
}

/// Set what this student is given off one category (FEE-10).
final class FeeLineDiscountSaved extends FeeAdjustEvent {
  const new(this.categoryId, this.amount);

  final String categoryId;
  final String amount;

  @override
  List<Object?> get props => [categoryId, amount];
}

/// Set the amount of every instalment, in order (FEE-11).
final class FeeInstalmentsSaved extends FeeAdjustEvent {
  const new(this.amounts);

  final List<String> amounts;

  @override
  List<Object?> get props => [amounts];
}

/// Which step is on its way, so the right button shows the spinner.
enum FeeAdjustStep { saving, reverting }

sealed class FeeAdjustState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The sheet is open. [step] is the one on its way, [failure] why the last one was refused.
final class FeeAdjusting extends FeeAdjustState {
  const new({this.step, this.failure});

  final FeeAdjustStep? step;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [step, failure];
}

/// The change is made: [account] is the account as the server now has it, with its new version.
final class FeeAdjusted extends FeeAdjustState {
  const new(this.account);

  final FeeAccount account;

  @override
  List<Object?> get props => [account];
}

/// One of the Modify Fees changes of a student's account (PRD 8.4), each sheet's own. The account sent is the one the
/// Fees tab read, so a change made meanwhile is refused with 409 `VERSION_CONFLICT`.
class FeeAdjustBloc extends Bloc<FeeAdjustEvent, FeeAdjustState> {
  new(this._fees, this.account) : super(const FeeAdjusting()) {
    on<FeeConcessionSaved>(
      (event, emit) => _run(
        emit,
        FeeAdjustStep.saving,
        () => _fees.setConcession(account, amount: apiAmount(event.amount), note: event.note),
      ),
    );
    on<FeeConcessionReverted>(
      (event, emit) => _run(emit, FeeAdjustStep.reverting, () => _fees.revertConcession(account)),
    );
    on<FeeLineDiscountSaved>(
      (event, emit) => _run(
        emit,
        FeeAdjustStep.saving,
        () => _fees.setLineDiscount(account, event.categoryId, apiAmount(event.amount)),
      ),
    );
    on<FeeInstalmentsSaved>(
      (event, emit) => _run(
        emit,
        FeeAdjustStep.saving,
        () => _fees.setInstalments(account, [for (final amount in event.amounts) apiAmount(amount)]),
      ),
    );
  }

  final FeesRepository _fees;
  final FeeAccount account;

  Future<void> _run(Emitter<FeeAdjustState> emit, FeeAdjustStep step, Future<FeeAccount> Function() change) async {
    if (state case FeeAdjusting(step: != null)) return;
    emit(FeeAdjusting(step: step));
    try {
      emit(FeeAdjusted(await change()));
    } on ApiFailure catch (failure) {
      emit(FeeAdjusting(failure: failure));
    }
  }
}
