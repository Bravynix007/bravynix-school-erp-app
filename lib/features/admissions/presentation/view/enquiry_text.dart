import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// The words of an enquiry's status, source and list group in the app's language.
abstract final class EnquiryText {
  static String status(AppLocalizations l10n, EnquiryStatus status) => switch (status) {
    EnquiryStatus.newEnquiry => l10n.enquiryStatusNew,
    EnquiryStatus.followUp => l10n.enquiryStatusFollowUp,
    EnquiryStatus.visited => l10n.enquiryStatusVisited,
    EnquiryStatus.interested => l10n.enquiryStatusInterested,
    EnquiryStatus.admitted => l10n.enquiryStatusAdmitted,
    EnquiryStatus.notInterested => l10n.enquiryStatusNotInterested,
    EnquiryStatus.closed => l10n.enquiryStatusClosed,
  };

  /// The colour of a status chip: Admitted is good news, an ended enquiry is quiet, Interested wants a push.
  static StatusTone tone(EnquiryStatus status) => switch (status) {
    EnquiryStatus.admitted => StatusTone.success,
    EnquiryStatus.notInterested || EnquiryStatus.closed => StatusTone.neutral,
    EnquiryStatus.interested => StatusTone.warning,
    EnquiryStatus.newEnquiry || EnquiryStatus.followUp || EnquiryStatus.visited => StatusTone.info,
  };

  static String source(AppLocalizations l10n, EnquirySource source) => switch (source) {
    EnquirySource.walkIn => l10n.enquirySourceWalkIn,
    EnquirySource.phoneCall => l10n.enquirySourcePhoneCall,
    EnquirySource.reference => l10n.enquirySourceReference,
    EnquirySource.newspaper => l10n.enquirySourceNewspaper,
    EnquirySource.pamphlet => l10n.enquirySourcePamphlet,
    EnquirySource.hoarding => l10n.enquirySourceHoarding,
    EnquirySource.website => l10n.enquirySourceWebsite,
    EnquirySource.socialMedia => l10n.enquirySourceSocialMedia,
    EnquirySource.other => l10n.enquirySourceOther,
  };

  static String group(AppLocalizations l10n, EnquiryGroup group) => switch (group) {
    EnquiryGroup.all => l10n.admissionsGroupAll,
    EnquiryGroup.pending => l10n.admissionsGroupPending,
    EnquiryGroup.joined => l10n.admissionsGroupJoined,
    EnquiryGroup.ended => l10n.admissionsGroupEnded,
  };
}
