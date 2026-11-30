import 'dart:ui';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  String datesheet(int status, String code) =>
      datesheetErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
  String paper(int status, String code) =>
      paperErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));

  test("says in the app's own words what the datesheet's refusals mean", () {
    expect(datesheet(422, 'DATESHEET_EMPTY'), 'Add at least one paper before publishing the datesheet.');
    expect(datesheet(409, 'DATESHEET_PUBLISHED'), 'This datesheet is already published.');
    expect(datesheet(409, 'PAPER_HAS_MARKS'), contains('Marks are entered for this paper'));
    expect(datesheet(404, 'NOT_FOUND'), 'This paper could not be found. It may have been removed.');
    expect(datesheet(403, 'FORBIDDEN'), "You don't have access to this.");
  });

  test("says a teacher's missing staff record in words, and any other refusal as for the exams", () {
    String mine(int status, String code) =>
        myPapersErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
    expect(mine(404, 'NOT_FOUND'), 'You have no staff record at this school, so there are no papers to show.');
    expect(mine(422, 'CURRENT_YEAR_REQUIRED'), contains('no current academic year'));
    expect(mine(403, 'FORBIDDEN'), "You don't have access to this.");
  });

  test("says in the app's own words what a clash or a wrong person means", () {
    expect(paper(409, 'DUPLICATE'), 'This section already has a paper for this subject in this exam.');
    expect(paper(409, 'PAPER_OVERLAP'), contains('another paper at that time'));
    expect(paper(409, 'INVIGILATOR_DOUBLE_BOOKED'), 'That invigilator is on another paper at that time.');
    expect(paper(409, 'ROOM_TAKEN'), 'That room is in use at that time.');
    expect(paper(422, 'SUBJECT_NOT_TAUGHT'), contains('does not teach this subject'));
    expect(paper(422, 'STAFF_NOT_AT_INSTITUTION'), 'That staff member is based at another Institution.');
    expect(paper(422, 'STAFF_BLOCKED'), "That staff member's access is blocked.");
    expect(paper(422, 'REFERENCE_INACTIVE'), 'Something you chose is no longer available. Choose again.');
  });

  test('a refusal of the paper endpoints that is not one of those reads as for the datesheet', () {
    expect(paper(409, 'PAPER_HAS_MARKS'), datesheet(409, 'PAPER_HAS_MARKS'));
    expect(paper(409, 'VERSION_CONFLICT'), 'Someone else changed this. Your changes were not saved.');
  });

  group('under a field', () {
    ApiFailure failure(String field, String code) => ApiFailure(
      statusCode: 400,
      code: code,
      message: 'm',
      fieldErrors: [FieldError(field: field, code: code, message: 'Server words')],
    );

    test('says nothing for a field the refusal does not name', () {
      expect(paperFieldError(l10n, failure('roomName', 'ROOM_TAKEN'), 'startTime'), isNull);
    });

    test('says the marks, the times and the day in the app words', () {
      expect(
        paperFieldError(l10n, failure('maxMarks', 'OUT_OF_RANGE'), 'maxMarks'),
        'Enter a maximum from 1 to 1,000.',
      );
      expect(
        paperFieldError(l10n, failure('passingMarks', 'OUT_OF_RANGE'), 'passingMarks'),
        'Passing marks cannot be above the maximum.',
      );
      expect(paperFieldError(l10n, failure('endTime', 'OUT_OF_RANGE'), 'endTime'), 'The end must be after the start.');
      expect(paperFieldError(l10n, failure('examDate', 'OUT_OF_RANGE'), 'examDate'), 'Choose a day the exam runs.');
    });

    test('says a clash under the field to change', () {
      expect(
        paperFieldError(l10n, failure('startTime', 'PAPER_OVERLAP'), 'startTime'),
        contains('another paper at that time'),
      );
      expect(paperFieldError(l10n, failure('roomName', 'ROOM_TAKEN'), 'roomName'), 'That room is in use at that time.');
      expect(
        paperFieldError(l10n, failure('subjectId', 'DUPLICATE'), 'subjectId'),
        'This section already has a paper for this subject in this exam.',
      );
    });

    test('a field left empty reads as required, and any other refusal keeps the words the server gave', () {
      expect(
        paperFieldError(l10n, failure('subjectId', FieldError.requiredCode), 'subjectId'),
        'This field is required.',
      );
      expect(paperFieldError(l10n, failure('startTime', 'INVALID_FORMAT'), 'startTime'), 'Server words');
      expect(
        paperFieldError(l10n, failure('maxMarks', 'INVALID_NUMBER'), 'maxMarks'),
        'Enter a number, such as 90 or 90.5.',
      );
    });
  });
}
