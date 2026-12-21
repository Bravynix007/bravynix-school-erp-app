import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:equatable/equatable.dart';

sealed class FeesEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The year, class or section chosen changed: the structure and the tiles are read for it.
final class FeesFiltered extends FeesEvent {
  const new(this.filter);

  final StudentFilter filter;

  @override
  List<Object?> get props => [filter];
}

/// A payment status chosen on the chips over the list, or null for All: the list is read again for it, and the tiles
/// and the structure stay as they are.
final class FeesStatusChosen extends FeesEvent {
  const new(this.status);

  final FeePaymentStatus? status;

  @override
  List<Object?> get props => [status];
}

/// Try again, and coming back from a form that saved: read the same class again.
final class FeesRefreshed extends FeesEvent {
  const new();
}

/// Load more, at the end of the list.
final class FeesMoreRequested extends FeesEvent {
  const new();
}

/// Delete on the Fees Breakdown card, after the confirmation (FEE-05).
final class FeesStructureDeactivated extends FeesEvent {
  const new();
}

sealed class FeesState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// No class is chosen, and the fee APIs want one.
final class FeesChooseClass extends FeesState {
  const new();
}

final class FeesLoading extends FeesState {
  const new();
}

final class FeesFailed extends FeesState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The structure that applies (null when none does), the tiles, and the pages of students read so far.
/// [deleting], [deleteFailure] and [deactivated] are those of the Delete on the card: it is on its way, why it was
/// refused, and that it went through (the card is then gone).
final class FeesLoaded extends FeesState {
  const new(
    this.filter,
    this.structure,
    this.summary,
    this.students, {
    this.page = 1,
    this.hasMore = false,
    this.loadingMore = false,
    this.moreFailure,
    this.deleting = false,
    this.deleteFailure,
    this.deactivated = false,
    this.status,
    this.changingStatus = false,
    this.statusFailure,
  });

  final StudentFilter filter;
  final FeeStructure? structure;
  final FeeSummary summary;
  final List<FeeStudentRow> students;
  final int page;
  final bool hasMore;
  final bool loadingMore;
  final ApiFailure? moreFailure;
  final bool deleting;
  final ApiFailure? deleteFailure;
  final bool deactivated;

  /// The status the list keeps to (null is every student), whether the list is being read for a status just chosen,
  /// and why that read failed (the list is then the one of the status before).
  final FeePaymentStatus? status;
  final bool changingStatus;
  final ApiFailure? statusFailure;

  FeesLoaded copyWith({
    FeeStructure? structure,
    List<FeeStudentRow>? students,
    int? page,
    bool? hasMore,
    bool? loadingMore,
    ApiFailure? moreFailure,
    bool deleting = false,
    ApiFailure? deleteFailure,
    bool deactivated = false,
    FeePaymentStatus? status,
    bool? changingStatus,
    ApiFailure? statusFailure,
    bool clearStatus = false,
    FeeSummary? summary,
  }) => FeesLoaded(
    filter,
    structure ?? this.structure,
    summary ?? this.summary,
    students ?? this.students,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailure: moreFailure,
    deleting: deleting,
    deleteFailure: deleteFailure,
    deactivated: deactivated,
    status: clearStatus ? null : status ?? this.status,
    changingStatus: changingStatus ?? this.changingStatus,
    statusFailure: statusFailure,
  );

  @override
  List<Object?> get props => [
    filter,
    structure,
    summary,
    students,
    page,
    hasMore,
    loadingMore,
    moreFailure,
    deleting,
    deleteFailure,
    deactivated,
    status,
    changingStatus,
    statusFailure,
  ];
}

/// Manage Fees (PRD 8.1): the fee structure of the chosen class or section, the tiles over its students, and the
/// students with what each has paid. The screen passes the year, class and section chosen on to it.
class FeesBloc extends Bloc<FeesEvent, FeesState> {
  new(this._fees, this.institutionId) : super(const FeesChooseClass()) {
    on<FeesFiltered>((event, emit) {
      _filter = event.filter;
      // Another class has other students: the chips start again at All.
      _status = null;
      return _read(emit);
    });
    on<FeesStatusChosen>(_onStatus);
    on<FeesRefreshed>((event, emit) => _read(emit));
    on<FeesMoreRequested>(_onMore);
    on<FeesStructureDeactivated>(_onDeactivated);
  }

  final FeesRepository _fees;
  final String institutionId;
  StudentFilter _filter = const StudentFilter();
  FeePaymentStatus? _status;

  /// Counts the reads, so an answer to an earlier one can tell it is out of date and is dropped.
  int _round = 0;

  Future<void> _read(Emitter<FeesState> emit) async {
    final classId = _filter.classId;
    final round = ++_round;
    if (classId == null) {
      emit(const FeesChooseClass());
      return;
    }
    emit(const FeesLoading());
    try {
      final structure = await _fees.structure(
        institutionId: institutionId,
        classId: classId,
        sectionId: _filter.sectionId,
        academicYearId: _filter.academicYearId,
      );
      final page = await _fees.summary(
        institutionId: institutionId,
        classId: classId,
        sectionId: _filter.sectionId,
        academicYearId: _filter.academicYearId,
        paymentStatus: _status,
      );
      if (round == _round) {
        emit(
          FeesLoaded(
            _filter,
            structure,
            page.summary,
            page.students.items,
            hasMore: page.students.hasMore,
            status: _status,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (round == _round) emit(FeesFailed(failure));
    }
  }

  Future<void> _onStatus(FeesStatusChosen event, Emitter<FeesState> emit) async {
    final loaded = state;
    final classId = _filter.classId;
    if (loaded is! FeesLoaded || loaded.deleting || classId == null) return;
    if (event.status == loaded.status) return;
    final round = ++_round;
    // The chip chosen shows at once, over the list it replaces, which is kept until the new one is read. A chip chosen
    // while another is being read takes over: the answer to the first is dropped.
    // A next page being read is dropped with the round, so it no longer waits for an answer.
    emit(
      loaded.copyWith(
        status: event.status,
        clearStatus: event.status == null,
        changingStatus: true,
        loadingMore: false,
      ),
    );
    try {
      final page = await _fees.summary(
        institutionId: institutionId,
        classId: classId,
        sectionId: _filter.sectionId,
        academicYearId: _filter.academicYearId,
        paymentStatus: event.status,
      );
      if (round != _round || state is! FeesLoaded) return;
      _status = event.status;
      emit(
        (state as FeesLoaded).copyWith(
          summary: page.summary,
          students: page.students.items,
          page: 1,
          hasMore: page.students.hasMore,
          status: event.status,
          clearStatus: event.status == null,
          changingStatus: false,
        ),
      );
    } on ApiFailure catch (failure) {
      // The list stays the one of the status before, and so do the chips.
      if (round == _round && state is FeesLoaded) {
        emit(
          (state as FeesLoaded).copyWith(
            status: _status,
            clearStatus: _status == null,
            changingStatus: false,
            statusFailure: failure,
          ),
        );
      }
    }
  }

  Future<void> _onMore(FeesMoreRequested event, Emitter<FeesState> emit) async {
    final loaded = state;
    final classId = _filter.classId;
    if (loaded is! FeesLoaded || !loaded.hasMore || loaded.loadingMore || loaded.deleting || classId == null) return;
    if (loaded.changingStatus) return;
    final round = _round;
    emit(loaded.copyWith(loadingMore: true));
    try {
      final next = await _fees.summary(
        institutionId: institutionId,
        classId: classId,
        sectionId: _filter.sectionId,
        academicYearId: _filter.academicYearId,
        paymentStatus: loaded.status,
        page: loaded.page + 1,
      );
      if (round == _round) {
        emit(
          loaded.copyWith(
            students: [...loaded.students, ...next.students.items],
            page: next.students.page,
            hasMore: next.students.hasMore,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (round == _round) emit(loaded.copyWith(moreFailure: failure));
    }
  }

  Future<void> _onDeactivated(FeesStructureDeactivated event, Emitter<FeesState> emit) async {
    final loaded = state;
    final structure = loaded is FeesLoaded ? loaded.structure : null;
    if (loaded is! FeesLoaded || structure == null || loaded.deleting) return;
    emit(loaded.copyWith(deleting: true));
    final round = _round;
    try {
      await _fees.deactivate(structure.id);
    } on ApiFailure catch (failure) {
      // A read that ran meanwhile (a class chosen, an Add saved) replaced the state: its answer stands.
      if (round == _round) emit(loaded.copyWith(deleteFailure: failure));
      return;
    }
    // The students move to the class's fees, or their accounts close: the tiles are read again.
    await _read(emit);
    if (state case final FeesLoaded reread) emit(reread.copyWith(deactivated: true));
  }
}
