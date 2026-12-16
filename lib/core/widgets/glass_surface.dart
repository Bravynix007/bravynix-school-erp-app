import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:flutter/material.dart';

/// The one glass surface: a soft white diagonal fill, a rim of light on the
/// top-left edge, a faint highlight inside the top edge and two shadows. Cards,
/// tiles and bars are built on it, so the glass look is written here once.
/// There is no blur: the look comes from layers, which keeps lists fast. Real
/// blur is only for the surfaces that float over scrolling content.
///
/// The child sits on a transparent [Material], so ink and buttons inside work
/// as they do on a card. `flat` keeps only the tight contact shadow, for long
/// lists.
class GlassSurface extends StatelessWidget {
  const new({
    required this.child,
    this.radius = AppRadius.card,
    this.padding = EdgeInsets.zero,
    this.flat = false,
    super.key,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final borderRadius = BorderRadius.circular(radius);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tokens.fillStart, tokens.fillEnd],
        ),
        boxShadow: flat ? tokens.flatShadow : tokens.shadow,
      ),
      child: CustomPaint(
        foregroundPainter: _RimPainter(radius: radius, tokens: tokens),
        child: ClipRRect(
          borderRadius: borderRadius,
          child: Material(
            type: MaterialType.transparency,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// The 1.2 px rim (bright top-left, clear in the middle, soft bottom-right)
/// and the highlight line just inside the top edge.
class _RimPainter extends CustomPainter {
  const new({required this.radius, required this.tokens});

  final double radius;
  final GlassTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final rim = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [tokens.rimBright, tokens.rimClear, tokens.rimMid, tokens.rimEdge],
        stops: const [0, 0.38, 0.7, 1],
      ).createShader(bounds);
    canvas.drawRRect(RRect.fromRectAndRadius(bounds, Radius.circular(radius)).deflate(0.6), rim);

    final highlight = Paint()
      ..strokeWidth = 1
      ..shader = LinearGradient(
        colors: [tokens.rimClear, tokens.highlight, tokens.highlight, tokens.rimClear],
        stops: const [0, 0.2, 0.8, 1],
      ).createShader(bounds);
    canvas.drawLine(Offset(radius * 0.5, 1.6), Offset(size.width - radius * 0.5, 1.6), highlight);
  }

  @override
  bool shouldRepaint(_RimPainter old) => old.radius != radius || old.tokens != tokens;
}
