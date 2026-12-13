import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

ApiFailure _code(String code, {int status = 422, List<FieldError> fields = const []}) =>
    ApiFailure(statusCode: status, code: code, message: 'x', fieldErrors: fields);

void main() {
  late AppLocalizations l10n;
  setUp(() => l10n = AppLocalizationsEn());

  test(
    'a banner refused for its scope or a picture that is not ready is told so, and the rest reads as everywhere',
    () {
      expect(adErrorText(l10n, _code('SCOPE_NOT_ALLOWED', status: 403)), l10n.errorAdScopeNotAllowed);
      expect(adErrorText(l10n, _code('FILE_NOT_READY')), l10n.errorFileNotArrived);
      expect(adErrorText(l10n, _code('NOT_FOUND', status: 404)), l10n.errorAdNotFound);
      expect(adErrorText(l10n, _code('VERSION_CONFLICT', status: 409)), l10n.errorVersionConflict);
    },
  );

  test('copying a picture from an address says what went wrong', () {
    expect(adImportErrorText(l10n, _code('URL_NOT_ALLOWED')), l10n.errorAdUrlNotAllowed);
    expect(adImportErrorText(l10n, _code('URL_FETCH_FAILED')), l10n.errorAdUrlFetchFailed);
  });

  test('a field says its own problem in the app’s words, an address the server found malformed included', () {
    FieldError error(String field, String code) => FieldError(field: field, code: code, message: 'server words');
    String? say(String field, String code) =>
        adFieldError(l10n, _code('VALIDATION_FAILED', status: 400, fields: [error(field, code)]), field);
    expect(say('endDate', 'OUT_OF_RANGE'), l10n.errorAdEndBeforeStart);
    expect(say('linkUrl', 'INVALID_URL'), l10n.errorAdUrlInvalid);
    expect(say('linkUrl', 'INVALID_FORMAT'), l10n.errorAdUrlInvalid);
    expect(say('url', 'INVALID_FORMAT'), l10n.errorAdUrlInvalid);
    expect(say('imageFileId', 'REQUIRED'), l10n.errorAdPictureRequired);
    expect(say('imageFileId', 'INVALID_VALUE'), l10n.errorAdPictureInvalid);
    expect(say('institutionId', 'REFERENCE_INACTIVE'), l10n.errorReferenceInactive);
  });

  test(
    'an address is taken only as the server takes it: lower-case https://, a host, no white space, 2,048 at most',
    () {
      expect(isHttpsAddress('https://school.test/a?b=c'), isTrue);
      expect(isHttpsAddress('http://school.test'), isFalse);
      expect(isHttpsAddress('https:///x'), isFalse);
      expect(isHttpsAddress('https://'), isFalse);
      expect(isHttpsAddress('https://school.test/a b'), isFalse);
      expect(isHttpsAddress('HTTPS://school.test'), isFalse);
      expect(isHttpsAddress('https://school.test/${'a' * 2028}'), isTrue);
      expect(isHttpsAddress('https://school.test/${'a' * 2029}'), isFalse);
    },
  );
}
