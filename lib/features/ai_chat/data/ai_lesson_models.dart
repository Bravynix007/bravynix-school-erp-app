import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';

/// JSON → domain for the parts of a learning answer (API design 10.24). Anything this version does not know, or cannot
/// read, is an [AiUnreadPart], so the answer is shown in its plain words instead of with a piece missing.
abstract final class AiLessonModels {
  /// The `parts` of a message; none for a records answer.
  static List<AiPart> parts(Object? raw) => raw is List ? [for (final item in raw) part(item)] : const [];

  static AiPart part(Object? raw) {
    final read = switch (raw) {
      {'type': 'example', 'text': final String text} => AiTextPart(AiTextKind.example, text),
      {'type': 'text', 'text': final String text} => AiTextPart(AiTextKind.explanation, text),
      {'type': 'turn', 'text': final String text} => AiTextPart(AiTextKind.yourTurn, text),
      {'type': 'formula'} => _formula(raw as Map),
      {'type': 'steps', 'steps': final List<Object?> steps} => _steps(steps),
      {'type': 'picture', 'picture': final Map<Object?, Object?> picture} => _picture(picture, raw as Map),
      _ => null,
    };
    return read ?? const AiUnreadPart();
  }

  static AiMaths? _maths(Object? raw) => switch (raw) {
    {'tex': final String tex, 'plain': final String plain, 'spoken': final String spoken} => AiMaths(
      tex: tex,
      plain: plain,
      spoken: spoken,
    ),
    _ => null,
  };

  static AiPart? _formula(Map<Object?, Object?> json) {
    final maths = _maths(json);
    return maths == null ? null : AiFormulaPart(maths, caption: _text(json['caption']));
  }

  static AiPart? _steps(List<Object?> raw) {
    final steps = <AiStep>[];
    for (final item in raw) {
      final maths = _maths(item);
      if (maths != null) {
        steps.add(AiStep.maths(maths));
      } else if (item case {'text': final String text}) {
        steps.add(AiStep.sentence(text));
      } else {
        return null;
      }
    }
    return AiStepsPart(steps);
  }

  static AiPart? _picture(Map<Object?, Object?> raw, Map<Object?, Object?> part) {
    final picture = switch (raw) {
      {'kind': 'fraction', 'shape': final String shape, 'parts': final int parts, 'shaded': final int shaded}
          when parts > 0 && shaded >= 0 && shaded <= parts =>
        AiFraction(
          bar: shape == 'bar',
          parts: parts,
          shaded: shaded,
          shadedLabel: _text(raw['shadedLabel']),
          restLabel: _text(raw['restLabel']),
        ),
      {
        'kind': 'number_line',
        'from': final num from,
        'to': final num to,
        'step': final num step,
        'points': final List<Object?> points,
      }
          when from < to && step > 0 =>
        _numberLine(from.toDouble(), to.toDouble(), step.toDouble(), points),
      {
        'kind': 'triangle',
        'sides': [final num a, final num b, final num c],
        'labels': [final String x, final String y, final String z],
        'rightAngle': final bool rightAngle,
      }
          when a > 0 && b > 0 && c > 0 =>
        AiTriangle(sides: [a.toDouble(), b.toDouble(), c.toDouble()], labels: [x, y, z], rightAngle: rightAngle),
      {'kind': 'rectangle', 'width': final num width, 'height': final num height} when width > 0 && height > 0 =>
        AiRectangle(
          width: width.toDouble(),
          height: height.toDouble(),
          widthLabel: _text(raw['widthLabel']),
          heightLabel: _text(raw['heightLabel']),
        ),
      {'kind': 'circle'} => AiCircle(
        radiusLabel: _text(raw['radiusLabel']),
        diameterLabel: _text(raw['diameterLabel']),
      ),
      {'kind': 'line_graph', 'points': final List<Object?> points} => _lineGraph(points, raw),
      {'kind': 'bar_chart', 'bars': final List<Object?> bars} => _barChart(bars, raw),
      {'kind': 'cycle' || 'flow', 'items': final List<Object?> items} => _stages(items, cycle: raw['kind'] == 'cycle'),
      _ => null,
    };
    return picture == null ? null : AiPicturePart(picture, alt: _text(part['alt']));
  }

  static String? _text(Object? raw) => raw is String ? raw : null;

  static AiPicture? _numberLine(double from, double to, double step, List<Object?> raw) {
    final points = <AiMark>[];
    for (final item in raw) {
      if (item case {'value': final num value}) {
        points.add(AiMark(value.toDouble(), _text(item['label'])));
      } else {
        return null;
      }
    }
    return AiNumberLine(from: from, to: to, step: step, points: points);
  }

  static AiPicture? _lineGraph(List<Object?> raw, Map<Object?, Object?> json) {
    final points = <(double, double)>[];
    for (final item in raw) {
      if (item case {'x': final num x, 'y': final num y}) {
        points.add((x.toDouble(), y.toDouble()));
      } else {
        return null;
      }
    }
    return points.length < 2
        ? null
        : AiLineGraph(points: points, xLabel: _text(json['xLabel']), yLabel: _text(json['yLabel']));
  }

  static AiPicture? _barChart(List<Object?> raw, Map<Object?, Object?> json) {
    final bars = <AiMark>[];
    for (final item in raw) {
      if (item case {'label': final String label, 'value': final num value} when value >= 0) {
        bars.add(AiMark(value.toDouble(), label));
      } else {
        return null;
      }
    }
    return bars.isEmpty ? null : AiBarChart(bars: bars, yLabel: _text(json['yLabel']));
  }

  static AiPicture? _stages(List<Object?> raw, {required bool cycle}) {
    final items = <AiStage>[];
    for (final item in raw) {
      if (item case {'title': final String title}) {
        items.add(AiStage(title, _text(item['note'])));
      } else {
        return null;
      }
    }
    return items.isEmpty ? null : AiStages(items, cycle: cycle);
  }
}
