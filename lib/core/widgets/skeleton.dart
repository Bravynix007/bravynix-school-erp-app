import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// A grey placeholder block with a band of light that sweeps across it while data loads (a shimmer). With the phone's
/// "remove animations" setting on it stays plain grey. The grey is [AppColors.border], which shows on every accent's
/// page and on white cards; [AppColors.sunken] is all but the colour of the page. With no [width] it fills the width it
/// is offered, so one without a width cannot go straight into a row.
class SkeletonBox extends StatefulWidget {
  const new({this.width, this.height = 16, this.radius = AppRadius.sm, super.key});

  final double? width;
  final double height;
  final double radius;

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

class _SkeletonBoxState extends State<SkeletonBox> with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  /// The person turned "reduce motion" on or off while the screen is open.
  @override
  void didChangeAccessibilityFeatures() => _syncMotion();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  void _syncMotion() {
    if (reduceMotion(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: const [AppColors.border, AppColors.surface, AppColors.border],
            stops: const [0.25, 0.5, 0.75],
            transform: _Sweep(_controller.value),
          ),
          borderRadius: BorderRadius.circular(widget.radius),
        ),
        child: SizedBox(width: widget.width ?? double.infinity, height: widget.height),
      ),
    );
  }
}

/// Moves a gradient from one width before its box to one width past it, as [progress] goes from 0 to 1. At both ends
/// the band of light is off the box, which leaves it plain grey.
class _Sweep extends GradientTransform {
  const new(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.translationValues(bounds.width * (2 * progress - 1), 0, 0);
}

/// Placeholder cards for a screen of cards, one per entry of [heights], while it loads. It fills a scrolling area
/// and does not scroll itself.
class SkeletonCards extends StatelessWidget {
  const new({required this.semanticLabel, required this.heights, super.key});

  /// Spoken once for the whole screen, e.g. "Loading".
  final String semanticLabel;
  final List<double> heights;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: semanticLabel,
      liveRegion: true,
      child: ExcludeSemantics(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final (index, height) in heights.indexed) ...[
              if (index > 0) const SizedBox(height: AppSpacing.sm),
              SkeletonBox(height: height, radius: AppRadius.card),
            ],
          ],
        ),
      ),
    );
  }
}
