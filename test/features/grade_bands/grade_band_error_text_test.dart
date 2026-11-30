import 'dart:ui';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  String text(int status, String code) =>
      gradeBandErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));

  test('writes a percentage as a person does', () {
    expect(gradeNumberText(90), '90');
    expect(gradeNumberText(0), '0');
    expect(gradeNumberText(90.5), '90.5');
    expect(gradeNumberText(70.99), '70.99');
  });

  test("says in the app's own words what each refusal of the grade band endpoints means", () {
    expect(text(409, 'DUPLICATE'), 'Another grade band of this Institution has this name.');
    expect(
      text(409, 'GRADE_BAND_OVERLAP'),
      'This range shares a percentage with another grade band. Both ends of a range are in the band.',
    );
    expect(text(404, 'NOT_FOUND'), 'This grade band could not be found. It may have been deactivated.');
    expect(text(409, 'VERSION_CONFLICT'), 'Someone else changed this. Your changes were not saved.');
  });

  test('the rest read as everywhere else', () {
    expect(text(403, 'FORBIDDEN'), "You don't have access to this.");
  });

  group('under a field', () {
    ApiFailure failure(String field, String code) => ApiFailure(
      statusCode: 409,
      code: code,
      message: 'm',
      fieldErrors: [FieldError(field: field, code: code, message: 'Server words')],
    );

    test('a taken name and an overlap are said in the app words', () {
      expect(
        gradeBandFieldError(l10n, failure('name', 'DUPLICATE'), 'name'),
        'Another grade band of this Institution has this name.',
      );
      expect(
        gradeBandFieldError(l10n, failure('minPercentage', 'GRADE_BAND_OVERLAP'), 'minPercentage'),
        'This range shares a percentage with another grade band. Both ends of a range are in the band.',
      );
    });

    test('a field left empty reads as required, and any other refusal keeps the words the server gave', () {
      expect(gradeBandFieldError(l10n, failure('name', 'REQUIRED'), 'name'), 'This field is required.');
      expect(gradeBandFieldError(l10n, failure('startTime', 'INVALID_FORMAT'), 'startTime'), 'Server words');
      expect(gradeBandFieldError(l10n, failure('gradePoint', 'INVALID_NUMBER'), 'gradePoint'), contains('number'));
    });

    test('a percentage or grade point out of range is said in the app words', () {
      expect(
        gradeBandFieldError(l10n, failure('minPercentage', 'OUT_OF_RANGE'), 'minPercentage'),
        'Enter a percentage from 0 to 100.',
      );
      expect(
        gradeBandFieldError(l10n, failure('maxPercentage', 'OUT_OF_RANGE'), 'maxPercentage'),
        'Enter a percentage from 0 to 100, not below the lowest.',
      );
      expect(
        gradeBandFieldError(l10n, failure('gradePoint', 'OUT_OF_RANGE'), 'gradePoint'),
        'Enter a grade point from 0 to 10.',
      );
    });

    test('a field the refusal does not name has nothing to say', () {
      expect(gradeBandFieldError(l10n, failure('name', 'DUPLICATE'), 'minPercentage'), isNull);
    });
  });
}
