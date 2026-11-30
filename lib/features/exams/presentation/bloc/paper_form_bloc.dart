import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/core/validation/field_problems.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';
import 'package:bravynix_school_erp/features/subjects/domain/subject.dart';
import 'package:bravynix_school_erp/features/subjects/domain/subjects_repository.dart';
import 'package:equatable/equatable.dart';

/// What the form offers: the Institution's sections, the Society's subjects, and the staff based at the Institution who
/// can still be named on a paper.
class PaperOptions extends Equatable {
  const new({required this.sections, required this.subjects, required this.staff});

  final List<SectionChoice> sections;
  final List<Subject> subjects;
  final List<StaffSummary> staff;

  @override
  List<Object?> get props => [sections, subjects, staff];
}

/// What the form holds. The section and the subject are null until chosen, the days and times empty, and the marks as
/// typed; a room left empty is none, and a teacher or invigilator left null is none.
class PaperFields extends Equatable {
  const new({
    required this.examDate,
    required this.startTime,
    required this.endTime,
    required this.maxMarks,
    required this.passingMarks,
    this.sectionId,
    this.subjectId,
    this.roomName = '',
    this.subjectTeacherId,
    this.invigilatorId,
  });

  final String? sectionId;
  final String? subjectId;
  final String examDate;
  final String startTime;
  final String endTime;
  final String maxMarks;
  final String passingMarks;
  final String roomName;
  final String? subjectTeacherId;
  final String? invigilatorId;

  @override
  List<Object?> get props => [
    sectionId,
    subjectId,
    examDate,
    startTime,
    endTime,
    maxMarks,
    passingMarks,
    roomName,
    subjectTeacherId,
    invigilatorId,
  ];
}

sealed class PaperFormEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// Reads what the form offers; sent again on Try again.
final class PaperFormStarted extends PaperFormEvent {
  const new();
}

final class PaperFormSubmitted extends PaperFormEvent {
  const new(this.fields);

  final PaperFields fields;

  @override
  List<Object?> get props => [fields];
}

sealed class PaperFormState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class PaperFormLoading extends PaperFormState {
  const new();
}

class PaperFormLoadFailed extends PaperFormState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// The form is open. [failure] is why the last save was refused.
class PaperFormEditing extends PaperFormState {
  const new(this.options, {this.saving = false, this.failure});

  final PaperOptions options;
  final bool saving;
  final ApiFailure? failure;

  @override
  List<Object?> get props => [options, saving, failure];
}

class PaperFormSaved extends PaperFormState {
  const new(this.paper);

  final ExamPaper paper;

  @override
  List<Object?> get props => [paper];
}

/// Adds a paper to [exam]'s datesheet (EXM-06), or, with [existing], changes that paper (EXM-07).
class PaperFormBloc extends Bloc<PaperFormEvent, PaperFormState> {
  new(this._papers, this._options, this._subjects, this._staff, {required this.exam, this.existing})
    : super(const PaperFormLoading()) {
    on<PaperFormStarted>(_onStarted);
    on<PaperFormSubmitted>(_onSubmitted);
  }

  final ExamPapersRepository _papers;
  final SectionOptionsSource _options;
  final SubjectsRepository _subjects;
  final StaffRepository _staff;
  final Exam exam;
  final ExamPaper? existing;

  Future<void> _onStarted(PaperFormStarted event, Emitter<PaperFormState> emit) async {
    emit(const PaperFormLoading());
    try {
      // One after the other: a record's `wait` would wrap a refusal in a ParallelWaitError, and the first refusal is
      // the one to show.
      final sections = (await _options.read(exam.institutionId)).sections;
      final subjects = await _subjects.subjects();
      final staff = await _allStaff();
      emit(PaperFormEditing(PaperOptions(sections: sections, subjects: subjects, staff: staff)));
    } on ApiFailure catch (failure) {
      emit(PaperFormLoadFailed(failure));
    }
  }

  /// Every active staff member based at the Institution, page by page; one who is blocked cannot be named on a paper.
  Future<List<StaffSummary>> _allStaff() async => [
    for (final member in await allPages((page) => _staff.staff(exam.institutionId, page: page)))
      if (!member.isBlocked) member,
  ];

  Future<void> _onSubmitted(PaperFormSubmitted event, Emitter<PaperFormState> emit) async {
    if (state case final PaperFormEditing editing when !editing.saving) {
      final fields = event.fields;
      final maxMarks = int.tryParse(fields.maxMarks.trim());
      final passingMarks = int.tryParse(fields.passingMarks.trim());
      final problems = FieldProblems();
      if (existing == null) {
        // A paper that is changed keeps its section and subject, which are no longer chosen.
        problems
          ..requireChoice('sectionId', fields.sectionId)
          ..requireChoice('subjectId', fields.subjectId);
      }
      problems
        ..requireText('examDate', fields.examDate)
        ..requireText('startTime', fields.startTime)
        ..requireText('endTime', fields.endTime)
        ..requireText('maxMarks', fields.maxMarks)
        ..requireText('passingMarks', fields.passingMarks);
      if (fields.maxMarks.trim().isNotEmpty && maxMarks == null) problems.add('maxMarks', 'INVALID_NUMBER');
      if (fields.passingMarks.trim().isNotEmpty && passingMarks == null) problems.add('passingMarks', 'INVALID_NUMBER');
      if (fields.startTime.isNotEmpty && fields.endTime.isNotEmpty && fields.endTime.compareTo(fields.startTime) <= 0) {
        // `HH:MM` sorts as the times do.
        problems.add('endTime', 'OUT_OF_RANGE');
      }
      if (maxMarks == 0) problems.add('maxMarks', 'OUT_OF_RANGE');
      if (maxMarks != null && passingMarks != null && passingMarks > maxMarks) {
        problems.add('passingMarks', 'OUT_OF_RANGE');
      }
      if (problems.failure case final failure?) {
        emit(PaperFormEditing(editing.options, failure: failure));
        return;
      }
      emit(PaperFormEditing(editing.options, saving: true));
      final room = fields.roomName.trim();
      final details = PaperDetails(
        examDate: fields.examDate,
        startTime: fields.startTime,
        endTime: fields.endTime,
        maxMarks: maxMarks!,
        passingMarks: passingMarks!,
        roomName: room.isEmpty ? null : room,
        subjectTeacherId: fields.subjectTeacherId,
        invigilatorId: fields.invigilatorId,
      );
      try {
        emit(
          PaperFormSaved(
            existing == null
                ? await _papers.add(
                    exam.id,
                    sectionId: fields.sectionId!,
                    subjectId: fields.subjectId!,
                    details: details,
                  )
                : await _papers.change(existing!, details),
          ),
        );
      } on ApiFailure catch (failure) {
        emit(PaperFormEditing(editing.options, failure: failure));
      }
    }
  }
}
