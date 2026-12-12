import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:equatable/equatable.dart';

/// Who sees a banner in the home carousel (ADS-02): everyone, only parents (and students), or only staff.
enum AdAudience {
  everyone(1),
  parents(2),
  staff(3);

  new(this.code);

  final int code;

  static AdAudience? fromCode(Object? code) {
    for (final audience in values) {
      if (audience.code == code) return audience;
    }
    return null;
  }
}

/// The most a banner's title, address and display order hold (API design ADS-02).
const maxAdTitle = 100;
const maxAdUrl = 2048;
const maxAdDisplayOrder = 999;

final _whitespace = RegExp(r'\s');

/// Whether [text] is an https address the server would take (ADS-02, `^https://\S+$`): a lower-case `https://`, a host,
/// no white space, at most 2,048 characters.
bool isHttpsAddress(String text) {
  if (text.length > maxAdUrl || !text.startsWith('https://') || _whitespace.hasMatch(text)) return false;
  return Uri.tryParse(text)?.host.isNotEmpty ?? false;
}

/// A promotional banner of the Society or of one Institution (PRD 7.14).
class AdBanner extends Equatable {
  const new({
    required this.id,
    required this.title,
    required this.imageId,
    required this.imageUrl,
    required this.startDate,
    required this.endDate,
    required this.audience,
    required this.displayOrder,
    required this.scope,
    required this.isLive,
    required this.canEdit,
    required this.version,
    this.institutionId,
    this.sourceImageUrl,
    this.linkUrl,
  });

  final String id;
  final String title;

  /// The picture, a public file: its [imageUrl] opens in a browser, and is what "Copy image link" copies.
  final String imageId;
  final String imageUrl;

  /// The address the picture was copied from, when it was imported from one.
  final String? sourceImageUrl;
  final String? linkUrl;
  final DateTime startDate;
  final DateTime endDate;
  final AdAudience audience;
  final int displayOrder;
  final EventScope scope;
  final String? institutionId;

  /// Today is one of its days.
  final bool isLive;

  /// Whether the person sees Edit and Delete: an Admin does not for the Society's banners.
  final bool canEdit;
  final int version;

  @override
  List<Object?> get props => [
    id,
    title,
    imageId,
    imageUrl,
    sourceImageUrl,
    linkUrl,
    startDate,
    endDate,
    audience,
    displayOrder,
    scope,
    institutionId,
    isLive,
    canEdit,
    version,
  ];
}

/// What the form holds for a banner. A [linkUrl] or [sourceImageUrl] left empty is none.
class AdBannerInput extends Equatable {
  const new({
    required this.title,
    required this.imageFileId,
    required this.startDate,
    required this.endDate,
    required this.audience,
    required this.displayOrder,
    this.sourceImageUrl,
    this.linkUrl,
  });

  final String title;
  final String imageFileId;
  final String? sourceImageUrl;
  final String? linkUrl;
  final DateTime startDate;
  final DateTime endDate;
  final AdAudience audience;
  final int displayOrder;

  @override
  List<Object?> get props => [
    title,
    imageFileId,
    sourceImageUrl,
    linkUrl,
    startDate,
    endDate,
    audience,
    displayOrder,
  ];
}
