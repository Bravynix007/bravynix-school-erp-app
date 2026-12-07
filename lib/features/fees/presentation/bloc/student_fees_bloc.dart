import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:equatable/equatable.dart';

/// The academic years to choose among; null for a caller who cannot read them (a parent).
typedef FeeYearsLoader = Future<List<AcademicYear>> Function();

sealed class StudentFeesEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Read the tab for the current year, and Try again.
final class StudentFeesRequested extends StudentFeesEvent {
  const new();
}

/// Read the tab for another academic year.
final class StudentFeesYearChosen extends StudentFeesEvent {
  const new(this.yearId);

  final String yearId;

  @override
  List<Object?> get props => [yearId];
}

/// A change made in a Modify Fees sheet gave the account as the server now has it.
final class StudentFeesAccountChanged extends StudentFeesEvent {
  const new(this.account);

  final FeeAccount account;

  @override
  List<Object?> get props => [account];
}

/// Read the year shown again, as someone else changed the fees meanwhile (409 `VERSION_CONFLICT`).
final class StudentFeesRefreshed extends StudentFeesEvent {
  const new();
}

/// View or download a receipt: its PDF link is asked for and handed to the phone.
final class StudentFeesReceiptOpened extends StudentFeesEvent {
  const new(this.receiptId);

  final String receiptId;

  @override
  List<Object?> get props => [receiptId];
}

sealed class StudentFeesState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class StudentFeesLoading extends StudentFeesState {
  const new();
}

final class StudentFeesFailed extends StudentFeesState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The tab of one year. [account] is null when no structure bills the student that year. [years] is empty when the
/// caller cannot choose a year, and [yearId] is the one shown. [opening] is the receipt whose link is being asked for,
/// [receiptFailure] why the last one could not be, and [phoneRefused] that the phone had nothing to open it with.
final class StudentFeesLoaded extends StudentFeesState {
  const new(
    this.account,
    this.years,
    this.yearId, {
    this.opening,
    this.receiptFailure,
    this.phoneRefused = false,
  });

  final FeeAccount? account;
  final List<AcademicYear> years;
  final String? yearId;
  final String? opening;
  final ApiFailure? receiptFailure;
  final bool phoneRefused;

  StudentFeesLoaded copyWith({
    String? Function()? opening,
    ApiFailure? Function()? receiptFailure,
    bool? phoneRefused,
  }) => StudentFeesLoaded(
    account,
    years,
    yearId,
    opening: opening == null ? this.opening : opening(),
    receiptFailure: receiptFailure == null ? this.receiptFailure : receiptFailure(),
    phoneRefused: phoneRefused ?? this.phoneRefused,
  );

  @override
  List<Object?> get props => [account, years, yearId, opening, receiptFailure, phoneRefused];
}

/// A student's Fees tab (PRD 8.3, FEE-07): one year's account, and the receipts' PDF links (FEE-15). An admin chooses
/// among the Institution's years (`loadYears`); a parent reads the current year.
class StudentFeesBloc extends Bloc<StudentFeesEvent, StudentFeesState> {
  new(this._fees, this._opening, this.studentId, {this._loadYears}) : super(const StudentFeesLoading()) {
    on<StudentFeesRequested>((event, emit) => _read(emit, null));
    on<StudentFeesYearChosen>((event, emit) => _read(emit, event.yearId));
    on<StudentFeesRefreshed>((event, emit) {
      final shown = state;
      return _read(emit, shown is StudentFeesLoaded ? shown.yearId : null);
    });
    on<StudentFeesAccountChanged>((event, emit) {
      if (state case final StudentFeesLoaded loaded) {
        emit(StudentFeesLoaded(event.account, loaded.years, event.account.academicYearId));
      }
    });
    on<StudentFeesReceiptOpened>(_onReceiptOpened);
  }

  final FeesRepository _fees;
  final FileOpening _opening;
  final String studentId;
  final FeeYearsLoader? _loadYears;
  List<AcademicYear>? _years;

  /// Counts the reads, so an answer to an earlier one is dropped.
  int _round = 0;

  Future<void> _read(Emitter<StudentFeesState> emit, String? yearId) async {
    final round = ++_round;
    emit(const StudentFeesLoading());
    try {
      final years = _years ??= await _loadYears?.call() ?? const [];
      final account = await _fees.account(studentId, academicYearId: yearId);
      if (round != _round) return;
      emit(StudentFeesLoaded(account, years, account?.academicYearId ?? yearId ?? _currentOf(years)));
    } on ApiFailure catch (failure) {
      if (round == _round) emit(StudentFeesFailed(failure));
    }
  }

  static String? _currentOf(List<AcademicYear> years) => years.where((year) => year.isCurrent).firstOrNull?.id;

  Future<void> _onReceiptOpened(StudentFeesReceiptOpened event, Emitter<StudentFeesState> emit) async {
    final loaded = state;
    if (loaded is! StudentFeesLoaded || loaded.opening != null) return;
    final round = _round;
    final asking = loaded.copyWith(opening: () => event.receiptId, receiptFailure: () => null, phoneRefused: false);
    emit(asking);
    try {
      final opened = await _opening.open(await _fees.receiptLink(event.receiptId));
      if (round == _round && state is StudentFeesLoaded) {
        emit((state as StudentFeesLoaded).copyWith(opening: () => null, phoneRefused: !opened));
      }
    } on ApiFailure catch (failure) {
      // A year chosen meanwhile replaced the tab, and a refusal about the old one is no news for the new. A change made
      // meanwhile in a Modify Fees sheet is kept: the answer is put on the account as it stands now.
      if (round == _round && state is StudentFeesLoaded) {
        emit((state as StudentFeesLoaded).copyWith(opening: () => null, receiptFailure: () => failure));
      }
    }
  }
}
