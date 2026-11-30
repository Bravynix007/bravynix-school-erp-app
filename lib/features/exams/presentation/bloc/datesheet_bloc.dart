import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';

final class PaperRemoved extends ListEvent {
  const new(this.paper);

  final ExamPaper paper;

  @override
  List<Object?> get props => [paper];
}

/// A section chosen to read the papers of, or null for every section's.
final class DatesheetSectionChosen extends ListEvent {
  const new(this.sectionId);

  final String? sectionId;

  @override
  List<Object?> get props => [sectionId];
}

/// The papers of one exam in the order they are sat (EXM-05), and removing one (EXM-08). It reads every section's until
/// one is chosen.
class DatesheetBloc extends ListBloc<ExamPaper> {
  new(this._papers, this.examId) {
    on<PaperRemoved>((event, emit) => change(emit, event.paper, event.paper.id, () => _papers.remove(event.paper.id)));
    on<DatesheetSectionChosen>((event, emit) {
      sectionId = event.sectionId;
      add(const ListRequested());
    });
  }

  final ExamPapersRepository _papers;
  final String examId;

  /// The section chosen; null while every section's papers are read.
  String? sectionId;

  @override
  Future<List<ExamPaper>> read() => _papers.papers(examId, sectionId: sectionId);
}
