import 'package:flutter/material.dart';

/// The outline of a focused text field: the accent line, and a soft ring of
/// the accent around it. Used as the theme's `focusedBorder`, so every field in
/// the app gets it, including the plain `TextField`s of screens.
class HaloBorder extends OutlineInputBorder {
  const new({required this.halo, super.borderRadius, super.borderSide, super.gapPadding});

  /// The colour of the ring outside the outline.
  final Color halo;

  /// How wide the ring is.
  static const ringWidth = 4.0;

  @override
  OutlineInputBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => HaloBorder(
    halo: halo,
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
    gapPadding: gapPadding ?? this.gapPadding,
  );

  @override
  OutlineInputBorder scale(double t) => HaloBorder(
    halo: halo,
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
    gapPadding: gapPadding * t,
  );

  /// Coming into focus the ring fades in with the outline. (Going out, the plain outline takes over at once.)
  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) {
    if (a is! OutlineInputBorder) return super.lerpFrom(a, t);
    final from = a is HaloBorder ? a.halo : halo.withValues(alpha: 0);
    return HaloBorder(
      halo: Color.lerp(from, halo, t)!,
      borderRadius: BorderRadius.lerp(a.borderRadius, borderRadius, t)!,
      borderSide: BorderSide.lerp(a.borderSide, borderSide, t),
      gapPadding: gapPadding,
    );
  }

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    // The outline is drawn inside the field's box, so the ring, stroked on a line half its width outside the box,
    // starts exactly where the outline ends.
    canvas.drawRRect(
      borderRadius.resolve(textDirection).toRRect(rect).inflate(ringWidth / 2),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = ringWidth
        ..color = halo,
    );
    super.paint(
      canvas,
      rect,
      gapStart: gapStart,
      gapExtent: gapExtent,
      gapPercentage: gapPercentage,
      textDirection: textDirection,
    );
  }

  @override
  bool operator ==(Object other) => super == other && other is HaloBorder && other.halo == halo;

  @override
  int get hashCode => Object.hash(super.hashCode, halo);
}
