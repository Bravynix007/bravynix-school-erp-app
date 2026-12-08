import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';

/// The person's own checklists (API design CHK-01 to CHK-09). Methods throw [ApiFailure]. Every write answers the
/// checklist as it now is, with its items.
abstract class ChecklistsRepository {
  /// CHK-01: every checklist as a card with its progress, the one changed last first. Not paged.
  Future<List<Checklist>> checklists();

  /// CHK-03: one checklist with its items.
  Future<Checklist> checklist(String id);

  /// CHK-02: adds a checklist with 1 to 100 points.
  Future<Checklist> create({required String title, required List<String> items});

  /// CHK-04: renames it.
  Future<Checklist> rename(String id, String title);

  /// CHK-05: deletes it for good.
  Future<void> delete(String id);

  /// CHK-06: adds a point.
  Future<Checklist> addItem(String id, String text);

  /// CHK-07: ticks or unticks a point.
  Future<Checklist> setDone(String id, String itemId, {required bool done});

  /// CHK-08: removes a point.
  Future<Checklist> removeItem(String id, String itemId);

  /// CHK-09: ticks every point.
  Future<Checklist> markAllDone(String id);
}
