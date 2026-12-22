import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// A title that never breaks a word in half: at a text size where its longest word is wider than the room, it is drawn
/// just small enough for that word to fit. For headings and row titles, which are large already; body text always wraps
/// at the size the person chose. It takes its room from a [LayoutBuilder], so it cannot sit where a parent asks for
/// intrinsic sizes.
class WholeWordText extends StatelessWidget {
  const new(this.text, {this.style, super.key});

  final String text;

  /// The theme's body style when none is given.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) =>
          Text(text, style: style, textScaler: fitWordScaler(context, text, style, constraints.maxWidth)),
    );
  }
}
