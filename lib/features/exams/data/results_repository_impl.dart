import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/exams/data/result_models.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';

class ResultsRepositoryImpl implements ResultsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<SectionResult> results(String examId, String sectionId) =>
      _api.data(APIEndpoint.examResults(examId), query: {'sectionId': sectionId}, parse: ResultModels.result);

  @override
  Future<PublishPreview> preview(String examId, String sectionId) =>
      _api.data(APIEndpoint.examResultsPreview(examId), query: {'sectionId': sectionId}, parse: ResultModels.preview);

  @override
  Future<void> publish(String examId, String sectionId) => _api.data(
    APIEndpoint.examPublications(examId),
    method: HttpMethod.post,
    body: {'sectionId': sectionId},
    parse: (_) {},
  );

  @override
  Future<void> withdraw(String publicationId, String reason) => _api.data(
    APIEndpoint.resultPublicationWithdraw(publicationId),
    method: HttpMethod.post,
    body: {'reason': reason},
    parse: (_) {},
  );

  @override
  Future<StudentResults> studentResults(String studentId, {String? academicYearId}) => _api.data(
    APIEndpoint.studentResults(studentId),
    query: {'academicYearId': ?academicYearId},
    parse: ResultModels.student,
  );
}
