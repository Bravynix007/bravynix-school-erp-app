import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// Two to four exclusive options side by side (Day / Week / Month): a grey track with a white pill under the chosen
/// option, which slides to a new choice unless Reduce Motion is on. The chosen label is in the accent and bold, and
/// screen readers hear it as selected, so the choice never rests on colour alone. The labels are measured as drawn: if
/// the words do not fit side by side at the current text size, the options become chips instead of breaking words in
/// half: wrapping onto more lines, or, when [scrollable], in one row that scrolls sideways.
class AppSegmentedControl<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.labelOf,
    required this.selected,
    required this.onChanged,
    this.scrollable = false,
    super.key,
  });

  final List<T> options;
  final String Function(T option) labelOf;
  final T selected;
  final ValueChanged<T> onChanged;

  /// Where the words do not fit side by side, keep the options in one row that scrolls sideways.
  final bool scrollable;

  /// Side padding of a segment, with a little to spare.
  static const _padding = 28.0;

  /// The track around the pill.
  static const _inset = 4.0;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    final widest = options.fold<double>(0, (widest, option) {
      final width = longestWordWidth(context, labelOf(option), style?.copyWith(fontWeight: FontWeight.w700));
      return width > widest ? width : widest;
    });
    return LayoutBuilder(
      builder: (context, constraints) {
        if (options.length * (widest + _padding) + 2 * _inset > constraints.maxWidth) {
          return ChoiceChipGroup<T>(
            options: options,
            labelOf: labelOf,
            selected: selected,
            onSelected: onChanged,
            scrollable: scrollable,
          );
        }
        final scheme = Theme.of(context).colorScheme;
        final duration = reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 200);
        final index = options.indexOf(selected);
        final shape = BorderRadius.circular(AppRadius.full);
        // Only as tall as its segments, even where the page gives it the whole height.
        return Align(
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.sunken, borderRadius: shape),
            child: Padding(
              padding: const EdgeInsets.all(_inset),
              child: Stack(
                children: [
                  // No pill while the value is none of the options.
                  if (index >= 0)
                    Positioned.fill(
                      child: AnimatedAlign(
                        duration: duration,
                        curve: Curves.easeOutCubic,
                        alignment: AlignmentDirectional(
                          options.length < 2 ? 0 : -1 + 2 * index / (options.length - 1),
                          0,
                        ),
                        child: FractionallySizedBox(
                          widthFactor: 1 / options.length,
                          heightFactor: 1,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: shape,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.ink.withValues(alpha: 0.12),
                                  blurRadius: 6,
                                  offset: const Offset(0, 1),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  Row(
                    children: [
                      for (final option in options)
                        Expanded(
                          child: MergeSemantics(
                            child: Semantics(
                              button: true,
                              selected: option == selected,
                              inMutuallyExclusiveGroup: true,
                              child: RingInkWell(
                                onTap: () => onChanged(option),
                                borderRadius: shape,
                                child: ConstrainedBox(
                                  constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                                  child: Center(
                                    heightFactor: 1,
                                    child: Text(
                                      labelOf(option),
                                      textAlign: TextAlign.center,
                                      style: style?.copyWith(
                                        color: option == selected ? scheme.onPrimaryContainer : AppColors.inkSecondary,
                                        fontWeight: option == selected ? FontWeight.w700 : null,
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
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
