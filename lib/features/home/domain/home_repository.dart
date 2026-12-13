import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';

abstract interface class HomeRepository {
  /// HOME-01: every home card of the role for [scope], in one call. Throws an `ApiFailure`: 404 for an Institution or a
  /// child out of reach, 403 `CHILD_ACCESS_BLOCKED` for a blocked child.
  Future<HomeOverview> overview(HomeScope scope);
}
