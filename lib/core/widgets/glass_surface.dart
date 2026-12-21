import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// The one glass surface: a soft white diagonal fill, a rim of light on the
/// top-left edge, a faint highlight inside the top edge and two shadows. Cards,
/// tiles and bars are built on it, so the glass look is written here once.
/// There is no blur: the look comes from layers, which keeps lists fast. Real
/// blur is only for the surfaces that float over scrolling content.
///
/// The child sits on a transparent [Material], so ink and buttons inside work
/// as they do on a card. Corners are [AppRadius.card], or [radius] for a small tile.
class GlassSurface extends StatelessWidget {
  const new({required this.child, this.radius = AppRadius.card, super.key});

  final Widget child;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    final borderRadius = BorderRadius.circular(radius);
    return CustomPaint(
      painter: _ShadowPainter(radius: radius, shadows: tokens.shadow),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tokens.fillStart, tokens.fillEnd],
          ),
        ),
        child: CustomPaint(
          foregroundPainter: _RimPainter(radius: radius, tokens: tokens),
          child: ClipRRect(
            borderRadius: borderRadius,
            child: Material(
              type: MaterialType.transparency,
              child: child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The shadows of the card, drawn outside its shape only. A box shadow is also
/// painted under the shape, and the fill is see-through, so the card would look
/// darker than the page around it; here the page shows through the glass as it
/// is.
class _ShadowPainter extends CustomPainter {
  const new({required this.radius, required this.shadows});

  final double radius;
  final List<BoxShadow> shadows;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius));
    canvas
      ..save()
      // Everything but the card: a huge rectangle with the card cut out of it.
      ..clipPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(shape.outerRect.inflate(200))
          ..addRRect(shape),
      );
    for (final shadow in shadows) {
      canvas.drawRRect(shape.shift(shadow.offset).inflate(shadow.spreadRadius), shadow.toPaint());
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShadowPainter old) => old.radius != radius || !listEquals(old.shadows, shadows);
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

/// One layer of the glass look as a [Decoration], so a sliver can wear it: the shadows outside the shape, or the rim.
/// It reuses the painters of [GlassSurface], so the look is still written once.
class _GlassLayer extends Decoration {
  const new shadow({required this.radius, required this.shadows}) : tokens = null;
  const new rim({required this.radius, required GlassTokens this.tokens}) : shadows = const [];

  final double radius;
  final List<BoxShadow> shadows;
  final GlassTokens? tokens;

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _GlassLayerPainter(
    switch (tokens) {
      final tokens? => _RimPainter(radius: radius, tokens: tokens),
      null => _ShadowPainter(radius: radius, shadows: shadows),
    },
  );

  @override
  bool operator ==(Object other) =>
      other is _GlassLayer && other.radius == radius && other.tokens == tokens && listEquals(other.shadows, shadows);

  @override
  int get hashCode => Object.hash(radius, tokens, Object.hashAll(shadows));
}

class _GlassLayerPainter extends BoxPainter {
  new(this._painter);

  final CustomPainter _painter;

  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    canvas
      ..save()
      ..translate(offset.dx, offset.dy);
    _painter.paint(canvas, configuration.size!);
    canvas.restore();
  }
}

/// The glass of [GlassSurface] behind a sliver, for a long list that is built as it scrolls and still reads as one card:
/// the shadows, the diagonal fill and the rim are painted over the whole length of [sliver], with the corners of a
/// card at its two ends. The rows of [sliver] sit on a transparent [Material] each, so their ink shows above the glass.
class SliverGlassCard extends StatelessWidget {
  const new({required this.sliver, this.radius = AppRadius.card, super.key});

  final Widget sliver;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final tokens = GlassTokens.of(context);
    return DecoratedSliver(
      decoration: _GlassLayer.shadow(radius: radius, shadows: tokens.shadow),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [tokens.fillStart, tokens.fillEnd],
          ),
        ),
        sliver: DecoratedSliver(
          decoration: _GlassLayer.rim(radius: radius, tokens: tokens),
          position: DecorationPosition.foreground,
          sliver: sliver,
        ),
      ),
    );
  }
}
