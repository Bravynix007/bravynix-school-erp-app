import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/features/checklists/data/checklist_models.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';

class ChecklistsRepositoryImpl implements ChecklistsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<List<Checklist>> checklists() => _api.data('checklists', parse: ChecklistModels.checklists);

  @override
  Future<Checklist> checklist(String id) => _api.data(_path(id), parse: ChecklistModels.checklist);

  @override
  Future<Checklist> create({required String title, required List<String> items}) => _api.data(
    'checklists',
    method: HttpMethod.post,
    body: {
      'title': title.trim(),
      'items': [for (final text in items) text.trim()],
    },
    parse: ChecklistModels.checklist,
  );

  @override
  Future<Checklist> rename(String id, String title) => _api.data(
    _path(id),
    method: HttpMethod.patch,
    body: {'title': title.trim()},
    parse: ChecklistModels.checklist,
  );

  @override
  Future<void> delete(String id) => _api.data(_path(id), method: HttpMethod.delete, parse: (_) {});

  @override
  Future<Checklist> addItem(String id, String text) => _api.data(
    '${_path(id)}/items',
    method: HttpMethod.post,
    body: {'text': text.trim()},
    parse: ChecklistModels.checklist,
  );

  @override
  Future<Checklist> setDone(String id, String itemId, {required bool done}) => _api.data(
    _itemPath(id, itemId),
    method: HttpMethod.patch,
    body: {'isDone': done},
    parse: ChecklistModels.checklist,
  );

  @override
  Future<Checklist> removeItem(String id, String itemId) =>
      _api.data(_itemPath(id, itemId), method: HttpMethod.delete, parse: ChecklistModels.checklist);

  @override
  Future<Checklist> markAllDone(String id) =>
      _api.data('${_path(id)}/mark-all-done', method: HttpMethod.post, parse: ChecklistModels.checklist);

  static String _path(String id) => 'checklists/${Uri.encodeComponent(id)}';

  static String _itemPath(String id, String itemId) => '${_path(id)}/items/${Uri.encodeComponent(itemId)}';
}
