import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/features/exams/data/exam_models.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';

class ExamsRepositoryImpl implements ExamsRepository {
  const new({required this._api});

  final ApiClient _api;

  static String _path(String id) => 'exams/${Uri.encodeComponent(id)}';

  @override
  Future<List<Exam>> exams(String institutionId, {String? academicYearId}) => _api.data(
    'exams',
    query: {'institutionId': institutionId, 'academicYearId': ?academicYearId},
    parse: ExamModels.exams,
  );

  @override
  Future<List<Exam>> examsOfChild(String studentId) =>
      _api.data('exams', query: {'studentId': studentId}, parse: ExamModels.exams);

  @override
  Future<Exam> create(
    String institutionId, {
    required String name,
    required ExamType type,
    required String startDate,
    required String endDate,
    String? academicYearId,
  }) => _api.data(
    'exams',
    method: HttpMethod.post,
    body: ExamModels.createBody(
      institutionId,
      name: name,
      type: type,
      startDate: startDate,
      endDate: endDate,
      academicYearId: academicYearId,
    ),
    parse: ExamModels.exam,
  );

  @override
  Future<Exam> update(
    Exam exam, {
    required String name,
    required ExamType type,
    required String startDate,
    required String endDate,
  }) => _api.data(
    _path(exam.id),
    method: HttpMethod.patch,
    body: ExamModels.updateBody(exam, name: name, type: type, startDate: startDate, endDate: endDate),
    parse: ExamModels.exam,
  );

  @override
  Future<void> deactivate(String id) => _api.data(_path(id), method: HttpMethod.delete, parse: (_) {});

  @override
  Future<Exam> publishDatesheet(String id) =>
      _api.data('${_path(id)}/datesheet/publish', method: HttpMethod.post, parse: ExamModels.exam);
}
