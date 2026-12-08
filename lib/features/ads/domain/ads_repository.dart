import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';

/// The advertisement banners of the home carousel, kept by an Owner and an Admin (API design ADS-01 to ADS-04). Methods
/// throw [ApiFailure]. A Super Admin, a teacher and a parent are refused (403).
abstract class AdsRepository {
  /// ADS-01: the banners in scope, in display order; only the Society's and this Institution's with [institutionId]
  /// (404 for an Institution out of reach). Not paged.
  Future<List<AdBanner>> banners({String? institutionId});

  /// ADS-02: an Owner adds for the Society or for one Institution, an Admin only for an Institution of theirs (403
  /// `SCOPE_NOT_ALLOWED` otherwise). 400 for a field that is wrong, and `INVALID_VALUE` on `imageFileId` for a picture
  /// that is not a Ready banner picture of the caller.
  Future<AdBanner> create(AdBannerInput input, {required EventScope scope, String? institutionId});

  /// ADS-03: sends every field of [input] with the version that was read. 409 `VERSION_CONFLICT` when it changed
  /// meanwhile, 403 `SCOPE_NOT_ALLOWED` for an Admin and a Society banner, 404 for one that is gone.
  Future<AdBanner> change(AdBanner banner, AdBannerInput input);

  /// ADS-04: takes the banner off every list; nothing is deleted. 404 when it is already removed.
  Future<void> remove(String id);
}
