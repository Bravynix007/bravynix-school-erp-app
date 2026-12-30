import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_lesson_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ai_chat.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

/// One of every picture, with long labels.
const _pictures = <String, AiPicture>{
  'fraction circle': AiFraction(bar: false, parts: 12, shaded: 5, shadedLabel: 'eaten', restLabel: '7 pieces left'),
  'fraction bar': AiFraction(bar: true, parts: 4, shaded: 1, shadedLabel: 'eaten', restLabel: '3 pieces left'),
  'whole': AiFraction(bar: false, parts: 1, shaded: 1),
  'number line': AiNumberLine(
    from: -10,
    to: 10,
    step: 1,
    points: [AiMark(-10, 'the coldest day of the year'), AiMark(10, 'the warmest'), AiMark(0)],
  ),
  'right triangle': AiTriangle(sides: [3, 4, 5], labels: ['a = 3 cm', 'b = 4 cm', 'c = ?'], rightAngle: true),
  'right triangle, longest first': AiTriangle(sides: [5, 4, 3], labels: ['h', 'x', 'y'], rightAngle: true),
  'triangle': AiTriangle(sides: [4, 5, 6], labels: ['four centimetres', '', 'six centimetres'], rightAngle: false),
  'rectangle': AiRectangle(width: 12, height: 3, widthLabel: 'length = 12 metres', heightLabel: 'breadth = 3 metres'),
  'tall rectangle': AiRectangle(width: 1, height: 9),
  'circle': AiCircle(radiusLabel: 'radius = 7 cm', diameterLabel: 'diameter = 14 cm'),
  'line graph': AiLineGraph(
    points: [(0, -5), (1, 0), (2, 5), (3, 40)],
    xLabel: 'time in hours',
    yLabel: 'distance in kilometres',
  ),
  'flat line graph': AiLineGraph(points: [(0, 0), (1, 0)]),
  'bar chart': AiBarChart(bars: [AiMark(40, 'Children who like cricket'), AiMark(0, 'None')], yLabel: 'Pupils'),
  'cycle of four': AiStages([
    AiStage('Evaporation', 'The sun heats water'),
    AiStage('Condensation', 'Clouds form'),
    AiStage('Precipitation', 'Rain falls'),
    AiStage('Collection', 'Water gathers in seas'),
  ], cycle: true),
  'cycle of three': AiStages([AiStage('Egg'), AiStage('Caterpillar'), AiStage('Butterfly')], cycle: true),
  'flow': AiStages([AiStage('Grass', 'makes food'), AiStage('Deer'), AiStage('Tiger')], cycle: false),
};

void main() {
  Future<void> show(WidgetTester tester, List<AiPart> parts, {double textScale = 1}) async {
    await tester.pumpAppScaled(
      Scaffold(
        body: SingleChildScrollView(
          child: Padding(padding: const EdgeInsets.all(48), child: AiLessonView(parts)),
        ),
      ),
      textScale: textScale,
      size: const Size(360, 720),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('draws each part under its heading, with the maths set properly', (tester) async {
    await show(tester, lesson);
    for (final heading in ['THINK OF IT LIKE THIS', 'PICTURE', 'WRITTEN AS', 'STEP BY STEP', 'YOUR TURN']) {
      expect(find.text(heading), findsOneWidget);
    }
    expect(find.text('Cut one roti into 4 equal pieces and eat 1.'), findsOneWidget);
    expect(find.text('eaten'), findsOneWidget);
    expect(find.text('3 pieces left'), findsOneWidget);
    expect(find.text('1 piece out of 4'), findsOneWidget);
    expect(find.text('Count all the pieces.'), findsOneWidget);
    expect(find.text('1'), findsWidgets);
    expect(find.byType(Math), findsNWidgets(2));
    // The maths is drawn, not written.
    expect(find.text('¼'), findsNothing);
  });

  testWidgets('writes maths that cannot be drawn in plain characters', (tester) async {
    await show(tester, const [AiFormulaPart(AiMaths(tex: r'\frac{', plain: '¼', spoken: 'x'))]);
    expect(find.text('¼'), findsOneWidget);
  });

  testWidgets('shades the pieces of a bar and draws each bar of a chart', (tester) async {
    await show(tester, [
      AiPicturePart(_pictures['fraction bar']!),
      AiPicturePart(_pictures['bar chart']!),
      AiPicturePart(_pictures['rectangle']!),
    ]);
    expect(find.byKey(const ValueKey('aiPicture.piece.3')), findsOneWidget);
    expect(find.byKey(const ValueKey('aiPicture.piece.4')), findsNothing);
    expect(tester.getSize(find.byKey(const ValueKey('aiPicture.bar.0'))).width, greaterThan(100));
    expect(tester.getSize(find.byKey(const ValueKey('aiPicture.bar.1'))).width, 0);
    final rectangle = tester.getSize(find.byKey(const Key('aiPicture.rectangle')));
    expect(rectangle.width / rectangle.height, closeTo(4, 0.01));
    expect(find.text('length = 12 metres'), findsOneWidget);
  });

  testWidgets('goes round a square for a cycle of four, and down the card when its words would not fit', (
    tester,
  ) async {
    const cycle = [
      AiPicturePart(AiStages([AiStage('Sun'), AiStage('Sky'), AiStage('Rain'), AiStage('Sea')], cycle: true)),
    ];
    await show(tester, cycle);
    expect(find.byKey(const Key('aiPicture.cycle')), findsOneWidget);
    expect(find.byKey(const Key('aiPicture.again')), findsNothing);
    Offset at(String title) => tester.getTopLeft(find.text(title));
    // The boxes of a row are level, whether or not a title takes a second line.
    double level(String title) => tester.getCenter(find.text(title)).dy;
    expect(level('1. Sun'), level('2. Sky'));
    expect(level('4. Sea'), level('3. Rain'));
    expect(at('4. Sea').dx, at('1. Sun').dx);

    await show(tester, cycle, textScale: 3);
    expect(find.byKey(const Key('aiPicture.cycle')), findsNothing);
    expect(find.byKey(const Key('aiPicture.again')), findsOneWidget);
    expect(at('2. Sky').dy, greaterThan(at('1. Sun').dy));

    // Long words do not fit half a card, at any size.
    await show(tester, [AiPicturePart(_pictures['cycle of four']!)]);
    expect(find.byKey(const Key('aiPicture.cycle')), findsNothing);
  });

  testWidgets('puts names that would run into each other on rows of their own on a number line', (tester) async {
    Future<double> heightWith(double second) async {
      await show(tester, [
        AiPicturePart(
          AiNumberLine(
            from: 0,
            to: 10,
            step: 1,
            points: [const AiMark(1, 'start'), AiMark(second, 'stop')],
          ),
        ),
      ]);
      return tester.getSize(find.byKey(const Key('aiPicture.numberLine'))).height;
    }

    final apart = await heightWith(9);
    final close = await heightWith(2);
    expect(close, greaterThan(apart));
  });

  testWidgets('a flow does not come back to its start', (tester) async {
    await show(tester, [AiPicturePart(_pictures['flow']!)]);
    expect(find.byKey(const Key('aiPicture.again')), findsNothing);
    expect(find.byIcon(Icons.arrow_downward), findsNWidgets(2));
  });

  for (final scale in [1.0, 3.0]) {
    for (final MapEntry(key: name, value: picture) in _pictures.entries) {
      testWidgets('draws a $name at text scale $scale with nothing cut', (tester) async {
        await show(tester, [AiPicturePart(picture)], textScale: scale);
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 200), isEmpty);
      });
    }

    testWidgets('draws a whole lesson at text scale $scale with nothing cut', (tester) async {
      await show(tester, lesson, textScale: scale);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 200), isEmpty);
    });
  }
}
