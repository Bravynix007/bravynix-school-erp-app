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
  }) => FeesLoaded(
    filter,
    structure ?? this.structure,
    summary,
    students ?? this.students,
    page: page ?? this.page,
    hasMore: hasMore ?? this.hasMore,
    loadingMore: loadingMore ?? this.loadingMore,
    moreFailure: moreFailure,
    deleting: deleting,
    deleteFailure: deleteFailure,
    deactivated: deactivated,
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
  ];
}

/// Manage Fees (PRD 8.1): the fee structure of the chosen class or section, the tiles over its students, and the
/// students with what each has paid. The screen passes the year, class and section chosen on to it.
class FeesBloc extends Bloc<FeesEvent, FeesState> {
  new(this._fees, this.institutionId) : super(const FeesChooseClass()) {
    on<FeesFiltered>((event, emit) {
      _filter = event.filter;
      return _read(emit);
    });
    on<FeesRefreshed>((event, emit) => _read(emit));
    on<FeesMoreRequested>(_onMore);
    on<FeesStructureDeactivated>(_onDeactivated);
  }

  final FeesRepository _fees;
  final String institutionId;
  StudentFilter _filter = const StudentFilter();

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
      );
      if (round == _round) {
        emit(
          FeesLoaded(
            _filter,
            structure,
            page.summary,
            page.students.items,
            hasMore: page.students.hasMore,
          ),
        );
      }
    } on ApiFailure catch (failure) {
      if (round == _round) emit(FeesFailed(failure));
    }
  }

  Future<void> _onMore(FeesMoreRequested event, Emitter<FeesState> emit) async {
    final loaded = state;
    final classId = _filter.classId;
    if (loaded is! FeesLoaded || !loaded.hasMore || loaded.loadingMore || loaded.deleting || classId == null) return;
    final round = _round;
    emit(loaded.copyWith(loadingMore: true));
    try {
      final next = await _fees.summary(
        institutionId: institutionId,
        classId: classId,
        sectionId: _filter.sectionId,
        academicYearId: _filter.academicYearId,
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
