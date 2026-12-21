import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// The soft coloured light behind the tab screens: the accent glowing from the top left, a cool blue at the right and
/// a warm touch at the bottom, over the page colour. It never moves and has no blur, so it costs a few gradient fills
/// and nothing while scrolling. Module screens do not use it (they have a plain page and a glow at the top), so a
/// page that slides in over a tab does not ghost against it.
class AuroraBackdrop extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  static const _glowAccent = _Light(Alignment.topLeft, radius: 1.1, alpha: 0.3);
  static const _glowCool = _Light(Alignment(1, -0.2), radius: 0.9, alpha: 0.14);
  static const _glowWarm = _Light(Alignment(-0.2, 1.1), radius: 0.9, alpha: 0.08);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        children: [
          RepaintBoundary(
            child: Stack(
              children: [
                _glow(_glowAccent, theme.colorScheme.primary),
                _glow(_glowCool, AppColors.info),
                _glow(_glowWarm, AppColors.warning),
              ],
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

/// One light: where it sits, how far it reaches (as a share of the screen's width) and how strong it is.
class _Light {
  const new(this.centre, {required this.radius, required this.alpha});

  final Alignment centre;
  final double radius;
  final double alpha;
}

Widget _glow(_Light light, Color colour) => Positioned.fill(
  child: DecoratedBox(
    decoration: BoxDecoration(
      gradient: RadialGradient(
        center: light.centre,
        radius: light.radius,
        colors: [
          colour.withValues(alpha: light.alpha),
          colour.withValues(alpha: 0),
        ],
      ),
    ),
  ),
);

/// The light at the top of a module screen, in place of the whole aurora: the accent glowing from the top left and a
/// cool blue at the top right, fading out to nothing before the bottom edge of [height]. A radial gradient's radius is
/// a share of the box's shorter side, which is its height here, so a radius of 1 or less never leaves a hard edge. Put
/// it behind the top of the page; it draws over the page colour and paints nothing else, so what is over it (the bar,
/// glass cards) shows it through.
class TopGlow extends StatelessWidget {
  const new({this.height = 260, super.key});

  final double height;

  static const _accent = _Light(Alignment.topLeft, radius: 1, alpha: 0.3);
  static const _cool = _Light(Alignment.topRight, radius: 0.8, alpha: 0.18);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: SizedBox(
            height: height,
            width: double.infinity,
            child: Stack(
              children: [_glow(_accent, Theme.of(context).colorScheme.primary), _glow(_cool, AppColors.info)],
            ),
          ),
        ),
      ),
    );
  }
}
