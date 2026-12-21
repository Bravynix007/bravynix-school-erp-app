import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/exams/data/exam_paper_models.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';

class ExamPapersRepositoryImpl implements ExamPapersRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<ExamPaper>> papers(String examId, {String? sectionId}) =>
      _api.data(APIEndpoint.papersForExam(examId), query: {'sectionId': ?sectionId}, parse: ExamPaperModels.papers);

  @override
  Future<List<ExamPaper>> papersOfChild(String examId, String studentId) =>
      _api.data(APIEndpoint.papersForExam(examId), query: {'studentId': studentId}, parse: ExamPaperModels.papers);

  @override
  Future<List<MyPaper>> mine(String institutionId) => _api.data(
    APIEndpoint.examPapers,
    query: {'institutionId': institutionId, 'mine': true},
    parse: ExamPaperModels.myPapers,
  );

  @override
  Future<ExamPaper> add(
    String examId, {
    required String sectionId,
    required String subjectId,
    required PaperDetails details,
  }) => _api.data(
    APIEndpoint.papersForExam(examId),
    method: HttpMethod.post,
    body: ExamPaperModels.addBody(sectionId: sectionId, subjectId: subjectId, details: details),
    parse: ExamPaperModels.paper,
  );

  @override
  Future<ExamPaper> change(ExamPaper paper, PaperDetails details) => _api.data(
    APIEndpoint.examPaper(paper.id),
    method: HttpMethod.patch,
    body: ExamPaperModels.changeBody(paper, details),
    parse: ExamPaperModels.paper,
  );

  @override
  Future<void> remove(String id) => _api.data(APIEndpoint.examPaper(id), method: HttpMethod.delete, parse: (_) {});
}
