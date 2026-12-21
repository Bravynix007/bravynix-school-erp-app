import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/achievements/data/achievement_models.dart';
import 'package:bravynix_school_erp/features/achievements/domain/achievement.dart';
import 'package:bravynix_school_erp/features/achievements/domain/achievements_repository.dart';

class AchievementsRepositoryImpl implements AchievementsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<Stars> stars(String studentId) =>
      _api.data(APIEndpoint.studentAchievements(studentId), parse: AchievementModels.stars);

  @override
  Future<Achievement> give(
    String studentId, {
    required StarTier tier,
    required String description,
  }) => _api.data(
    APIEndpoint.studentAchievements(studentId),
    method: HttpMethod.post,
    body: {'tier': tier.code, 'description': description},
    parse: AchievementModels.achievement,
  );

  @override
  Future<void> remove(String achievementId) => _api.data(
    APIEndpoint.achievement(achievementId),
    method: HttpMethod.delete,
    parse: (_) {},
  );
}
