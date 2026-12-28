import 'dart:math' as math;

import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// One bar of [DayBars].
class DayBar {
  const new({required this.label, required this.reading, required this.spoken, this.fraction});

  /// The mark under the bar ("W").
  final String label;

  /// What the bubble over the chosen bar says ("Wed · 96%").
  final String reading;

  /// What a screen reader says for the bar ("Wednesday, 96%").
  final String spoken;

  /// How full the bar is, 0 to 1; null for a day with nothing to show, which is a short stub.
  final double? fraction;
}

/// A row of bars, one a day, with the day's mark under each. One bar is chosen (the last, today, to begin with) and
/// drawn in a deeper accent and a little wider, the rest in a lighter one; tapping a bar chooses it and shows its [DayBar.reading] in a bubble
/// over it. Every bar is a button for a screen reader, which hears [DayBar.spoken]; the bubble is for the eye.
class DayBars extends StatefulWidget {
  const new({required this.bars, this.height = 72, super.key});

  final List<DayBar> bars;

  /// The height of the tallest bar.
  final double height;

  /// The least width a bar's column may have: the smallest touch target the guidelines allow (WCAG 2.5.8), as the
  /// columns touch each other and so leave no spacing to make up for less.
  static const double minBarWidth = 24;

  /// The bars not chosen: the accent over the card, far enough from it to be seen (3:1) on every accent.
  static Color restColor(ColorScheme scheme) => Color.lerp(AppColors.surface, scheme.primary, 0.8)!;

  /// The chosen bar: the accent a little deeper, so it stands out from the rest even where they are strong.
  static Color chosenColor(ColorScheme scheme) => Color.lerp(scheme.primary, AppColors.ink, 0.25)!;

  @override
  State<DayBars> createState() => _DayBarsState();
}

class _DayBarsState extends State<DayBars> {
  late int _chosen = widget.bars.length - 1;

  @override
  void initState() {
    super.initState();
    assert(widget.bars.isNotEmpty, 'There is a bar to show');
  }

  static const _stub = 6.0;

  /// Each bar rises in 260 ms, the next one 40 ms after it, when the bars first show and when a bar's height changes.
  static const _riseTime = 260;
  static const _stagger = 40;
  static const double _bubbleGap = AppSpacing.xxs;
  static const double _bubblePadding = AppSpacing.xs;

  @override
  void didUpdateWidget(DayBars old) {
    super.didUpdateWidget(old);
    if (old.bars.length != widget.bars.length) _chosen = widget.bars.length - 1;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final count = widget.bars.length;
    final still = reduceMotion(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 200);
    final reading = widget.bars[_chosen].reading;
    final readingStyle = theme.textTheme.labelMedium?.copyWith(color: AppColors.surface);
    final bubble = DecoratedBox(
      decoration: BoxDecoration(color: AppColors.ink, borderRadius: BorderRadius.circular(AppRadius.sm)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _bubblePadding, vertical: AppSpacing.xxs),
        child: Text(reading, key: const Key('dayBars.reading'), style: readingStyle, textAlign: TextAlign.center),
      ),
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // The bubble stays over its bar, and inside the chart however wide it is.
        ExcludeSemantics(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final room = constraints.maxWidth;
              final width = math.min(room, measureText(context, reading, readingStyle) + 2 * _bubblePadding);
              // Centred over its bar, or against the edge of the chart where it would stick out.
              final left = (room * (_chosen + 0.5) / count - width / 2).clamp(0, room - width).toDouble();
              return AnimatedAlign(
                duration: duration,
                alignment: Alignment(room > width ? 2 * left / (room - width) - 1 : 0, 0),
                child: bubble,
              );
            },
          ),
        ),
        const SizedBox(height: _bubbleGap),
        SizedBox(
          height: widget.height,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final (i, bar) in widget.bars.indexed)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == _chosen,
                    label: bar.spoken,
                    onTap: () => setState(() => _chosen = i),
                    child: ExcludeSemantics(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => setState(() => _chosen = i),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: TweenAnimationBuilder<double>(
                            tween: Tween(
                              begin: 0,
                              end: bar.fraction == null ? _stub : _stub + (widget.height - _stub) * bar.fraction!,
                            ),
                            duration: still ? Duration.zero : Duration(milliseconds: _riseTime + _stagger * i),
                            curve: Interval(_stagger * i / (_riseTime + _stagger * i), 1, curve: Curves.easeOutCubic),
                            builder: (context, height, child) => SizedBox(height: height, child: child),
                            child: AnimatedContainer(
                              duration: duration,
                              width: i == _chosen ? 16 : 12,
                              decoration: BoxDecoration(
                                color: i == _chosen ? DayBars.chosenColor(scheme) : DayBars.restColor(scheme),
                                borderRadius: BorderRadius.circular(AppRadius.full),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxs),
        ExcludeSemantics(
          child: Row(
            children: [
              for (final bar in widget.bars)
                Expanded(
                  // One letter, which shrinks to its column before it breaks: an Indian script's is two marks wide.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(bar.label, style: theme.textTheme.labelMedium),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
