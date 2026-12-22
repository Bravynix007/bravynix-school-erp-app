import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// One share of a [SplitBar].
class SplitSegment {
  const new({required this.value, required this.color});

  /// The count; a segment of 0 is not drawn.
  final int value;
  final Color color;
}

/// A bar cut into shares of a whole: new, visited and the other enquiries. The words come beside it ("5 new · 4 visited"),
/// so the colours are never the only cue; [semanticLabel] is those words. With nothing to share the bar is the empty
/// track.
class SplitBar extends StatelessWidget {
  const new({required this.segments, required this.semanticLabel, this.height = 8, super.key});

  final List<SplitSegment> segments;
  final String semanticLabel;
  final double height;

  static const _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    final shown = [
      for (final segment in segments)
        if (segment.value > 0) segment,
    ];
    return Semantics(
      container: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.full),
          child: SizedBox(
            width: double.infinity,
            height: height,
            child: shown.isEmpty
                ? const ColoredBox(color: AppColors.sunken)
                : Row(
                    // Stretched: a segment has no child, so it would otherwise be 0 tall and draw nothing.
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final (i, segment) in shown.indexed) ...[
                        if (i > 0) const SizedBox(width: _gap),
                        Expanded(
                          flex: segment.value,
                          child: ColoredBox(color: segment.color),
                        ),
                      ],
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
