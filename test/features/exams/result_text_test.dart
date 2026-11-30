import 'dart:ui';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/result_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_result_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  group('plainNumber', () {
    test('writes marks and percentages without a trailing zero', () {
      expect(plainNumber(580), '580');
      expect(plainNumber(100), '100');
      expect(plainNumber(10), '10');
      expect(plainNumber(0), '0');
      expect(plainNumber(87.5), '87.5');
      expect(plainNumber(93.55), '93.55');
      expect(plainNumber(92.349), '92.35');
    });
  });

  group('what a result is refused with', () {
    test("is said in the app's own words", () {
      String text(int status, String code) =>
          resultsErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
      expect(text(409, 'ALREADY_PUBLISHED'), "This section's result is already published.");
      expect(text(422, 'NO_PAPERS'), 'This section has no paper in this exam.');
      expect(
        text(422, 'SHEETS_NOT_LOCKED'),
        'Some papers are not verified yet, so the result cannot be published.',
      );
      expect(
        text(422, 'NO_GRADE_BANDS'),
        'The school has no grade bands, so the result cannot be published.',
      );
      expect(text(409, 'INVALID_STATE'), 'This result was already withdrawn.');
      expect(text(404, 'NOT_FOUND'), 'This exam or section could not be found. It may have been removed.');
      expect(text(403, 'FORBIDDEN'), "You don't have access to this.");
    });
  });

  group('the papers that stand in the way', () {
    test('say where their marks stand', () {
      expect(openPaperStatus(l10n, null), 'Not started');
      expect(openPaperStatus(l10n, SheetStatus.draft), 'Draft');
      expect(openPaperStatus(l10n, SheetStatus.submitted), 'Submitted');
    });

    test('are explained, except a result that is out, which has its own panel', () {
      String? text(BlockerCode code) => blockerText(l10n, Blocker(code));
      expect(text(BlockerCode.noPapers), contains('no paper'));
      expect(text(BlockerCode.noGradeBands), contains('grade bands'));
      expect(text(BlockerCode.sheetsNotLocked), 'These papers are not verified yet:');
      expect(text(BlockerCode.alreadyPublished), isNull);
    });
  });

  group("what a student's results are refused with", () {
    test("is said in the app's own words", () {
      String text(int status, String code) =>
          studentResultsErrorText(l10n, ApiFailure(statusCode: status, code: code, message: 'server words'));
      expect(
        text(422, 'CURRENT_YEAR_REQUIRED'),
        'The school has not set a current academic year yet, so there are no results to show.',
      );
      expect(text(403, 'NOT_ASSIGNED'), 'You can read the results only of students in your sections.');
      expect(text(404, 'NOT_FOUND'), 'This student could not be found.');
      expect(text(403, 'CHILD_ACCESS_BLOCKED'), isNot('server words'));
      expect(text(403, 'FORBIDDEN'), "You don't have access to this.");
    });
  });
}
