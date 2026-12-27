import 'dart:ui' show Tristate;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/day_bars.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/contrast.dart';
import '../../helpers/pump_app.dart';

void main() {
  const bars = [
    DayBar(label: 'M', reading: 'Mon · 50%', spoken: 'Monday, 50% present', fraction: 0.5),
    DayBar(label: 'T', reading: 'Tue · 100%', spoken: 'Tuesday, 100% present', fraction: 1),
    DayBar(label: 'W', reading: 'Wed · no register', spoken: 'Wednesday, no register'),
  ];

  Widget chart({List<DayBar> shown = bars, double width = 210}) => Scaffold(
    body: Center(
      child: SizedBox(
        width: width,
        child: DayBars(bars: shown, height: 66),
      ),
    ),
  );

  group('DayBars', () {
    testWidgets('keeps a two-part day letter of an Indian language on one line in a narrow column', (tester) async {
      await tester.pumpAppScaled(
        chart(
          shown: const [
            DayBar(label: 'ಸೋ', reading: 'r', spoken: 's', fraction: 0.5),
            DayBar(label: 'ಮಂ', reading: 'r', spoken: 's', fraction: 1),
            DayBar(label: 'ಬು', reading: 'r', spoken: 's'),
          ],
          width: 114,
        ),
        textScale: 2,
      );
      await tester.pumpAndSettle();
      expect(clippedParagraphs(tester), isEmpty);
    });

    List<double> barHeights(WidgetTester tester) => [
      for (final box in find.byType(AnimatedContainer).evaluate())
        tester.getSize(find.byElementPredicate((e) => e == box)).height,
    ];

    testWidgets('draws a bar for each day, as tall as its share, and a short stub for a day with nothing', (
      tester,
    ) async {
      await tester.pumpApp(chart());
      await tester.pumpAndSettle();
      // 6 px of stub, and the rest of the 66 shared by the fraction.
      expect(barHeights(tester), [6 + 60 * 0.5, 66, 6]);
    });

    testWidgets('rises when it first shows, each bar a little after the one before', (tester) async {
      await tester.pumpApp(chart());
      expect(barHeights(tester), [0, 0, 0], reason: 'nothing has risen at the first frame');
      await tester.pump(const Duration(milliseconds: 60));
      final part = barHeights(tester);
      expect(
        part[0],
        allOf(greaterThan(0), lessThan(36)),
        reason: 'the first bar is on its way, the third has not started',
      );
      expect(part[0] / 36, greaterThan(part[1] / 66), reason: 'the second bar started 40 ms after the first');
      expect(part[2], 0, reason: 'a stub rises too, from nothing, 80 ms after the first bar');
      await tester.pump(const Duration(milliseconds: 400));
      expect(barHeights(tester), [36, 66, 6]);
    });

    testWidgets(
      'each bar takes 40 ms longer than the one before: the third is still rising when the first two are in',
      (
        tester,
      ) async {
        await tester.pumpApp(chart());
        await tester.pump(const Duration(milliseconds: 300));
        final heights = barHeights(tester);
        expect(heights[0], 36);
        expect(heights[1], 66);
        expect(heights[2], lessThan(6), reason: 'it starts 80 ms in and takes until 340 ms');
        await tester.pumpAndSettle();
      },
    );

    testWidgets('rises from the old height to the new one when a day changes, and not from nothing', (tester) async {
      await tester.pumpApp(chart());
      await tester.pumpAndSettle();
      await tester.pumpApp(
        chart(
          shown: [
            const DayBar(label: 'M', reading: 'Mon · 100%', spoken: 'Monday, 100% present', fraction: 1),
            ...bars.sublist(1),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(barHeights(tester).first, allOf(greaterThan(36), lessThan(66)));
    });

    testWidgets('begins with the last day chosen, in a deeper accent and wider, and the others lighter', (
      tester,
    ) async {
      await tester.pumpApp(chart());
      final scheme = AppTheme.light().colorScheme;
      final colours = [
        for (final box in tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer)))
          (box.decoration! as BoxDecoration).color,
      ];
      expect(colours, [DayBars.restColor(scheme), DayBars.restColor(scheme), DayBars.chosenColor(scheme)]);
      expect(tester.widget<Text>(find.byKey(const Key('dayBars.reading'))).data, 'Wed · no register');
      expect(
        [
          for (final box in tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer)))
            box.constraints!.maxWidth,
        ],
        [12, 12, 16],
      );
    });

    for (final accent in AppAccent.values) {
      test('${accent.label}: the lighter bars stand out from the card at 3:1, and the chosen one more', () {
        final scheme = AppTheme.light(accent: accent).colorScheme;
        expect(contrast(DayBars.restColor(scheme), AppColors.surface), greaterThanOrEqualTo(3));
        expect(
          contrast(scheme.primary, AppColors.surface),
          greaterThan(contrast(DayBars.restColor(scheme), AppColors.surface)),
        );
      });
    }

    testWidgets('a tap on a bar chooses it and the bubble reads that day', (tester) async {
      await tester.pumpApp(chart());
      final box = tester.getRect(find.byType(DayBars));
      // The first of three columns.
      await tester.tapAt(Offset(box.left + box.width / 6, box.bottom - 30));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('dayBars.reading'))).data, 'Mon · 50%');
      final scheme = AppTheme.light().colorScheme;
      final first = tester.widgetList<AnimatedContainer>(find.byType(AnimatedContainer)).first;
      expect((first.decoration! as BoxDecoration).color, DayBars.chosenColor(scheme));
    });

    testWidgets('takes a tap anywhere in the column of a bar, above a short bar and over a day with no register', (
      tester,
    ) async {
      await tester.pumpApp(chart());
      final columns = find.descendant(of: find.byType(DayBars), matching: find.byType(GestureDetector));
      for (final (i, reading) in [(0, 'Mon · 50%'), (1, 'Tue · 100%'), (2, 'Wed · no register')]) {
        final column = tester.getRect(columns.at(i));
        // Two px under the top of the column: the bar of Monday is half as high, and of Wednesday a stub.
        await tester.tapAt(column.topCenter + const Offset(0, 2));
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(find.byKey(const Key('dayBars.reading'))).data, reading, reason: 'column $i');
        // And at its edge, beside the bar.
        await tester.tapAt(column.centerLeft + const Offset(1, 0));
        await tester.pumpAndSettle();
        expect(tester.widget<Text>(find.byKey(const Key('dayBars.reading'))).data, reading, reason: 'edge of $i');
      }
    });

    testWidgets('puts the bubble over the bar chosen, not at the middle of the chart', (tester) async {
      await tester.pumpApp(chart(width: 420));
      final columns = find.descendant(of: find.byType(DayBars), matching: find.byType(GestureDetector));
      for (final i in [0, 1]) {
        await tester.tapAt(tester.getRect(columns.at(i)).center);
        await tester.pumpAndSettle();
        expect(
          tester.getRect(find.byKey(const Key('dayBars.reading'))).center.dx,
          closeTo(tester.getRect(columns.at(i)).center.dx, 2),
          reason: 'bar $i',
        );
      }
    });

    testWidgets('keeps the bubble over its bar and inside the chart, whichever bar is chosen', (tester) async {
      await tester.pumpApp(chart());
      final box = tester.getRect(find.byType(DayBars));
      for (final (i, x) in [(0, box.width / 6), (1, box.width / 2), (2, box.width * 5 / 6)]) {
        await tester.tapAt(Offset(box.left + x, box.bottom - 30));
        await tester.pumpAndSettle();
        final bubble = tester.getRect(find.byKey(const Key('dayBars.reading')));
        expect(bubble.left, greaterThanOrEqualTo(box.left - 0.5), reason: 'bar $i');
        expect(bubble.right, lessThanOrEqualTo(box.right + 0.5), reason: 'bar $i');
      }
    });

    testWidgets('gives each bar to a screen reader as a button with its day, and says which is chosen', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(chart());
      final monday = tester.getSemantics(find.bySemanticsLabel('Monday, 50% present'));
      expect(monday.flagsCollection.isButton, isTrue);
      expect(monday.flagsCollection.isSelected, Tristate.isFalse);
      final wednesday = tester.getSemantics(find.bySemanticsLabel('Wednesday, no register'));
      expect(wednesday.flagsCollection.isSelected, Tristate.isTrue);

      tester.semantics.tap(find.semantics.byLabel('Monday, 50% present'));
      await tester.pumpAndSettle();
      expect(tester.widget<Text>(find.byKey(const Key('dayBars.reading'))).data, 'Mon · 50%');
      handle.dispose();
    });

    testWidgets('does not rise or move under Reduce motion: the bars are there at the first frame', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(
              body: SizedBox(width: 210, child: DayBars(bars: bars, height: 66)),
            ),
          ),
        ),
      );
      expect(tester.widget<AnimatedContainer>(find.byType(AnimatedContainer).first).duration, Duration.zero);
      expect(barHeights(tester), [36, 66, 6]);
    });

    testWidgets('chooses the last again when the number of days changes', (tester) async {
      await tester.pumpApp(chart());
      await tester.tapAt(tester.getTopLeft(find.byType(DayBars)) + const Offset(10, 60));
      await tester.pumpAndSettle();
      await tester.pumpApp(chart(shown: bars.sublist(0, 2)));
      expect(tester.widget<Text>(find.byKey(const Key('dayBars.reading'))).data, 'Tue · 100%');
    });
  });
}
