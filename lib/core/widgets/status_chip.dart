import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// What a status means: a colour on a wash of it. The chip always says the status in words, so the meaning never rests
/// on colour alone.
enum StatusTone {
  success(AppColors.success, AppColors.successBg),
  warning(AppColors.warning, AppColors.warningBg),
  error(AppColors.error, AppColors.errorBg),
  info(AppColors.info, AppColors.infoBg),
  neutral(AppColors.inkSecondary, AppColors.sunken);

  new(this.foreground, this.background);

  final Color foreground;
  final Color background;
}

/// A small pill that states a status: a dot of the status colour and the word (Paid, Overdue, Present).
class StatusChip extends StatelessWidget {
  const new({required this.label, this.tone = StatusTone.neutral, super.key});

  final String label;
  final StatusTone tone;

  static const _dot = 6.0;
  static const double _sidePadding = AppSpacing.sm;
  static const double _dotGap = AppSpacing.xs;

  /// The width the chip takes with [label] at the phone's text size, for a layout that puts it beside words only
  /// where there is room for both.
  static double widthOf(BuildContext context, String label) =>
      2 * _sidePadding + _dot + _dotGap + measureText(context, label, Theme.of(context).textTheme.labelMedium);

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(color: tone.background, borderRadius: BorderRadius.circular(AppRadius.full)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: _sidePadding, vertical: AppSpacing.xxs),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(color: tone.foreground, shape: BoxShape.circle),
              child: const SizedBox.square(dimension: _dot),
            ),
            const SizedBox(width: _dotGap),
            // A label is one or two words: on a narrow phone at a large text size it shrinks to fit rather than
            // breaking a word across lines.
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerStart,
                child: Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: tone.foreground)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
