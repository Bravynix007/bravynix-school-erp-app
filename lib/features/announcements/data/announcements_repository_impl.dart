import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/announcements/data/announcement_models.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcements_repository.dart';

class AnnouncementsRepositoryImpl implements AnnouncementsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<AnnouncementAudiences> audiences() =>
      _api.data(APIEndpoint.announcementsAudiences, parse: AnnouncementModels.audiences);

  @override
  Future<SentAnnouncement> send(AnnouncementDraft draft, {required String idempotencyKey}) => _api.data(
    APIEndpoint.announcements,
    method: HttpMethod.post,
    body: AnnouncementModels.body(draft),
    idempotencyKey: idempotencyKey,
    parse: AnnouncementModels.sent,
  );
}
