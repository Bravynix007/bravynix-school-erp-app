import 'dart:ui';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  String text(int status, String code) =>
      examErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));

  test('names every kind of exam', () {
    expect(
      [for (final type in ExamType.values) examTypeName(l10n, type)],
      [
        'Unit test',
        'Mid term',
        'Final',
        'Quarterly',
        'Half yearly',
        'Annual',
      ],
    );
  });

  test("says in the app's own words what each refusal of the exam endpoints means", () {
    expect(text(409, 'DUPLICATE'), 'Another exam of this academic year has this name.');
    expect(
      text(409, 'PAPER_OUTSIDE_EXAM'),
      'A paper of this exam falls outside these days. Move or remove the paper first.',
    );
    expect(text(409, 'EXAM_IN_USE'), 'This exam has papers. Remove them first.');
    expect(text(422, 'REFERENCE_INACTIVE'), 'This academic year has been deactivated.');
    expect(text(422, 'CURRENT_YEAR_REQUIRED'), contains('no current academic year'));
    expect(text(404, 'NOT_FOUND'), 'This exam could not be found. It may have been deactivated.');
    expect(text(409, 'VERSION_CONFLICT'), 'Someone else changed this. Your changes were not saved.');
  });

  test('the rest read as everywhere else', () {
    expect(text(403, 'FORBIDDEN'), "You don't have access to this.");
  });

  group('under a field', () {
    ApiFailure failure(String field, String code) => ApiFailure(
      statusCode: 400,
      code: code,
      message: 'm',
      fieldErrors: [FieldError(field: field, code: code, message: 'Server words')],
    );

    test('a taken name is said in the app words', () {
      expect(
        examFieldError(l10n, failure('name', 'DUPLICATE'), 'name'),
        'Another exam of this academic year has this name.',
      );
    });

    test('a field left empty reads as required, and any other refusal keeps the words the server gave', () {
      expect(examFieldError(l10n, failure('examType', 'REQUIRED'), 'examType'), 'This field is required.');
      expect(examFieldError(l10n, failure('examType', 'INVALID_CODE'), 'examType'), 'Server words');
    });

    test('a day the server refuses is said in the app words, whether outside the year or an end before the start', () {
      expect(
        examFieldError(l10n, failure('startDate', 'OUT_OF_RANGE'), 'startDate'),
        'Pick a day inside the academic year.',
      );
      expect(
        examFieldError(l10n, failure('endDate', 'OUT_OF_RANGE'), 'endDate'),
        'Pick a day inside the academic year, not before the first day.',
      );
    });

    test('an end before the start, which the form itself found, reads the same as the server refusing it', () {
      const own = FieldError(field: 'endDate', code: 'OUT_OF_RANGE', message: '');
      expect(
        examFieldError(l10n, const ApiFailure.invalid([own]), 'endDate'),
        'Pick a day inside the academic year, not before the first day.',
      );
    });

    test('a field the refusal does not name has nothing to say', () {
      expect(examFieldError(l10n, failure('name', 'DUPLICATE'), 'startDate'), isNull);
    });
  });
}
