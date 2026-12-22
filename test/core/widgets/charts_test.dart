import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/sparkline.dart';
import 'package:bravynix_school_erp/core/widgets/split_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('Sparkline', () {
    Widget line(List<num> values, {Color color = Colors.white}) => Scaffold(
      body: Center(
        child: SizedBox(
          width: 200,
          child: Sparkline(values: values, color: color, semanticLabel: 'Students over 4 weeks, 10 to 40'),
        ),
      ),
    );

    testWidgets('draws the area, the line and a dot on the last point, in the colour given', (tester) async {
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint));
      expect(
        tester.renderObject(box.last),
        paints
          ..path()
          ..path(color: Colors.white, style: PaintingStyle.stroke, strokeWidth: 2.5)
          ..circle(color: Colors.white, radius: 4),
      );
    });

    testWidgets('puts the last point at the right edge, and the highest of them at the top', (tester) async {
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(Sparkline));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      expect(
        tester.renderObject(box),
        paints..circle(x: size.width - 5, y: 5),
        reason: 'a dot at 40 sits at the top right, inside the 5 px inset',
      );
    });

    testWidgets('is drawn in: the dot rides the tip of the line from the left to the right edge', (tester) async {
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      final size = tester.getSize(find.byType(Sparkline));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      // Nothing is drawn of the line for the first 150 ms; the dot waits on the first point.
      expect(tester.renderObject(box), paints..circle(x: 5, y: size.height - 5));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.renderObject(box), paints..circle(x: 5, y: size.height - 5), reason: 'the line starts 150 ms in');
      await tester.pump(const Duration(milliseconds: 350));
      expect(tester.renderObject(box), isNot(paints..circle(x: 5, y: size.height - 5)), reason: 'on its way');
      expect(tester.renderObject(box), isNot(paints..circle(x: size.width - 5, y: 5)), reason: 'not there yet');
      await tester.pump(const Duration(milliseconds: 330));
      expect(tester.renderObject(box), isNot(paints..circle(radius: 4)), reason: 'the dot swells as the line arrives');
      await tester.pump(const Duration(milliseconds: 400));
      expect(tester.renderObject(box), paints..circle(x: size.width - 5, y: 5, radius: 4), reason: 'and settles');
    });

    testWidgets('draws the line itself in: a part of it on the way, all of it at the end', (tester) async {
      Rect? stroke;
      bool pick(Symbol method, List<dynamic> arguments) {
        if (method != #drawPath) return false;
        final paint = arguments[1] as Paint;
        if (paint.style != PaintingStyle.stroke) return false;
        stroke = (arguments[0] as Path).getBounds();
        return true;
      }

      Future<double> lineWidth() async {
        final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
        expect(tester.renderObject(box), paints..something(pick));
        return stroke!.width;
      }

      await tester.pumpApp(line(const [10, 20, 30, 40]));
      expect(await lineWidth(), 0, reason: 'nothing of the line at the first frame');
      await tester.pump(const Duration(milliseconds: 450));
      final onTheWay = await lineWidth();
      await tester.pumpAndSettle();
      final whole = await lineWidth();
      expect(onTheWay, allOf(greaterThan(0), lessThan(whole)));
      expect(
        whole,
        moreOrLessEquals(190, epsilon: 0.01),
        reason: 'from the first point to the last, inside the 5 px inset',
      );
    });

    testWidgets('is drawn again, from the start, when its values change', (tester) async {
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      await tester.pumpAndSettle();
      await tester.pumpApp(line(const [10, 20, 30, 50]));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      expect(tester.renderObject(box), paints..circle(x: 5));
      await tester.pumpAndSettle();
      expect(tester.renderObject(box), paints..circle(x: tester.getSize(find.byType(Sparkline)).width - 5, y: 5));
    });

    testWidgets('is not drawn again for the same values', (tester) async {
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      await tester.pumpAndSettle();
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      expect(tester.renderObject(box), paints..circle(x: tester.getSize(find.byType(Sparkline)).width - 5, y: 5));
    });

    testWidgets('is drawn at once under Reduce motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpApp(line(const [10, 20, 30, 40]));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      expect(tester.renderObject(box), paints..circle(x: tester.getSize(find.byType(Sparkline)).width - 5, y: 5));
      await tester.pumpApp(line(const [10, 20, 30, 50]));
      expect(tester.renderObject(box), paints..circle(x: tester.getSize(find.byType(Sparkline)).width - 5, y: 5));
    });

    testWidgets('a line that did not move runs along the middle', (tester) async {
      await tester.pumpApp(line(const [30, 30, 30]));
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(Sparkline));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      expect(tester.renderObject(box), paints..circle(y: size.height / 2));
    });

    testWidgets('says in words what it shows, and hides the picture from a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(line(const [10, 40]));
      expect(find.bySemanticsLabel('Students over 4 weeks, 10 to 40'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Students over 4 weeks, 10 to 40')).flagsCollection.isImage,
        isTrue,
      );
      handle.dispose();
    });

    test('needs two points', () {
      expect(() => Sparkline(values: const [1], color: Colors.white, semanticLabel: 'x'), throwsAssertionError);
    });

    testWidgets('repaints for new values and not for the same ones', (tester) async {
      await tester.pumpApp(line(const [10, 20]));
      final box = find.descendant(of: find.byType(Sparkline), matching: find.byType(CustomPaint)).last;
      final before = tester.widget<CustomPaint>(box).painter!;
      await tester.pumpApp(line(const [10, 20]));
      expect(tester.widget<CustomPaint>(box).painter!.shouldRepaint(before), isFalse);
      await tester.pumpApp(line(const [10, 21]));
      expect(tester.widget<CustomPaint>(box).painter!.shouldRepaint(before), isTrue);
    });
  });

  group('SplitBar', () {
    Widget bar(List<SplitSegment> segments) => Scaffold(
      body: Center(
        child: SizedBox(
          width: 202,
          child: SplitBar(segments: segments, semanticLabel: '5 new, 4 visited, 3 due'),
        ),
      ),
    );
    const blue = SplitSegment(value: 5, color: AppColors.info);
    const amber = SplitSegment(value: 4, color: AppColors.warning);
    const green = SplitSegment(value: 3, color: AppColors.success);

    testWidgets('cuts the width into shares of the counts, with a small gap between', (tester) async {
      await tester.pumpApp(bar(const [blue, amber, green]));
      final sizes = [
        for (final colour in [AppColors.info, AppColors.warning, AppColors.success])
          tester.getSize(find.byWidgetPredicate((w) => w is ColoredBox && w.color == colour)),
      ];
      // 202 less two gaps of 2, shared 5:4:3.
      expect(
        [for (final size in sizes) size.width],
        [
          for (final share in [5, 4, 3]) closeTo(198 * share / 12, 0.01),
        ],
      );
      // A segment has no child: unless it is stretched it is 0 tall and nothing is drawn.
      expect([for (final size in sizes) size.height], [8, 8, 8]);
    });

    testWidgets('leaves out a share of nothing, with no gap for it', (tester) async {
      await tester.pumpApp(bar(const [blue, SplitSegment(value: 0, color: AppColors.warning), green]));
      expect(find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.warning), findsNothing);
      final first = tester.getSize(find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.info)).width;
      expect(first, closeTo(200 * 5 / 8, 0.01));
    });

    testWidgets('is the empty track when there is nothing to share', (tester) async {
      await tester.pumpApp(bar(const [SplitSegment(value: 0, color: AppColors.info)]));
      final track = find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.sunken);
      expect(tester.getSize(track), const Size(202, 8));
      expect(find.byWidgetPredicate((w) => w is ColoredBox && w.color == AppColors.info), findsNothing);
    });

    testWidgets('says the counts in words, which the colours never carry alone', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(bar(const [blue, amber, green]));
      expect(find.bySemanticsLabel('5 new, 4 visited, 3 due'), findsOneWidget);
      handle.dispose();
    });
  });
}
