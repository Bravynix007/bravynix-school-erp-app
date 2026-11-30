import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_sheet_bloc.dart';
import 'package:equatable/equatable.dart';

sealed class StudentMarksEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Save what is typed for the papers changed. A paper left blank that holds no mark is left as it is.
final class StudentMarksSaveRequested extends StudentMarksEvent {
  const new(this.entries);

  final List<PaperEntry> entries;

  @override
  List<Object?> get props => [entries];
}

sealed class StudentMarksState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The marks are being edited; [failure] is why the last save was refused, and what is typed stays on the screen.
class StudentMarksEditing extends StudentMarksState {
  const new({this.failure});

  final ApiFailure? failure;

  @override
  List<Object?> get props => [failure];
}

class StudentMarksSaving extends StudentMarksState {
  const new();
}

/// Every mark went through; the screen goes back to the results, which read the section again.
class StudentMarksSaved extends StudentMarksState {
  const new();
}

/// One student's marks across the papers of an exam, corrected by an Owner or an Admin (EXM-18). Each paper is saved as
/// that student's line alone, so nobody else's marks are touched; a Locked paper is not edited. What is wrong with a mark
/// is said under its paper, as `mark.<paper ID>`, whether the form found it or the server did.
class StudentMarksBloc extends Bloc<StudentMarksEvent, StudentMarksState> {
  new(this._sheets, this.examId, this.studentId, this.papers) : super(const StudentMarksEditing()) {
    on<StudentMarksSaveRequested>(_onSave);
  }

  final MarksSheetsRepository _sheets;
  final String examId;
  final String studentId;

  /// The papers and the marks the student holds on them now.
  final List<PaperMark> papers;

  Future<void> _onSave(StudentMarksSaveRequested event, Emitter<StudentMarksState> emit) async {
    if (state is! StudentMarksEditing) return;
    final (lines, problem) = _lines(event.entries);
    if (problem != null) {
      emit(StudentMarksEditing(failure: problem));
      return;
    }
    emit(const StudentMarksSaving());
    try {
      await _sheets.saveStudentMarks(examId, studentId, lines);
      emit(const StudentMarksSaved());
    } on ApiFailure catch (failure) {
      emit(StudentMarksEditing(failure: _underPapers(failure, lines)));
    }
  }

  /// The lines to send, or what is wrong with what was typed. Nothing to send is not a save.
  (List<PaperMarkLine>, ApiFailure?) _lines(List<PaperEntry> entries) {
    final lines = <PaperMarkLine>[];
    final errors = <FieldError>[];
    for (final entry in entries) {
      final paper = papers.where((paper) => paper.paperId == entry.paperId).firstOrNull;
      if (paper == null || paper.locked) continue;
      final field = MarksSheetBloc.fieldOf(entry.paperId);
      if (entry.isAbsent) {
        lines.add(PaperMarkLine(paperId: entry.paperId, isAbsent: true));
        continue;
      }
      final typed = entry.marks.trim();
      if (typed.isEmpty) {
        // A mark already held cannot be taken away here, only changed or made Absent; a paper with none stays so.
        if (paper.isAbsent || paper.marks != null) errors.add(FieldError.required(field));
        continue;
      }
      final marks = double.tryParse(typed);
      if (marks == null) {
        errors.add(FieldError(field: field, code: 'INVALID_NUMBER', message: ''));
      } else if (marks > paper.maxMarks) {
        errors.add(FieldError(field: field, code: 'MARKS_ABOVE_MAX', message: ''));
      } else {
        lines.add(PaperMarkLine(paperId: entry.paperId, isAbsent: false, marks: marks));
      }
    }
    if (errors.isNotEmpty) return (lines, ApiFailure.invalid(errors));
    if (lines.isEmpty) return (lines, const ApiFailure(statusCode: 400, code: MarksSheetBloc.noMarksCode, message: ''));
    return (lines, null);
  }

  /// The server names a mark by its place in what was sent (`marks[1].obtainedMarks`): shown under its paper.
  ApiFailure _underPapers(ApiFailure failure, List<PaperMarkLine> sent) =>
      MarksSheetBloc.namedUnder(failure, RegExp(r'^marks\[(\d+)\]\.'), [
        for (final line in sent) MarksSheetBloc.fieldOf(line.paperId),
      ]);
}
