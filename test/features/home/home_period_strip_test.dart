import 'package:bravynix_school_erp/core/widgets/accent_surface.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_period_strip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

HomeLesson period(int no, String start, String end, {String? subject, bool isBreak = false}) => HomeLesson(
  periodNo: no,
  startTime: start,
  endTime: end,
  isBreak: isBreak,
  label: isBreak ? 'Break' : null,
  subjectName: subject,
  teacherName: isBreak ? null : 'Ramesh Kulkarni',
  sectionName: isBreak ? null : 'A',
  className: isBreak ? null : '7th',
);

final List<HomeLesson> day = [
  period(1, '08:00', '08:45', subject: 'Maths'),
  period(2, '08:45', '09:00', isBreak: true),
  period(3, '09:00', '09:45', subject: 'Science'),
  period(4, '10:00', '10:45', subject: 'English'),
];

/// The instant that is [hour]:[minute] in IST.
DateTime ist(int hour, int minute) =>
    DateTime.utc(2026, 12, 14, hour, minute).subtract(const Duration(hours: 5, minutes: 30));

void main() {
  group('standingsAt', () {
    int at(int hour, int minute) => hour * 60 + minute;

    test('has the period that has begun and not ended on now, the first after it next, and the rest later', () {
      expect(standingsAt(day, at(8, 30)), [
        PeriodStanding.now,
        PeriodStanding.next,
        PeriodStanding.later,
        PeriodStanding.later,
      ]);
    });

    test('ends a period at its end minute, which is the start of the next', () {
      expect(standingsAt(day, at(8, 45)), [
        PeriodStanding.past,
        PeriodStanding.now,
        PeriodStanding.next,
        PeriodStanding.later,
      ]);
    });

    test('has no period on now between two, and the one that comes is next', () {
      expect(standingsAt(day, at(9, 50)), [
        PeriodStanding.past,
        PeriodStanding.past,
        PeriodStanding.past,
        PeriodStanding.next,
      ]);
    });

    test('has the first next before the day begins, and everything past after it', () {
      expect(standingsAt(day, at(7, 0)).first, PeriodStanding.next);
      expect(standingsAt(day, at(7, 0)).skip(1), everyElement(PeriodStanding.later));
      expect(standingsAt(day, at(11, 0)), everyElement(PeriodStanding.past));
    });
  });

  group('HomePeriodStrip', () {
    Future<void> pump(
      WidgetTester tester,
      DateTime now, {
      List<HomeLesson>? lessons,
      double textScale = 1,
      Size size = const Size(400, 640),
    }) => tester.pumpAppScaled(
      Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: HomePeriodStrip(lessons: lessons ?? day, clock: () => now),
        ),
      ),
      textScale: textScale,
      size: size,
    );

    Finder card(int periodNo) => find.byKey(ValueKey('home.lesson.$periodNo'));

    testWidgets('fills the period that is on now with the accent, and shows how far it has gone', (tester) async {
      await pump(tester, ist(8, 15));
      expect(find.descendant(of: card(1), matching: find.byType(AccentSurface)), findsOneWidget);
      expect(find.byType(AccentSurface), findsOneWidget);
      expect(find.text('Now'), findsOneWidget);
      final bar = tester.widget<AppProgressBar>(find.byType(AppProgressBar));
      expect(bar.value, closeTo(15 / 45, 0.0001));
    });

    testWidgets('says Next on the one after it, and shows a break as a break with its length', (tester) async {
      await pump(tester, ist(8, 15));
      expect(find.descendant(of: card(2), matching: find.text('Next')), findsOneWidget);
      expect(find.descendant(of: card(2), matching: find.text('Break')), findsOneWidget);
      expect(find.descendant(of: card(2), matching: find.text('15 min')), findsOneWidget);
      expect(find.text('Science'), findsOneWidget);
      expect(find.text('Ramesh Kulkarni'), findsWidgets);
      expect(find.text('7th A'), findsWidgets);
    });

    testWidgets('has no card on now when the day has not begun, or between two periods', (tester) async {
      await pump(tester, ist(7, 0));
      expect(find.byType(AccentSurface), findsNothing);
      expect(find.text('Now'), findsNothing);
      expect(find.descendant(of: card(1), matching: find.text('Next')), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pump(tester, ist(9, 50));
      expect(find.byType(AccentSurface), findsNothing);
      expect(find.descendant(of: card(4), matching: find.text('Next')), findsOneWidget);
    });

    testWidgets('tells the minute in India time whatever the zone of the phone', (tester) async {
      // 02:45 UTC is 08:15 in IST.
      await pump(tester, DateTime.utc(2026, 12, 14, 2, 45));
      expect(find.descendant(of: card(1), matching: find.byType(AccentSurface)), findsOneWidget);
    });

    testWidgets('speaks each card with its status, its words, its times and how far the period has gone', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pump(tester, ist(8, 15));
      expect(
        find.bySemanticsLabel('Now, Maths, Ramesh Kulkarni, 7th A, 08:00 to 08:45, 33% of the period gone'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Next, Break, 08:45 to 09:00'), findsOneWidget);
      expect(find.bySemanticsLabel('English, Ramesh Kulkarni, 7th A, 10:00 to 10:45'), findsOneWidget);
      handle.dispose();
    });

    group('as time passes', () {
      late DateTime current;

      Future<void> pumpTicking(WidgetTester tester) => tester.pumpAppScaled(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: HomePeriodStrip(lessons: day, clock: () => current),
          ),
        ),
        size: const Size(400, 640),
      );

      Finder card(int periodNo) => find.byKey(ValueKey('home.lesson.$periodNo'));

      testWidgets('moves Now on to the next period, and the bar on, when the minute turns', (tester) async {
        current = ist(8, 30);
        await pumpTicking(tester);
        expect(tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value, closeTo(30 / 45, 0.0001));
        current = ist(8, 31);
        await tester.pump(const Duration(seconds: 60));
        expect(tester.widget<AppProgressBar>(find.byType(AppProgressBar)).value, closeTo(31 / 45, 0.0001));

        current = ist(8, 45);
        await tester.pump(const Duration(seconds: 60));
        expect(find.descendant(of: card(2), matching: find.byType(AccentSurface)), findsOneWidget);
        expect(find.descendant(of: card(1), matching: find.byType(AccentSurface)), findsNothing);
        expect(find.descendant(of: card(3), matching: find.text('Next')), findsOneWidget);
      });

      testWidgets('reads the clock at the next minute boundary, not a minute after it is drawn', (tester) async {
        current = DateTime.utc(2026, 12, 14, 2, 40, 40); // 08:10:40 IST
        await pumpTicking(tester);
        current = DateTime.utc(2026, 12, 14, 3, 30, 5); // 09:00:05 IST: the third period begins
        await tester.pump(const Duration(seconds: 19));
        expect(find.descendant(of: card(1), matching: find.byType(AccentSurface)), findsOneWidget);
        await tester.pump(const Duration(seconds: 1));
        expect(find.descendant(of: card(3), matching: find.byType(AccentSurface)), findsOneWidget);
      });

      testWidgets('reads the clock again when the app comes back, whatever the timer missed', (tester) async {
        current = ist(8, 30);
        await pumpTicking(tester);
        current = ist(11, 0);
        tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
        await tester.pump();
        expect(find.byType(AccentSurface), findsNothing);
        expect(find.text('Next'), findsNothing);
        expect(find.text('Now'), findsNothing);
      });

      testWidgets('stops reading the clock when the strip is gone', (tester) async {
        current = ist(8, 30);
        await pumpTicking(tester);
        await tester.pumpWidget(const SizedBox());
        // A timer left running would fail the test as pending, and a late tick would touch a dead widget.
        await tester.pump(const Duration(minutes: 5));
        expect(tester.takeException(), isNull);
      });
    });

    testWidgets('opens scrolled to the period on now, so it is on the screen late in the day', (tester) async {
      final long = [
        for (var i = 0; i < 9; i++)
          period(
            i + 1,
            '${(8 + i).toString().padLeft(2, '0')}:00',
            '${(9 + i).toString().padLeft(2, '0')}:00',
            subject: 'Subject $i',
          ),
      ];
      await pump(tester, ist(14, 20), lessons: long, size: const Size(320, 640));
      final shown = tester.getRect(card(7));
      expect(shown.left, greaterThanOrEqualTo(0));
      expect(shown.right, lessThanOrEqualTo(320));
      await tester.pumpWidget(const SizedBox());
      await pump(tester, ist(7, 0), lessons: long, size: const Size(320, 640));
      expect(tester.getRect(card(1)).left, 16, reason: 'before the day begins it starts at the first');
    });

    testWidgets('makes the cards as tall as each other, and keeps every word whole at a large text size', (
      tester,
    ) async {
      await pump(tester, ist(8, 15), textScale: 2, size: const Size(320, 640));
      expect(tester.takeException(), isNull);
      final heights = {
        for (final n in [1, 2, 3, 4]) tester.getRect(card(n)).height,
      };
      expect(heights, hasLength(1));
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });

    testWidgets('makes a card wide enough for the longest word of a long subject name', (tester) async {
      await pump(
        tester,
        ist(8, 15),
        lessons: [period(1, '08:00', '08:45', subject: 'Environmental Studies Laboratory')],
        textScale: 1.5,
      );
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 400 - 4 * 16), isEmpty);
    });
  });
}
