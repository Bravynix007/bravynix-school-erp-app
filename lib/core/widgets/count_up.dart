import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:flutter/material.dart';

/// A whole number a figure counts up to, and how each step of the count is written. Counting is in whole numbers: a
/// count of students, or the rupees of an amount.
class StatCount {
  const new(this.to, this.format);

  /// A count of things, written the Indian way (1,24,500).
  const new of(this.to) : format = Formatters.count;

  /// The rupees of [amount] ("124500.00"), written as [Formatters.rupees] writes them; the paise are left out, as there.
  /// Null for something that is not an amount, which is shown as it is, without counting.
  static StatCount? rupees(String amount) {
    final paise = paiseOf(amount);
    if (paise == null) return null;
    return StatCount(paise ~/ 100, (rupees) => Formatters.rupees(decimalOfPaise(rupees * 100)));
  }

  final int to;
  final String Function(int) format;
}

/// A figure that counts up from 0 to its value when it first shows, and from the old to the new value when that
/// changes. At the end it shows [text] itself, so the figure on the screen is always the one given. With reduced motion
/// there is no counting: the figure is just there. A screen reader hears [text] and never a number half way.
class CountUp extends StatelessWidget {
  const new({required this.count, required this.text, this.style, super.key});

  final StatCount count;

  /// The figure when the count is done.
  final String text;
  final TextStyle? style;

  static const Duration duration = Duration(milliseconds: 700);

  Text _text(String shown) => Text(shown, maxLines: 1, softWrap: false, style: style);

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return _text(text);
    return Semantics(
      label: text,
      excludeSemantics: true,
      child: TweenAnimationBuilder<int>(
        tween: IntTween(begin: 0, end: count.to),
        duration: duration,
        curve: Curves.easeOutCubic,
        builder: (context, step, _) => _text(step == count.to ? text : count.format(step)),
      ),
    );
  }
}
