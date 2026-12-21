import 'dart:math' as math;

import 'package:flutter/animation.dart';

/// The way a damped spring settles, as an animation curve: it runs past its end a little and comes back, instead of
/// stopping short. [stiffness] and [damping] are those of the motion board (380 and 26, a mass of 1), which overshoot by
/// about 6% and are all but there in 300 ms.
///
/// A spring never quite arrives, so the curve is scaled to end on exactly 1 at the end of the [settle] time, which is
/// long enough (400 ms) for what is cut off to be under 1% of the way.
class SpringCurve extends Curve {
  const new({this.stiffness = 380, this.damping = 26, this.settle = const Duration(milliseconds: 400)})
    : assert(stiffness > 0 && damping > 0, 'A spring needs stiffness and damping'),
      assert(damping * damping < 4 * stiffness, 'Only an underdamped spring runs past its end');

  final double stiffness;
  final double damping;

  /// The time the animation runs, which the curve's 0 to 1 is spread over.
  final Duration settle;

  /// How far the spring has come of its way at [seconds], 1 being its end.
  double _at(double seconds) {
    final decay = damping / 2;
    final frequency = math.sqrt(stiffness - decay * decay);
    return 1 -
        math.exp(-decay * seconds) *
            (math.cos(frequency * seconds) + decay / frequency * math.sin(frequency * seconds));
  }

  @override
  double transformInternal(double t) {
    final seconds = settle.inMicroseconds / Duration.microsecondsPerSecond;
    return _at(t * seconds) / _at(seconds);
  }
}
