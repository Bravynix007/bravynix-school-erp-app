import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_lesson_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ai_chat.dart';
import '../../helpers/app_font.dart';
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
    expect(find.byType(Math), findsWidgets);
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

  /// Everything painted by the widget with [key], in the order it was painted.
  List<(Symbol, List<dynamic>)> painted(WidgetTester tester, String key) {
    final calls = <(Symbol, List<dynamic>)>[];
    expect(
      tester.renderObject(find.byKey(Key(key))),
      paints..everything((method, arguments) {
        calls.add((method, arguments));
        return true;
      }),
    );
    return calls;
  }

  List<List<dynamic>> of(List<(Symbol, List<dynamic>)> calls, Symbol method) => [
    for (final (name, arguments) in calls)
      if (name == method) arguments,
  ];

  /// Where each painted name lies.
  List<Rect> namesIn(List<(Symbol, List<dynamic>)> calls) => [
    for (final [ui.Paragraph paragraph, Offset at] in of(calls, #drawParagraph))
      Rect.fromCenter(
        center: at + Offset(paragraph.width / 2, paragraph.height / 2),
        width: paragraph.longestLine,
        height: paragraph.height,
      ),
  ];

  ColorScheme scheme(WidgetTester tester) => Theme.of(tester.element(find.byType(AiLessonView))).colorScheme;

  group('a line of maths wider than the card', () {
    const photosynthesis = AiFormulaPart(
      AiMaths(
        tex: r'6CO_2 + 6H_2O + light \to C_6H_{12}O_6 + 6O_2',
        plain: '6CO₂ + 6H₂O + light → C₆H₁₂O₆ + 6O₂',
        spoken: 'x',
      ),
    );

    testWidgets('is broken at its signs, with every piece in sight', (tester) async {
      await show(tester, const [photosynthesis]);
      final pieces = [
        for (var i = 0; i < find.byType(Math).evaluate().length; i++) tester.getRect(find.byType(Math).at(i)),
      ];
      expect(pieces.length, greaterThan(1));
      expect(pieces.map((piece) => piece.bottom).toSet().length, greaterThan(1));
      for (final piece in pieces) {
        expect(piece.left, greaterThanOrEqualTo(48));
        expect(piece.right, lessThanOrEqualTo(360 - 48));
      }
    });

    testWidgets('is kept whole when a sign stands inside a bracket that grows with it', (tester) async {
      await show(tester, const [AiFormulaPart(AiMaths(tex: r'\left( a = b \right)', plain: '(a = b)', spoken: 'x'))]);
      expect(find.byType(Math), findsOneWidget);
      expect(find.text('(a = b)'), findsNothing);
    });

    testWidgets('has a piece that cannot be broken made smaller', (tester) async {
      await show(tester, [
        AiFormulaPart(AiMaths(tex: '\\frac{${'abcde' * 12}}{2}', plain: 'x', spoken: 'x')),
      ]);
      expect(tester.getRect(find.byType(Math)).right, lessThanOrEqualTo(360 - 48));
    });
  });

  testWidgets('writes maths with joined letters in plain characters, in a formula and in a step', (tester) async {
    const area = AiMaths(tex: r'\text{क्षेत्रफल} = 5 \times 4', plain: 'क्षेत्रफल = 5 × 4', spoken: 'x');
    await show(tester, const [
      AiFormulaPart(area),
      AiStepsPart([AiStep.maths(area)]),
    ]);
    expect(find.text('क्षेत्रफल = 5 × 4'), findsNWidgets(2));
    expect(find.byType(Math), findsNothing);
  });

  testWidgets('shades as many pieces of a circle as are taken, from the top', (tester) async {
    await show(tester, const [AiPicturePart(AiFraction(bar: false, parts: 4, shaded: 1))]);
    final arcs = of(painted(tester, 'aiPicture.pie'), #drawArc);
    expect(
      [for (final arc in arcs) (arc[4] as Paint).color.toARGB32()],
      [
        scheme(tester).primary.toARGB32(),
        for (var i = 0; i < 3; i++) scheme(tester).secondaryContainer.toARGB32(),
      ],
    );
    expect(arcs.first[1], closeTo(-math.pi / 2, 1e-9));
    expect(arcs.first[2], closeTo(math.pi / 2, 1e-9));
  });

  testWidgets('colours the pieces of a bar and the words for them alike', (tester) async {
    await show(tester, [AiPicturePart(_pictures['fraction bar']!)]);
    Color colourOf(Finder finder) => (tester.widget<Container>(finder).decoration! as BoxDecoration).color!;
    Color legendOf(String label) => colourOf(
      find.descendant(of: find.widgetWithText(Row, label).first, matching: find.byType(Container)),
    );
    final shaded = scheme(tester).primary;
    final rest = scheme(tester).secondaryContainer;
    expect(
      [for (var i = 0; i < 4; i++) colourOf(find.byKey(ValueKey('aiPicture.piece.$i')))],
      [
        shaded,
        rest,
        rest,
        rest,
      ],
    );
    expect(legendOf('eaten'), shaded);
    expect(legendOf('3 pieces left'), rest);
  });

  testWidgets('marks each point of a number line where its number is', (tester) async {
    await show(tester, const [
      AiPicturePart(AiNumberLine(from: 0, to: 10, step: 1, points: [AiMark(0), AiMark(2.5), AiMark(10)])),
    ]);
    final width = tester.getSize(find.byKey(const Key('aiPicture.numberLine'))).width;
    final calls = painted(tester, 'aiPicture.numberLine');
    expect(
      [for (final circle in of(calls, #drawCircle)) (circle[0] as Offset).dx],
      [16, 16 + (width - 32) / 4, width - 16],
    );
    // The line and a tick at each of the eleven numbers.
    expect(of(calls, #drawLine), hasLength(12));
  });

  testWidgets('draws a line graph the right way up, with its axes named', (tester) async {
    await show(tester, [AiPicturePart(_pictures['line graph']!)]);
    final spots = [for (final circle in of(painted(tester, 'aiPicture.graph'), #drawCircle)) circle[0] as Offset];
    expect(spots, hasLength(4));
    for (var i = 1; i < spots.length; i++) {
      expect(spots[i].dx, greaterThan(spots[i - 1].dx));
      expect(spots[i].dy, lessThan(spots[i - 1].dy));
    }
    expect(find.text('time in hours'), findsOneWidget);
    expect(find.text('distance in kilometres'), findsOneWidget);
  });

  testWidgets('draws each bar of a chart as long as its value, under the name of what is counted', (tester) async {
    await show(tester, const [
      AiPicturePart(AiBarChart(bars: [AiMark(40, 'Red'), AiMark(20, 'Blue')], yLabel: 'Pupils')),
    ]);
    double length(int bar) => tester.getSize(find.byKey(ValueKey('aiPicture.bar.$bar'))).width;
    // The number after each bar takes the same room, both being two figures.
    expect(length(1), closeTo(length(0) / 2, 0.5));
    expect(find.text('Pupils'), findsOneWidget);
  });

  for (final (circle, lines, icons) in [
    (const AiCircle(radiusLabel: 'r = 7'), [const Offset(1, -1)], [Icons.north_east]),
    (const AiCircle(diameterLabel: 'd = 14'), [const Offset(1, 0)], [Icons.swap_horiz]),
    (
      const AiCircle(radiusLabel: 'r = 7', diameterLabel: 'd = 14'),
      [const Offset(1, -1), const Offset(1, 0)],
      [Icons.north_east, Icons.swap_horiz],
    ),
    (const AiCircle(), [const Offset(1, -1)], <IconData>[]),
  ]) {
    testWidgets('draws the lines of a circle that are named: ${circle.radiusLabel}, ${circle.diameterLabel}', (
      tester,
    ) async {
      await show(tester, [AiPicturePart(circle)]);
      final drawn = [
        for (final line in of(painted(tester, 'aiPicture.circle'), #drawLine))
          (line[1] as Offset) - (line[0] as Offset),
      ];
      expect([for (final line in drawn) Offset(line.dx.sign, (line.dy.abs() < 0.01 ? 0 : line.dy.sign))], lines);
      expect([for (final icon in tester.widgetList<Icon>(find.byType(Icon))) icon.icon], icons);
    });
  }

  // Last in the file: loadAppFont keeps the real font for every test after it. Where names lie depends on how wide the
  // real words are.
  group('a triangle', () {
    setUpAll(loadAppFont);

    Future<List<(Symbol, List<dynamic>)>> draw(WidgetTester tester, AiTriangle triangle, {double textScale = 1}) async {
      await show(tester, [AiPicturePart(triangle)], textScale: textScale);
      return painted(tester, 'aiPicture.triangle');
    }

    testWidgets('has its sides to length, its right angle between the short ones and each name by its side', (
      tester,
    ) async {
      final calls = await draw(
        tester,
        const AiTriangle(sides: [3, 4, 5], labels: ['up', 'flat', 'long'], rightAngle: true),
      );
      final paths = [for (final path in of(calls, #drawPath)) (path[0] as Path).getBounds()];
      final shape = paths.first;
      expect(shape.width / shape.height, closeTo(4 / 3, 0.01));
      // The mark of the right angle sits in the bottom left corner.
      expect(paths.last.bottomLeft, shape.bottomLeft);
      final [up, flat, long] = namesIn(calls);
      expect(up.right, lessThanOrEqualTo(shape.left));
      expect(flat.top, greaterThanOrEqualTo(shape.bottom));
      expect(long.center.dx, greaterThan(shape.center.dx));
      expect(long.center.dy, lessThan(shape.center.dy));
    });

    testWidgets('puts the corner of a triangle with no right angle where its sides meet', (tester) async {
      final calls = await draw(
        tester,
        const AiTriangle(sides: [4, 5, 6], labels: ['right', 'left', 'base'], rightAngle: false),
      );
      expect(of(calls, #drawPath), hasLength(2));
      final path = of(calls, #drawPath).first[0] as Path;
      final shape = path.getBounds();
      // The side of 5 runs to the left corner, so the top is 3.75 of the 6 along.
      expect(path.contains(Offset(shape.left + shape.width * 3.75 / 6, shape.top + 1)), isTrue);
      final [right, left, base] = namesIn(calls);
      expect(right.center.dx, greaterThan(shape.center.dx));
      expect(left.center.dx, lessThan(shape.center.dx));
      expect(base.top, greaterThanOrEqualTo(shape.bottom));
    });

    const names = [
      'the distance from home to the school',
      'the distance from school to the market',
      'the distance from the market to home',
    ];
    for (final rightAngle in [true, false]) {
      for (final sides in <List<double>>[
        [3, 4, 5],
        [6, 6, 11],
      ]) {
        for (final scale in [1.0, 3.0]) {
          testWidgets('keeps long names apart: sides $sides, right angle $rightAngle, scale $scale', (tester) async {
            final calls = await draw(
              tester,
              AiTriangle(sides: sides, labels: names, rightAngle: rightAngle),
              textScale: scale,
            );
            final picture = Offset.zero & tester.getSize(find.byKey(const Key('aiPicture.triangle')));
            final placed = namesIn(calls);
            for (final (index, name) in placed.indexed) {
              expect(picture.expandToInclude(name), picture);
              for (final other in placed.skip(index + 1)) {
                expect(name.overlaps(other), isFalse, reason: '$name over $other');
              }
            }
          });
        }
      }
    }
  });
}
