import 'dart:ui';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  ApiFailure refusal(int status, String code, {List<FieldError> fields = const [], Map<String, Object?>? details}) =>
      ApiFailure(
        statusCode: status,
        code: code,
        message: 'server words',
        fieldErrors: fields,
        details: details ?? const {},
      );
  FieldError field(String name, String code) => FieldError(field: name, code: code, message: 'Server words');

  group('what a save or submit is refused with', () {
    test("is said in the app's own words", () {
      String text(int status, String code) => marksErrorText(l10n, refusal(status, code));
      expect(text(400, 'MARKS_NONE'), 'Enter marks for at least one student, or mark a student Absent.');
      expect(text(422, 'MARKS_ABOVE_MAX'), 'A mark is above the most this paper is marked out of.');
      expect(text(409, 'SHEET_NOT_EDITABLE'), 'This sheet is locked or cancelled and can no longer be changed.');
      expect(text(403, 'NOT_ASSIGNED'), 'Only the subject teacher of this paper can enter its marks.');
      expect(text(404, 'NOT_FOUND'), 'This paper could not be found. It may have been removed.');
      expect(text(422, 'STUDENT_NOT_IN_SECTION'), 'A student is not in this section on the day of the paper.');
      expect(text(409, 'VERSION_CONFLICT'), 'Someone else changed this. Your changes were not saved.');
      expect(text(403, 'FORBIDDEN'), "You don't have access to this.");
      expect(text(409, 'INVALID_STATE'), contains('not where it was when you opened it'));
      expect(text(409, 'RESULT_PUBLISHED'), contains('The result of this section is published'));
    });

    test('counts the students still without marks, from the refusal that names them', () {
      expect(
        marksErrorText(l10n, refusal(422, 'MARKS_INCOMPLETE', details: {'missing': 2})),
        'Please enter marks for all students. 2 students are still without marks.',
      );
      expect(
        marksErrorText(l10n, refusal(422, 'MARKS_INCOMPLETE', details: {'missing': 1})),
        'Please enter marks for all students. 1 student is still without marks.',
      );
    });

    test('sums up the marks that need a look, and the students left empty', () {
      expect(
        marksErrorText(
          l10n,
          refusal(
            400,
            ApiFailure.validationFailed,
            fields: [field('mark.n1', FieldError.requiredCode), field('mark.n2', FieldError.requiredCode)],
          ),
        ),
        'Please enter marks for all students. 2 students are still without marks.',
      );
      expect(
        marksErrorText(
          l10n,
          refusal(
            400,
            ApiFailure.validationFailed,
            fields: [field('mark.n1', 'INVALID_NUMBER'), field('mark.n2', FieldError.requiredCode)],
          ),
        ),
        '2 marks need a look. They are shown below.',
      );
      expect(
        marksErrorText(l10n, refusal(400, ApiFailure.validationFailed, fields: [field('mark.n1', 'MARKS_ABOVE_MAX')])),
        '1 mark needs a look. They are shown below.',
      );
    });
  });

  test('sums up a server refusal that names marks, whatever its code', () {
    expect(
      marksErrorText(
        l10n,
        refusal(
          422,
          'MARKS_ABOVE_MAX',
          fields: [field('mark.n1', 'MARKS_ABOVE_MAX'), field('mark.n2', 'MARKS_ABOVE_MAX')],
        ),
      ),
      '2 marks need a look. They are shown below.',
    );
    expect(
      marksErrorText(
        l10n,
        refusal(422, 'STUDENT_NOT_IN_SECTION', fields: [field('mark.n1', 'STUDENT_NOT_IN_SECTION')]),
      ),
      '1 mark needs a look. They are shown below.',
    );
  });

  group('a sheet that has to be read again', () {
    test('is one that is out of date or closed', () {
      expect(marksNeedReading(refusal(409, 'VERSION_CONFLICT')), isTrue);
      expect(marksNeedReading(refusal(409, 'SHEET_NOT_EDITABLE')), isTrue);
      expect(marksNeedReading(refusal(409, 'INVALID_STATE')), isTrue);
    });

    test('is one whose roll has grown since it was read (the server finds a student without marks)', () {
      expect(marksNeedReading(refusal(422, 'MARKS_INCOMPLETE')), isTrue);
    });

    test('is not a mark that needs correcting', () {
      expect(marksNeedReading(refusal(422, 'MARKS_ABOVE_MAX')), isFalse);
      expect(marksNeedReading(refusal(403, 'NOT_ASSIGNED')), isFalse);
      expect(marksNeedReading(refusal(409, 'RESULT_PUBLISHED')), isFalse);
    });
  });

  group('under a student', () {
    ApiFailure naming(String code) => refusal(400, ApiFailure.validationFailed, fields: [field('mark.n1', code)]);

    test('says nothing for a student the refusal does not name', () {
      expect(marksFieldError(l10n, naming('MARKS_ABOVE_MAX'), 'n2', 100), isNull);
    });

    test('says an empty mark, a mark above the maximum and a student not in the section', () {
      expect(
        marksFieldError(l10n, naming(FieldError.requiredCode), 'n1', 100),
        'Enter marks, or mark the student Absent.',
      );
      expect(
        marksFieldError(l10n, naming('MARKS_ABOVE_MAX'), 'n1', 100),
        'Above the most this paper is marked out of (100).',
      );
      expect(
        marksFieldError(l10n, naming('STUDENT_NOT_IN_SECTION'), 'n1', 100),
        'Not in this section on the day of the paper.',
      );
    });

    test('says any other refusal as for any field', () {
      expect(marksFieldError(l10n, naming('INVALID_NUMBER'), 'n1', 100), isNotNull);
    });
  });
}
