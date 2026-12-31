import 'package:equatable/equatable.dart';

/// A learning answer comes in parts (API design 10.24): an everyday example, a picture, a formula, steps and a small
/// question to try. A records answer has none.
sealed class AiPart extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// What a text part is for.
enum AiTextKind { example, explanation, yourTurn }

final class AiTextPart extends AiPart {
  const new(this.kind, this.text);

  final AiTextKind kind;
  final String text;

  @override
  List<Object?> get props => [kind, text];
}

/// One line of maths in three forms: LaTeX to draw it, the same in ordinary characters, and how it is said aloud.
class AiMaths extends Equatable {
  const new({required this.tex, required this.plain, required this.spoken});

  final String tex;
  final String plain;
  final String spoken;

  @override
  List<Object?> get props => [tex, plain, spoken];
}

final class AiFormulaPart extends AiPart {
  const new(this.maths, {this.caption});

  final AiMaths maths;

  /// What the formula means, in a few words.
  final String? caption;

  @override
  List<Object?> get props => [maths, caption];
}

/// A solving step: a sentence, or a line of maths.
class AiStep extends Equatable {
  const new sentence(String this.text) : maths = null;

  const new maths(AiMaths this.maths) : text = null;

  final String? text;
  final AiMaths? maths;

  @override
  List<Object?> get props => [text, maths];
}

final class AiStepsPart extends AiPart {
  const new(this.steps);

  final List<AiStep> steps;

  @override
  List<Object?> get props => [steps];
}

final class AiPicturePart extends AiPart {
  const new(this.picture, {this.alt});

  final AiPicture picture;

  /// What the picture shows, in a sentence.
  final String? alt;

  @override
  List<Object?> get props => [picture, alt];
}

/// A part, or a picture, that this version of the app cannot read: the answer is then shown in its plain words.
final class AiUnreadPart extends AiPart {
  const new();
}

/// What the app draws. The server has checked the figures (a triangle's sides meet, no more pieces are shaded than
/// there are).
sealed class AiPicture extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

final class AiFraction extends AiPicture {
  const new({required this.bar, required this.parts, required this.shaded, this.shadedLabel, this.restLabel});

  /// A bar; otherwise a circle.
  final bool bar;
  final int parts;
  final int shaded;
  final String? shadedLabel;
  final String? restLabel;

  @override
  List<Object?> get props => [bar, parts, shaded, shadedLabel, restLabel];
}

/// A marked point of a number line, or a bar of a chart.
class AiMark extends Equatable {
  const new(this.value, [this.label]);

  final double value;
  final String? label;

  @override
  List<Object?> get props => [value, label];
}

final class AiNumberLine extends AiPicture {
  const new({required this.from, required this.to, required this.step, required this.points});

  final double from;
  final double to;
  final double step;
  final List<AiMark> points;

  @override
  List<Object?> get props => [from, to, step, points];
}

final class AiTriangle extends AiPicture {
  const new({required this.sides, required this.labels, required this.rightAngle});

  /// The three side lengths, which give the shape.
  final List<double> sides;

  /// What is written beside each side, in the same order; may be empty.
  final List<String> labels;

  /// The right angle is the one opposite the longest side.
  final bool rightAngle;

  @override
  List<Object?> get props => [sides, labels, rightAngle];
}

final class AiRectangle extends AiPicture {
  const new({required this.width, required this.height, this.widthLabel, this.heightLabel});

  final double width;
  final double height;
  final String? widthLabel;
  final String? heightLabel;

  @override
  List<Object?> get props => [width, height, widthLabel, heightLabel];
}

final class AiCircle extends AiPicture {
  const new({this.radiusLabel, this.diameterLabel});

  final String? radiusLabel;
  final String? diameterLabel;

  @override
  List<Object?> get props => [radiusLabel, diameterLabel];
}

final class AiLineGraph extends AiPicture {
  const new({required this.points, this.xLabel, this.yLabel});

  /// Left to right.
  final List<(double, double)> points;
  final String? xLabel;
  final String? yLabel;

  @override
  List<Object?> get props => [points, xLabel, yLabel];
}

final class AiBarChart extends AiPicture {
  const new({required this.bars, this.yLabel});

  final List<AiMark> bars;
  final String? yLabel;

  @override
  List<Object?> get props => [bars, yLabel];
}

/// A stage of a cycle or a flow.
class AiStage extends Equatable {
  const new(this.title, [this.note]);

  final String title;
  final String? note;

  @override
  List<Object?> get props => [title, note];
}

/// Stages one after another; a [cycle] goes round again.
final class AiStages extends AiPicture {
  const new(this.items, {required this.cycle});

  final List<AiStage> items;
  final bool cycle;

  @override
  List<Object?> get props => [items, cycle];
}

/// Whether a lesson can be drawn: it has parts and this version of the app reads every one of them.
bool canDrawLesson(List<AiPart> parts) => parts.isNotEmpty && !parts.any((part) => part is AiUnreadPart);

/// What a part says aloud, for the voice and the screen reader: a formula is said in its spoken form, and a picture by
/// its description and the words written in it.
String spokenOf(AiPart part) => switch (part) {
  AiTextPart(:final text) => text,
  AiFormulaPart(:final maths, :final caption) => [maths.spoken, ?caption].join('\n'),
  AiStepsPart(:final steps) => [for (final step in steps) step.maths?.spoken ?? step.text!].join('\n'),
  AiPicturePart(:final picture, :final alt) => [?alt, ..._wordsOf(picture)].join('\n'),
  AiUnreadPart() => '',
};

List<String> _wordsOf(AiPicture picture) => switch (picture) {
  AiStages(:final items) => [
    for (final (index, item) in items.indexed) '${index + 1}. ${[item.title, ?item.note].join(', ')}',
  ],
  AiBarChart(:final bars) => [for (final bar in bars) '${bar.label}: ${pictureNumber(bar.value)}'],
  AiTriangle(:final labels) => [
    for (final label in labels)
      if (label.isNotEmpty) label,
  ],
  AiRectangle(:final widthLabel, :final heightLabel) => [?widthLabel, ?heightLabel],
  AiCircle(:final radiusLabel, :final diameterLabel) => [?radiusLabel, ?diameterLabel],
  AiFraction(:final shadedLabel, :final restLabel) => [?shadedLabel, ?restLabel],
  AiNumberLine() || AiLineGraph() => const [],
};

/// A number as a picture writes it: `3`, `0.5`, `0.125`, `0.3333`.
String pictureNumber(double value) {
  final written = value.toStringAsFixed(4).replaceFirst(RegExp(r'\.?0+$'), '');
  // A sum of steps may fall a hair below nothing.
  return written == '-0' ? '0' : written;
}
