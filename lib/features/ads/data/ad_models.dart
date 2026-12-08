import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';

/// JSON → domain for ADS-01, and domain → body for ADS-02 and ADS-03. Unknown fields are ignored, as /v1 only ever adds
/// fields (API design 5.2).
abstract final class AdModels {
  static AdBanner banner(Object? raw) {
    final json = jsonObject(raw);
    final image = jsonObject(json['image']);
    return AdBanner(
      id: json['id'] as String,
      title: json['title'] as String,
      imageId: image['id'] as String,
      imageUrl: image['url'] as String,
      sourceImageUrl: json['sourceImageUrl'] as String?,
      linkUrl: json['linkUrl'] as String?,
      startDate: _day(json['startDate']),
      endDate: _day(json['endDate']),
      audience: AdAudience.fromCode(json['audience']) ?? (throw const FormatException('Unknown audience')),
      displayOrder: (json['displayOrder'] as num).toInt(),
      scope: EventScope.fromCode(json['scope']) ?? (throw const FormatException('Unknown scope')),
      institutionId: json['institutionId'] as String?,
      isLive: json['isLive'] as bool? ?? false,
      canEdit: json['canEdit'] as bool? ?? false,
      version: (json['version'] as num).toInt(),
    );
  }

  static List<AdBanner> banners(Object? raw) => [for (final entry in jsonList(raw)) banner(entry)];

  static DateTime _day(Object? value) =>
      Formatters.parseDay(value! as String) ?? (throw FormatException('Not a day: $value'));

  /// Every field the form holds: a link or a source address left empty is sent as `null`, which takes it away on a
  /// change.
  static Map<String, Object?> fields(AdBannerInput input) => {
    'title': input.title,
    'imageFileId': input.imageFileId,
    'sourceImageUrl': input.sourceImageUrl,
    'linkUrl': input.linkUrl,
    'startDate': Formatters.isoDay(input.startDate),
    'endDate': Formatters.isoDay(input.endDate),
    'audience': input.audience.code,
    'displayOrder': input.displayOrder,
  };

  static Map<String, Object?> createBody(AdBannerInput input, {required EventScope scope, String? institutionId}) => {
    ...fields(input),
    'scope': scope.code,
    'institutionId': ?institutionId,
  };

  static Map<String, Object?> changeBody(AdBanner banner, AdBannerInput input) => {
    'version': banner.version,
    ...fields(input),
  };
}
