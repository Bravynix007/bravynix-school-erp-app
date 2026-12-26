import 'dart:typed_data';

import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:equatable/equatable.dart';

/// A number a receipt can print (FEE-17): 6 to 20 characters of digits, spaces, brackets and hyphens, begun by `+`,
/// `(` or a digit.
final _printedPhone = RegExp(r'^[+(]?\d[\d ()-]{4,17}\d$');

/// What the screen holds, as switched and typed.
class FeeReceiptInput extends Equatable {
  const new({
    required this.showLogo,
    required this.showAddress,
    required this.address,
    required this.showPhone,
    required this.phone,
  });

  final bool showLogo;
  final bool showAddress;
  final String address;
  final bool showPhone;
  final String phone;

  @override
  List<Object?> get props => [showLogo, showAddress, address, showPhone, phone];
}

sealed class FeeReceiptSettingsEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Opening the screen, Try again, and Reload after someone else saved.
final class FeeReceiptSettingsRequested extends FeeReceiptSettingsEvent {
  const new();
}

final class FeeReceiptSettingsSubmitted extends FeeReceiptSettingsEvent {
  const new(this.input);

  final FeeReceiptInput input;

  @override
  List<Object?> get props => [input];
}

final class FeeReceiptPreviewRequested extends FeeReceiptSettingsEvent {
  const new(this.input);

  final FeeReceiptInput input;

  @override
  List<Object?> get props => [input];
}

sealed class FeeReceiptSettingsState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class FeeReceiptSettingsLoading extends FeeReceiptSettingsState {
  const new();
}

class FeeReceiptSettingsFailed extends FeeReceiptSettingsState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// What is on its way to the server.
enum FeeReceiptAction { saving, previewing }

/// The form is open over [settings]. [failure] is why the last save or preview was refused.
class FeeReceiptSettingsOpen extends FeeReceiptSettingsState {
  const new(this.settings, {this.busy, this.failure});

  final FeeReceiptSettings settings;
  final FeeReceiptAction? busy;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [settings, busy, failure];
}

/// The choice has just been saved.
class FeeReceiptSettingsSaved extends FeeReceiptSettingsOpen {
  const new(super.settings);
}

/// The sample receipt has just arrived.
class FeeReceiptPreviewed extends FeeReceiptSettingsOpen {
  const new(super.settings, this.pdf);

  final Uint8List pdf;

  @override
  List<Object?> get props => [...super.props, pdf];
}

/// The "Fee receipt" screen of one Institution: what its receipts show under the school's name (FEE-16 to FEE-18).
class FeeReceiptSettingsBloc extends Bloc<FeeReceiptSettingsEvent, FeeReceiptSettingsState> {
  new(this._fees, this.institutionId) : super(const FeeReceiptSettingsLoading()) {
    on<FeeReceiptSettingsRequested>(_onRequested);
    on<FeeReceiptSettingsSubmitted>(_onSubmitted);
    on<FeeReceiptPreviewRequested>(_onPreview);
  }

  final FeesRepository _fees;
  final String institutionId;

  Future<void> _onRequested(FeeReceiptSettingsRequested event, Emitter<FeeReceiptSettingsState> emit) async {
    emit(const FeeReceiptSettingsLoading());
    try {
      emit(FeeReceiptSettingsOpen(await _fees.receiptSettings(institutionId)));
    } on ApiFailure catch (failure) {
      emit(FeeReceiptSettingsFailed(failure));
    }
  }

  Future<void> _onSubmitted(FeeReceiptSettingsSubmitted event, Emitter<FeeReceiptSettingsState> emit) => _send(
    event.input,
    FeeReceiptAction.saving,
    emit,
    (settings, choice) async => FeeReceiptSettingsSaved(
      await _fees.saveReceiptSettings(institutionId, choice, version: settings.version),
    ),
  );

  Future<void> _onPreview(FeeReceiptPreviewRequested event, Emitter<FeeReceiptSettingsState> emit) => _send(
    event.input,
    FeeReceiptAction.previewing,
    emit,
    (settings, choice) async => FeeReceiptPreviewed(settings, await _fees.previewReceipt(institutionId, choice)),
  );

  /// Sends what the form holds, one request at a time. A phone number a receipt cannot print is said without asking.
  Future<void> _send(
    FeeReceiptInput input,
    FeeReceiptAction action,
    Emitter<FeeReceiptSettingsState> emit,
    Future<FeeReceiptSettingsState> Function(FeeReceiptSettings settings, FeeReceiptChoice choice) send,
  ) async {
    if (state case final FeeReceiptSettingsOpen open when open.busy == null) {
      final settings = open.settings;
      final choice = _choiceOf(input, settings);
      final problems = FieldProblems();
      // Only a number typed here is checked: the school profile's own is the server's to judge.
      if (choice.phone != null && !_printedPhone.hasMatch(choice.phone!)) {
        problems.add('phone', 'INVALID_FORMAT');
      }
      if (problems.failure case final failure?) {
        // Cleared first, so the same refusal is news again and the screen goes back to its field.
        if (open.failure != null) emit(FeeReceiptSettingsOpen(settings));
        emit(FeeReceiptSettingsOpen(settings, failure: failure));
        return;
      }
      emit(FeeReceiptSettingsOpen(settings, busy: action));
      try {
        emit(await send(settings, choice));
      } on ApiFailure catch (failure) {
        emit(FeeReceiptSettingsOpen(settings, failure: failure));
      }
    }
  }

  /// A line that is empty or the same as the school profile's is not a text of its own, so it follows the profile. A line
  /// that is switched off is not on the screen, so what was saved for it stays.
  static FeeReceiptChoice _choiceOf(FeeReceiptInput input, FeeReceiptSettings settings) {
    String? own(String typed, String? profile) {
      final text = typed.trim();
      return text.isEmpty || text == profile ? null : text;
    }

    return FeeReceiptChoice(
      showLogo: input.showLogo,
      showAddress: input.showAddress,
      address: input.showAddress ? own(input.address, settings.profile.address) : settings.choice.address,
      showPhone: input.showPhone,
      phone: input.showPhone ? own(input.phone, settings.profile.phone) : settings.choice.phone,
    );
  }
}
