import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// The words for what a banner is.
abstract final class AdText {
  static String audience(AppLocalizations l10n, AdAudience audience) => switch (audience) {
    AdAudience.everyone => l10n.adAudienceEveryone,
    AdAudience.parents => l10n.adAudienceParents,
    AdAudience.staff => l10n.adAudienceStaff,
  };
}
