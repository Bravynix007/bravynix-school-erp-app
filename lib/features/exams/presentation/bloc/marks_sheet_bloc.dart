import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:equatable/equatable.dart';

/// What the screen is doing for the person: nothing, saving the marks, saving them and submitting the sheet, or an
/// admin's step on the sheet (verify and lock, cancel, and the Owner's unlock).
enum MarksWork { none, saving, submitting, locking, cancelling, unlocking }

/// What went through, so the screen says so once.
enum MarksNotice { saved, submitted, locked, cancelled, unlocked }

sealed class MarksSheetEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Reads the sheet; sent again on Try again and after a conflict.
final class MarksSheetRequested extends MarksSheetEvent {
  const new();
}

/// Save what is typed, as a Draft or as a correction of a Submitted sheet. A student left without marks is left out.
final class MarksSaveRequested extends MarksSheetEvent {
  const new(this.entries);

  final List<MarkEntry> entries;

  @override
  List<Object?> get props => [entries];
}

/// Save what is typed and then submit the sheet, once every student has marks or is Absent.
final class MarksSubmitRequested extends MarksSheetEvent {
  const new(this.entries);

  final List<MarkEntry> entries;

  @override
  List<Object?> get props => [entries];
}

/// An admin verifies the sheet: Submitted to Locked, with the admin as "Verified By" (EXM-15).
final class MarksLockRequested extends MarksSheetEvent {
  const new();
}

/// An admin cancels a Draft or Submitted sheet, saying why (EXM-16); the paper is free for a new Draft.
final class MarksCancelRequested extends MarksSheetEvent {
  const new(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}

/// The Society Owner takes a Locked sheet back to Submitted, saying why (EXM-24).
final class MarksUnlockRequested extends MarksSheetEvent {
  const new(this.reason);

  final String reason;

  @override
  List<Object?> get props => [reason];
}

sealed class MarksSheetState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class MarksSheetLoading extends MarksSheetState {
  const new();
}

class MarksSheetFailed extends MarksSheetState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The sheet as the server has it. [failure] is why the last save or submit was refused, and [notice] what went
/// through; the marks typed stay on the screen either way.
class MarksSheetReady extends MarksSheetState {
  const new(this.sheet, {this.work = MarksWork.none, this.failure, this.notice});

  final MarksSheet sheet;
  final MarksWork work;
  final ApiFailure? failure;
  final MarksNotice? notice;

  @override
  List<Object?> get props => [sheet, work, failure, notice];
}

/// The marks of one paper: the roll, the marks and Absent of each student, saved as a Draft (EXM-12), corrected while
/// Submitted, and submitted for checking (EXM-13). What is wrong with a mark is said under its student, as `mark.<enrolment
/// ID>`, whether the form found it or the server did.
class MarksSheetBloc extends Bloc<MarksSheetEvent, MarksSheetState> {
  new(this._sheets, this.paperId) : super(const MarksSheetLoading()) {
    on<MarksSheetRequested>(_onRequested);
    on<MarksSaveRequested>((event, emit) => _onSave(event.entries, submit: false, emit: emit));
    on<MarksSubmitRequested>((event, emit) => _onSave(event.entries, submit: true, emit: emit));
    on<MarksLockRequested>(
      (event, emit) => _step(
        emit,
        MarksWork.locking,
        MarksNotice.locked,
        (info) => info.status == SheetStatus.submitted,
        (info) => _sheets.lock(info.id, info.version),
      ),
    );
    on<MarksUnlockRequested>(
      (event, emit) => _step(
        emit,
        MarksWork.unlocking,
        MarksNotice.unlocked,
        (info) => info.status == SheetStatus.locked,
        (info) => _sheets.unlock(info.id, info.version, event.reason),
      ),
    );
    on<MarksCancelRequested>(_onCancel);
  }

  final MarksSheetsRepository _sheets;
  final String paperId;

  /// The field a mark's refusal is shown under.
  static String fieldOf(String enrolmentId) => 'mark.$enrolmentId';

  /// A save with nothing to save.
  static const noMarksCode = 'MARKS_NONE';

  /// A mark as typed: its number, or what is wrong with it under [field] (not a number, or above what the paper is marked
  /// out of). Both marks screens check a mark this way.
  static (double?, FieldError?) checkedMark(String typed, int maxMarks, String field) {
    final marks = double.tryParse(typed);
    if (marks == null) return (null, FieldError(field: field, code: 'INVALID_NUMBER', message: ''));
    if (marks > maxMarks) return (null, FieldError(field: field, code: 'MARKS_ABOVE_MAX', message: ''));
    return (marks, null);
  }

  Future<void> _onRequested(MarksSheetRequested event, Emitter<MarksSheetState> emit) async {
    emit(const MarksSheetLoading());
    try {
      emit(MarksSheetReady(await _sheets.sheet(paperId)));
    } on ApiFailure catch (failure) {
      emit(MarksSheetFailed(failure));
    }
  }

  Future<void> _onSave(List<MarkEntry> entries, {required bool submit, required Emitter<MarksSheetState> emit}) async {
    if (state case final MarksSheetReady ready when ready.work == MarksWork.none && ready.sheet.editable) {
      final sheet = ready.sheet;
      // A Submitted sheet is whole already: a correction of it leaves nobody without marks (the server refuses it else).
      final (lines, problem) = _lines(
        sheet,
        entries,
        requireAll: submit || sheet.info?.status == SheetStatus.submitted,
      );
      if (problem != null) {
        emit(MarksSheetReady(sheet, failure: problem));
        return;
      }
      emit(MarksSheetReady(sheet, work: submit ? MarksWork.submitting : MarksWork.saving));
      var saved = sheet;
      try {
        saved = await _sheets.save(paperId, lines: lines, version: sheet.info?.version);
        if (submit && saved.info != null) {
          saved = await _sheets.submit(saved.info!.id, saved.info!.version);
          emit(MarksSheetReady(saved, notice: MarksNotice.submitted));
          return;
        }
        emit(MarksSheetReady(saved, notice: MarksNotice.saved));
      } on ApiFailure catch (failure) {
        // A save that went through before the submit was refused is kept, so the next try sends the new version.
        emit(MarksSheetReady(saved, failure: _underStudents(failure, lines)));
      }
    }
  }

  /// One step of an admin on the sheet: [allowed] says whether the sheet is where the step starts, and [run] takes it. A
  /// refusal is kept above the buttons with the sheet as it was.
  Future<void> _step(
    Emitter<MarksSheetState> emit,
    MarksWork work,
    MarksNotice notice,
    bool Function(SheetInfo info) allowed,
    Future<MarksSheet> Function(SheetInfo info) run,
  ) async {
    if (state case final MarksSheetReady ready when ready.work == MarksWork.none) {
      final info = ready.sheet.info;
      if (info == null || !allowed(info)) return;
      emit(MarksSheetReady(ready.sheet, work: work));
      try {
        emit(MarksSheetReady(await run(info), notice: notice));
      } on ApiFailure catch (failure) {
        emit(MarksSheetReady(ready.sheet, failure: failure));
      }
    }
  }

  /// A cancelled sheet leaves the paper with no live sheet, so the paper is read again: a blank sheet to start over.
  Future<void> _onCancel(MarksCancelRequested event, Emitter<MarksSheetState> emit) async {
    if (state case final MarksSheetReady ready when ready.work == MarksWork.none) {
      final info = ready.sheet.info;
      if (info == null || !info.status.editable) return;
      emit(MarksSheetReady(ready.sheet, work: MarksWork.cancelling));
      try {
        await _sheets.cancel(info.id, info.version, event.reason);
      } on ApiFailure catch (failure) {
        emit(MarksSheetReady(ready.sheet, failure: failure));
        return;
      }
      emit(const MarksSheetLoading());
      try {
        emit(MarksSheetReady(await _sheets.sheet(paperId), notice: MarksNotice.cancelled));
      } on ApiFailure catch (failure) {
        emit(MarksSheetFailed(failure));
      }
    }
  }

  /// The lines to send, or what is wrong with what was typed. A student with nothing typed is left out of a Draft;
  /// a submit needs every student marked.
  (List<MarkLine>, ApiFailure?) _lines(MarksSheet sheet, List<MarkEntry> entries, {required bool requireAll}) {
    final lines = <MarkLine>[];
    final errors = <FieldError>[];
    // A save replaces each line whole, so a remark already on it goes back with it.
    final remarks = {for (final line in sheet.lines) line.enrolmentId: line.remarks};
    for (final entry in entries) {
      final field = fieldOf(entry.enrolmentId);
      final remark = remarks[entry.enrolmentId];
      if (entry.isAbsent) {
        lines.add(MarkLine(enrolmentId: entry.enrolmentId, isAbsent: true, remarks: remark));
        continue;
      }
      final typed = entry.marks.trim();
      if (typed.isEmpty) {
        if (requireAll) errors.add(FieldError.required(field));
        continue;
      }
      final (marks, error) = checkedMark(typed, sheet.paper.maxMarks, field);
      if (error != null) {
        errors.add(error);
      } else {
        lines.add(MarkLine(enrolmentId: entry.enrolmentId, isAbsent: false, marks: marks, remarks: remark));
      }
    }
    if (errors.isNotEmpty) return (lines, ApiFailure.invalid(errors));
    if (lines.isEmpty) return (lines, const ApiFailure(statusCode: 400, code: noMarksCode, message: ''));
    return (lines, null);
  }

  /// The server names a line by its place in what was sent (`lines[2].obtainedMarks`): shown under its student.
  ApiFailure _underStudents(ApiFailure failure, List<MarkLine> sent) =>
      namedUnder(failure, RegExp(r'^lines\[(\d+)\]\.'), [for (final line in sent) fieldOf(line.enrolmentId)]);

  /// [failure] with each refusal that names an item by its place in what was sent (matched by [place], whose first group
  /// is the number) said under that item's field in [fields] instead.
  static ApiFailure namedUnder(ApiFailure failure, RegExp place, List<String> fields) {
    var named = false;
    final errors = <FieldError>[];
    for (final error in failure.fieldErrors) {
      final index = int.tryParse(place.firstMatch(error.field)?.group(1) ?? '');
      if (index == null || index >= fields.length) {
        errors.add(error);
        continue;
      }
      named = true;
      errors.add(FieldError(field: fields[index], code: error.code, message: error.message));
    }
    if (!named) return failure;
    return ApiFailure(
      statusCode: failure.statusCode,
      code: failure.code,
      message: failure.message,
      requestId: failure.requestId,
      fieldErrors: errors,
      details: failure.details,
    );
  }
}
