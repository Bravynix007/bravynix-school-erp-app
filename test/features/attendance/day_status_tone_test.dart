import 'package:bravynix_school_erp/core/widgets/attendance_status_selector.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_calendar_style.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the tone of a day', () {
    test("a day marked with one of the five marks has that mark's tone", () {
      expect(DayStatus.present.tone, AttendanceMark.present.tone);
      expect(DayStatus.absent.tone, AttendanceMark.absent.tone);
      expect(DayStatus.late.tone, AttendanceMark.late.tone);
      expect(DayStatus.halfDay.tone, AttendanceMark.halfDay.tone);
      expect(DayStatus.leave.tone, AttendanceMark.leave.tone);
    });

    test('a holiday warns, and a day with nothing to say is neutral', () {
      expect(DayStatus.holiday.tone, StatusTone.warning);
      expect(DayStatus.notMarked.tone, StatusTone.neutral);
      expect(DayStatus.notEnrolled.tone, StatusTone.neutral);
    });
  });
}
