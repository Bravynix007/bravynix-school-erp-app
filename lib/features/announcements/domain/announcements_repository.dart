import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';

/// Announcements and "Notify" messages (API design 10.23). Methods throw [ApiFailure].
abstract class AnnouncementsRepository {
  /// ANN-02: what the caller may send to.
  Future<AnnouncementAudiences> audiences();

  /// ANN-01: sends [draft]. A retry of the same send carries the same [idempotencyKey], so it is told once.
  Future<SentAnnouncement> send(AnnouncementDraft draft, {required String idempotencyKey});
}
