import 'package:bravynix_school_erp/features/ai_chat/data/ai_lesson_models.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/ai_chat.dart';

void main() {
  AiPart read(Map<String, Object?> json) => AiLessonModels.part(json);

  AiPicture picture(Map<String, Object?> json) => (read({'type': 'picture', 'picture': json}) as AiPicturePart).picture;

  group('reading the parts of a learning answer', () {
    const maths = {'tex': r'\frac{1}{4}', 'plain': '¼', 'spoken': 'one by four'};

    test('reads each kind of words', () {
      expect(read({'type': 'example', 'text': 'a'}), const AiTextPart(AiTextKind.example, 'a'));
      expect(read({'type': 'text', 'text': 'b'}), const AiTextPart(AiTextKind.explanation, 'b'));
      expect(read({'type': 'turn', 'text': 'c'}), const AiTextPart(AiTextKind.yourTurn, 'c'));
    });

    test('reads a formula with and without its caption, and steps of both forms', () {
      expect(
        read({'type': 'formula', ...maths, 'caption': '1 of 4'}),
        const AiFormulaPart(quarter, caption: '1 of 4'),
      );
      expect(read({'type': 'formula', ...maths}), const AiFormulaPart(quarter));
      expect(
        read({
          'type': 'steps',
          'steps': [
            {'text': 'Count.'},
            maths,
          ],
        }),
        const AiStepsPart([AiStep.sentence('Count.'), AiStep.maths(quarter)]),
      );
    });

    test('reads every picture the app draws', () {
      expect(
        picture({'kind': 'fraction', 'shape': 'bar', 'parts': 4, 'shaded': 1, 'shadedLabel': 'eaten'}),
        const AiFraction(bar: true, parts: 4, shaded: 1, shadedLabel: 'eaten'),
      );
      expect(
        picture({
          'kind': 'number_line',
          'from': 0,
          'to': 1,
          'step': 0.5,
          'points': [
            {'value': 0.5, 'label': 'half'},
          ],
        }),
        const AiNumberLine(from: 0, to: 1, step: 0.5, points: [AiMark(0.5, 'half')]),
      );
      expect(
        picture({
          'kind': 'triangle',
          'sides': [3, 4, 5],
          'labels': ['a', '', 'c'],
          'rightAngle': true,
        }),
        const AiTriangle(sides: [3, 4, 5], labels: ['a', '', 'c'], rightAngle: true),
      );
      expect(
        picture({'kind': 'rectangle', 'width': 6, 'height': 4, 'widthLabel': '6 cm'}),
        const AiRectangle(width: 6, height: 4, widthLabel: '6 cm'),
      );
      expect(picture({'kind': 'circle', 'radiusLabel': 'r'}), const AiCircle(radiusLabel: 'r'));
      expect(
        picture({
          'kind': 'line_graph',
          'xLabel': 'hours',
          'points': [
            {'x': 0, 'y': 0},
            {'x': 1, 'y': 2},
          ],
        }),
        const AiLineGraph(points: [(0, 0), (1, 2)], xLabel: 'hours'),
      );
      expect(
        picture({
          'kind': 'bar_chart',
          'yLabel': 'pupils',
          'bars': [
            {'label': 'Red', 'value': 4},
          ],
        }),
        const AiBarChart(bars: [AiMark(4, 'Red')], yLabel: 'pupils'),
      );
      const items = [
        {'title': 'One', 'note': 'first'},
        {'title': 'Two'},
      ];
      expect(
        picture({'kind': 'cycle', 'items': items}),
        const AiStages([AiStage('One', 'first'), AiStage('Two')], cycle: true),
      );
      expect((picture({'kind': 'flow', 'items': items}) as AiStages).cycle, isFalse);
    });

    test('reads what a picture shows, to say it aloud', () {
      expect(
        read({
          'type': 'picture',
          'alt': 'A circle of radius r',
          'picture': {'kind': 'circle', 'radiusLabel': 'r'},
        }),
        const AiPicturePart(AiCircle(radiusLabel: 'r'), alt: 'A circle of radius r'),
      );
    });

    test('takes what this version cannot read as unread, so the plain words are shown', () {
      for (final raw in [
        {'type': 'video', 'text': 'x'},
        {'type': 'text'},
        {'type': 'formula', 'tex': 'x'},
        {
          'type': 'steps',
          'steps': [
            {'code': 'x'},
          ],
        },
        {
          'type': 'picture',
          'picture': {'kind': 'map'},
        },
        {
          'type': 'picture',
          'picture': {'kind': 'fraction', 'shape': 'bar', 'parts': 0, 'shaded': 0},
        },
        {
          'type': 'picture',
          'picture': {
            'kind': 'number_line',
            'from': 0,
            'to': 1,
            'step': 1,
            'points': [
              {'label': 'x'},
            ],
          },
        },
        {
          'type': 'picture',
          'picture': {
            'kind': 'line_graph',
            'points': [
              {'x': 0, 'y': 0},
            ],
          },
        },
        {
          'type': 'picture',
          'picture': {
            'kind': 'line_graph',
            'points': [
              {'x': 0},
            ],
          },
        },
        {
          'type': 'picture',
          'picture': {'kind': 'bar_chart', 'bars': <Object?>[]},
        },
        {
          'type': 'picture',
          'picture': {
            'kind': 'bar_chart',
            'bars': [
              {'label': 'x'},
            ],
          },
        },
        {
          'type': 'picture',
          'picture': {
            'kind': 'flow',
            'items': [
              {'note': 'x'},
            ],
          },
        },
        'words',
        null,
        for (final figures in <Map<String, Object?>>[
          {'kind': 'fraction', 'shape': 'bar', 'parts': 4, 'shaded': 5},
          {'kind': 'fraction', 'shape': 'bar', 'parts': 4, 'shaded': -1},
          {'kind': 'number_line', 'from': 1, 'to': 1, 'step': 1, 'points': <Object?>[]},
          {'kind': 'number_line', 'from': 0, 'to': 1, 'step': 0, 'points': <Object?>[]},
          {
            'kind': 'triangle',
            'sides': [0, 4, 5],
            'labels': ['a', 'b', 'c'],
            'rightAngle': false,
          },
          {
            'kind': 'triangle',
            'sides': [3, 0, 5],
            'labels': ['a', 'b', 'c'],
            'rightAngle': false,
          },
          {
            'kind': 'triangle',
            'sides': [3, 4, 0],
            'labels': ['a', 'b', 'c'],
            'rightAngle': false,
          },
          {'kind': 'rectangle', 'width': 0, 'height': 1},
          {'kind': 'rectangle', 'width': 1, 'height': 0},
          {
            'kind': 'bar_chart',
            'bars': [
              {'label': 'x', 'value': -1},
            ],
          },
          {'kind': 'flow', 'items': <Object?>[]},
        ])
          {'type': 'picture', 'picture': figures},
      ]) {
        expect(AiLessonModels.part(raw), const AiUnreadPart(), reason: '$raw');
      }
    });

    test('has no parts for a records answer', () {
      expect(AiLessonModels.parts(null), isEmpty);
      expect(canDrawLesson(const []), isFalse);
      expect(canDrawLesson(lesson), isTrue);
      expect(canDrawLesson(const [...lesson, AiUnreadPart()]), isFalse);
    });
  });

  group('what is said aloud', () {
    test('says a formula in its spoken form and a picture by its description and words', () {
      expect(spokenOf(lesson[2]), 'one by four\n1 piece out of 4');
      expect(spokenOf(lesson[3]), 'Count all the pieces.\none by four');
      expect(spokenOf(lesson[1]), 'A roti in 4 pieces with 1 eaten\neaten\n3 pieces left');
      expect(spokenOf(lesson[5]), 'If you eat one more, what fraction is eaten?');
      expect(spokenOf(const AiUnreadPart()), '');
    });

    test('reads out the words written in each picture', () {
      String said(AiPicture picture) => spokenOf(AiPicturePart(picture));
      expect(
        said(const AiStages([AiStage('Rain', 'water falls'), AiStage('Sea')], cycle: true)),
        '1. Rain, water falls\n2. Sea',
      );
      expect(said(const AiBarChart(bars: [AiMark(2.5, 'Red')])), 'Red: 2.5');
      expect(said(const AiTriangle(sides: [3, 4, 5], labels: ['a', '', 'c'], rightAngle: false)), 'a\nc');
      expect(said(const AiRectangle(width: 2, height: 1, heightLabel: 'h')), 'h');
      expect(said(const AiCircle(diameterLabel: 'd')), 'd');
      expect(said(const AiNumberLine(from: 0, to: 1, step: 1, points: [])), '');
      expect(said(const AiLineGraph(points: [(0, 0), (1, 1)])), '');
    });

    test('writes a number as short as it is', () {
      expect(pictureNumber(3), '3');
      expect(pictureNumber(-2), '-2');
      expect(pictureNumber(0.5), '0.5');
      expect(pictureNumber(1 / 3), '0.3333');
      expect(pictureNumber(0.001), '0.001');
      expect(pictureNumber(0.125), '0.125');
      expect(pictureNumber(0.625), '0.625');
      expect(pictureNumber(100), '100');
      // Steps of 0.1 from -0.3 come to a hair beside nothing, on either side of it.
      expect(pictureNumber(-0.3 + 3 * 0.1), '0');
      expect(pictureNumber(-5.5e-17), '0');
    });
  });
}
