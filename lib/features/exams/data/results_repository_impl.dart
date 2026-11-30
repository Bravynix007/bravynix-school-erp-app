import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/features/exams/data/result_models.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';

class ResultsRepositoryImpl implements ResultsRepository {
  const new({required this._api});

  final ApiClient _api;

  static String _of(String examId) => 'exams/${Uri.encodeComponent(examId)}';

  @override
  Future<SectionResult> results(String examId, String sectionId) =>
      _api.data('${_of(examId)}/results', query: {'sectionId': sectionId}, parse: ResultModels.result);

  @override
  Future<PublishPreview> preview(String examId, String sectionId) =>
      _api.data('${_of(examId)}/results/preview', query: {'sectionId': sectionId}, parse: ResultModels.preview);

  @override
  Future<void> publish(String examId, String sectionId) => _api.data(
    '${_of(examId)}/publications',
    method: HttpMethod.post,
    body: {'sectionId': sectionId},
    parse: (_) {},
  );

  @override
  Future<void> withdraw(String publicationId, String reason) => _api.data(
    'result-publications/${Uri.encodeComponent(publicationId)}/withdraw',
    method: HttpMethod.post,
    body: {'reason': reason},
    parse: (_) {},
  );

  @override
  Future<StudentResults> studentResults(String studentId, {String? academicYearId}) => _api.data(
    'students/${Uri.encodeComponent(studentId)}/results',
    query: {'academicYearId': ?academicYearId},
    parse: ResultModels.student,
  );
}
