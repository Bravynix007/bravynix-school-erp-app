import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:flutter/material.dart';

/// Makes whatever it wraps press in while a finger is on it (97% in 90 ms) and
/// spring back a little past full size when it lets go. It only listens, so
/// taps and scrolls reach the child as before. With Reduce motion on it does
/// nothing.
class PressScale extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;

  void _set(bool down) {
    if (_down != down) setState(() => _down = down);
  }

  @override
  Widget build(BuildContext context) {
    final still = reduceMotion(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !still ? 0.97 : 1,
        duration: still ? Duration.zero : Duration(milliseconds: _down ? 90 : 260),
        curve: _down ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
