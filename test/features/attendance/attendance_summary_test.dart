import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/attendance_status_selector.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_roster.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_summary.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

void main() {
  const labels = {
    AttendanceMark.present: AttendanceMarkLabel(short: 'P', full: 'Present'),
    AttendanceMark.absent: AttendanceMarkLabel(short: 'A', full: 'Absent'),
    AttendanceMark.late: AttendanceMarkLabel(short: 'L', full: 'Late'),
    AttendanceMark.halfDay: AttendanceMarkLabel(short: 'HD', full: 'Half day'),
    AttendanceMark.leave: AttendanceMarkLabel(short: 'LV', full: 'Leave'),
  };

  BoardLoaded board(List<AttendanceMark> marks) {
    final students = [
      for (final (index, mark) in marks.indexed)
        RosterStudent(
          enrolmentId: 'e$index',
          studentId: 's$index',
          rollNumber: '${index + 1}',
          firstName: 'Student $index',
          mark: mark,
        ),
    ];
    return BoardLoaded(
      AttendanceRoster(
        sectionId: 'sec1',
        day: '2026-11-17',
        isHoliday: false,
        canMark: true,
        students: students,
      ),
      const {},
    );
  }

  Future<void> pump(WidgetTester tester, BoardLoaded loaded, {double textScale = 1}) => tester.pumpAppScaled(
    Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Align(
          alignment: Alignment.topCenter,
          child: AttendanceSummary(board: loaded, labels: labels),
        ),
      ),
    ),
    textScale: textScale,
  );

  testWidgets('says how many are Present, with the ring at that share', (tester) async {
    await pump(tester, board(List.filled(3, AttendanceMark.present)..[2] = AttendanceMark.absent));
    expect(find.text('2 of 3 present'), findsOneWidget);
    final ring = tester.widget<AppProgressRing>(find.byType(AppProgressRing));
    expect(ring.value, closeTo(2 / 3, 1e-9));
    expect(find.descendant(of: find.byType(AppProgressRing), matching: find.text('2')), findsOneWidget);
  });

  testWidgets('a chip, a word and a count, for each other mark that has anyone and for no other', (tester) async {
    await pump(
      tester,
      board([
        AttendanceMark.present,
        AttendanceMark.absent,
        AttendanceMark.absent,
        AttendanceMark.late,
        AttendanceMark.halfDay,
        AttendanceMark.leave,
      ]),
    );
    expect(find.text('Absent: 2'), findsOneWidget);
    expect(find.text('Late: 1'), findsOneWidget);
    expect(find.text('Leave: 1'), findsOneWidget);
    expect(find.text('Half day: 1'), findsOneWidget);
    expect(find.textContaining('Present:'), findsNothing);
    final tones = {
      for (final mark in [AttendanceMark.absent, AttendanceMark.late, AttendanceMark.halfDay, AttendanceMark.leave])
        mark: tester.widget<StatusChip>(find.byKey(ValueKey('attendance.summary.${mark.name}'))).tone,
    };
    expect(tones[AttendanceMark.absent], StatusTone.error);
    expect(tones[AttendanceMark.late], StatusTone.warning);
    expect(tones[AttendanceMark.halfDay], StatusTone.warning);
    expect(tones[AttendanceMark.leave], StatusTone.info);
  });

  testWidgets('is as tall as its content, not the page', (tester) async {
    await pump(tester, board([AttendanceMark.present, AttendanceMark.absent]));
    expect(tester.getSize(find.byKey(const Key('attendance.summary'))).height, lessThan(160));
  });

  testWidgets('a mark nobody has gets no chip', (tester) async {
    await pump(tester, board([AttendanceMark.present, AttendanceMark.absent]));
    expect(find.textContaining('Half day'), findsNothing);
    expect(find.text('Absent: 1'), findsOneWidget);
  });

  testWidgets('everyone Present: no chips, a full ring', (tester) async {
    await pump(tester, board(List.filled(4, AttendanceMark.present)));
    expect(find.byType(StatusChip), findsNothing);
    expect(tester.widget<AppProgressRing>(find.byType(AppProgressRing)).value, 1);
  });

  testWidgets('an empty roll reads 0 of 0 with an empty ring, not a division by zero', (tester) async {
    await pump(tester, board([]));
    expect(find.text('0 of 0 present'), findsOneWidget);
    expect(tester.widget<AppProgressRing>(find.byType(AppProgressRing)).value, 0);
  });

  testWidgets('the ring is named for a screen reader', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, board([AttendanceMark.present, AttendanceMark.absent]));
    expect(find.bySemanticsLabel('Present'), findsWidgets);
    handle.dispose();
  });

  testWidgets('at 300% text on a small phone the ring sits over the words and nothing breaks mid-word', (tester) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pump(
      tester,
      board([AttendanceMark.present, AttendanceMark.halfDay, AttendanceMark.absent]),
      textScale: 3,
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('1 of 3 present')).dy,
      greaterThan(tester.getBottomLeft(find.byType(AppProgressRing)).dy - 1),
    );
    expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
  });

  // Keep last: the app font stays loaded for the rest of the file.
  testWidgets('at the default size the ring is beside the words', (tester) async {
    await loadAppFont();
    await pump(tester, board([AttendanceMark.present, AttendanceMark.absent]));
    final words = find.text('1 of 2 present');
    expect(tester.getTopRight(find.byType(AppProgressRing)).dx, lessThan(tester.getTopLeft(words).dx));
    expect(tester.getTopLeft(words).dy, lessThan(tester.getBottomLeft(find.byType(AppProgressRing)).dy));
  });
}
