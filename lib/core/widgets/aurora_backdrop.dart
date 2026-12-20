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
    Widget glow(_Light light, Color colour) => Positioned.fill(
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
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        children: [
          RepaintBoundary(
            child: Stack(
              children: [
                glow(_glowAccent, theme.colorScheme.primary),
                glow(_glowCool, AppColors.info),
                glow(_glowWarm, AppColors.warning),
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
