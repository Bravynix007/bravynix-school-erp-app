import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:uuid/uuid.dart';

sealed class FeePaymentEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Record this payment on the account (FEE-12).
final class FeePaymentSubmitted extends FeePaymentEvent {
  const new(this.request);

  final FeePaymentRequest request;

  @override
  List<Object?> get props => [request];
}

/// Cancel this receipt for this reason (FEE-14).
final class FeeReceiptCancelSubmitted extends FeePaymentEvent {
  const new(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}

sealed class FeePaymentState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The sheet is open. [busy] is a step on its way, [failure] why the last one was refused.
final class FeePaymentOpen extends FeePaymentState {
  const new({this.busy = false, this.failure});

  final bool busy;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [busy, failure];
}

/// The payment is recorded, or the receipt cancelled: [receipt] is the receipt as the server now has it.
final class FeePaymentDone extends FeePaymentState {
  const new(this.receipt);

  final FeeReceipt receipt;

  @override
  List<Object?> get props => [receipt];
}

/// Records a payment on an account, or cancels a receipt of it, for the sheet that asks (PRD 8.4). A payment goes with an
/// idempotency key that is kept while the same payment is tried again (an answer lost on the way, a server that said to
/// wait), so it is taken once; a payment changed since the last try is another payment and gets a new key.
class FeePaymentBloc extends Bloc<FeePaymentEvent, FeePaymentState> {
  new(this._fees, {this.account, this.receipt, String Function()? newKey})
    : assert((account == null) != (receipt == null), 'A payment is for an account, a cancel for a receipt'),
      _newKey = newKey ?? const Uuid().v4,
      super(const FeePaymentOpen()) {
    on<FeePaymentSubmitted>(_onPayment);
    on<FeeReceiptCancelSubmitted>(_onCancel);
  }

  final FeesRepository _fees;
  final FeeAccount? account;
  final FeeReceipt? receipt;
  final String Function() _newKey;

  bool get _busy => switch (state) {
    FeePaymentOpen(:final busy) => busy,
    FeePaymentDone() => false,
  };

  FeePaymentRequest? _tried;
  late String _key;

  Future<void> _onPayment(FeePaymentSubmitted event, Emitter<FeePaymentState> emit) async {
    final target = account;
    if (target == null || _busy) return;
    if (event.request != _tried) {
      _tried = event.request;
      _key = _newKey();
    }
    await _run(emit, () => _fees.recordPayment(target, event.request, idempotencyKey: _key));
  }

  Future<void> _onCancel(FeeReceiptCancelSubmitted event, Emitter<FeePaymentState> emit) async {
    final target = receipt;
    if (target == null || _busy) return;
    await _run(emit, () => _fees.cancelReceipt(target, reason: event.reason));
  }

  Future<void> _run(Emitter<FeePaymentState> emit, Future<FeeReceipt> Function() act) async {
    emit(const FeePaymentOpen(busy: true));
    try {
      emit(FeePaymentDone(await act()));
    } on ApiFailure catch (failure) {
      emit(FeePaymentOpen(failure: failure));
    }
  }
}
