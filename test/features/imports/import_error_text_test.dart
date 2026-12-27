import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/imports/presentation/view/import_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

ApiFailure _code(String code, {int status = 422}) =>
    ApiFailure(statusCode: status, code: code, message: 'server words');

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  test('the codes of an upload have their own words', () {
    final expected = {
      'FILE_NOT_READY': l10n.errorImportFileNotReady,
      'IMPORT_ALREADY_RUNNING': l10n.errorImportAlreadyRunning,
      'YEAR_NOT_ACTIVE': l10n.errorStudentYearNotActive,
    };
    for (final MapEntry(:key, :value) in expected.entries) {
      expect(importErrorText(l10n, _code(key)), value, reason: key);
    }
    expect(importErrorText(l10n, _code('NOT_FOUND', status: 404)), l10n.errorImportNotFound);
  });

  test('a 404 while looking at a run means the run is gone', () {
    expect(importStatusErrorText(l10n, _code('NOT_FOUND', status: 404)), l10n.errorImportRunGone);
    expect(importStatusErrorText(l10n, _code('IMPORT_ALREADY_RUNNING')), l10n.errorImportAlreadyRunning);
  });

  test('each reason a run read no row has its own words', () {
    final failures = {
      'CSV_HEADER_INVALID': l10n.errorImportHeaderInvalid,
      'CSV_TOO_LARGE': l10n.errorImportTooLarge,
      'CSV_UNREADABLE': l10n.errorImportUnreadable,
      'IMPORT_FAILED': l10n.errorImportFailed,
    };
    for (final MapEntry(:key, :value) in failures.entries) {
      expect(importFailureText(l10n, key), value, reason: key);
    }
    expect(failures.values.toSet(), hasLength(failures.length));
    // A code the app does not know reads as a failure of the upload, not as nothing.
    expect(importFailureText(l10n, 'SOMETHING_NEW'), l10n.errorImportFailed);
  });
}
