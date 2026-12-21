import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/diary/data/diary_models.dart';
import 'package:bravynix_school_erp/features/diary/domain/diary_entry.dart';
import 'package:bravynix_school_erp/features/diary/domain/diary_repository.dart';
import 'package:bravynix_school_erp/features/subjects/data/subject_models.dart';
import 'package:bravynix_school_erp/features/subjects/domain/subject.dart';

class DiaryRepositoryImpl implements DiaryRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<DiaryEntry>> ofSection(String sectionId, String day) =>
      _api.data(APIEndpoint.diaryEntries, query: {'sectionId': sectionId, 'date': day}, parse: DiaryModels.entries);

  @override
  Future<List<DiaryEntry>> ofChild(String studentId, String day) =>
      _api.data(APIEndpoint.diaryEntries, query: {'studentId': studentId, 'date': day}, parse: DiaryModels.entries);

  @override
  Future<List<Subject>> subjects(String sectionId) =>
      _api.data(APIEndpoint.diarySubjects, query: {'sectionId': sectionId}, parse: SubjectModels.subjects);

  @override
  Future<DiaryEntry> add(String sectionId, DiaryInput input) => _api.data(
    APIEndpoint.diaryEntries,
    method: HttpMethod.post,
    body: DiaryModels.createBody(sectionId, input),
    parse: DiaryModels.entry,
  );

  @override
  Future<DiaryEntry> change(DiaryEntry entry, DiaryInput input) => _api.data(
    APIEndpoint.diaryEntry(entry.id),
    method: HttpMethod.patch,
    body: DiaryModels.changeBody(entry, input),
    parse: DiaryModels.entry,
  );

  @override
  Future<void> remove(String id) => _api.data(APIEndpoint.diaryEntry(id), method: HttpMethod.delete, parse: (_) {});
}
