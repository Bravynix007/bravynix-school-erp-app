import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// One full-width primary button, or a secondary ("Cancel") beside the primary, as wide as each other. When the two
/// labels do not fit side by side at the current text size they stack, primary on top. The one pair of buttons of the
/// bottom bar of a form and of a confirm dialog; [primaryVariant] is danger for a delete.
class ButtonPair extends StatelessWidget {
  const new({
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.primaryLoading = false,
    this.primaryVariant = AppButtonVariant.primary,
    this.secondaryLabel,
    this.onSecondary,
    this.width,
    super.key,
  }) : assert(
         (secondaryLabel == null) == (onSecondary == null),
         'Give both secondaryLabel and onSecondary, or neither',
       );

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final IconData? primaryIcon;
  final bool primaryLoading;
  final AppButtonVariant primaryVariant;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// The width the pair has, when its parent knows it and cannot take a layout by room (a dialog asks its content
  /// for intrinsic sizes, which a [LayoutBuilder] cannot answer); otherwise the room it is given.
  final double? width;

  /// The gap between the two buttons.
  static const double _gap = AppSpacing.sm;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.labelLarge;
    Widget laidOut(BuildContext context, double maxWidth) {
      {
        // Padding on each side of a button label, and room for an icon.
        const chrome = 2 * AppSpacing.md;
        const iconRoom = 28.0;
        final iconWidth = primaryIcon == null ? 0.0 : iconRoom;
        AppButton primary(double room) => AppButton(
          label: primaryLabel,
          icon: primaryIcon,
          loading: primaryLoading,
          variant: primaryVariant,
          onPressed: onPrimary,
          labelRoom: room - chrome - iconWidth,
        );
        AppButton secondary(double room) => AppButton(
          label: secondaryLabel!,
          variant: AppButtonVariant.secondary,
          onPressed: onSecondary,
          labelRoom: room - chrome,
        );
        if (secondaryLabel == null) return primary(maxWidth);
        final primaryNeed = measureText(context, primaryLabel, style) + chrome + iconWidth;
        final secondaryNeed = measureText(context, secondaryLabel!, style) + chrome;
        final half = (maxWidth - _gap) / 2;
        final sideBySide = primaryNeed <= half && secondaryNeed <= half;
        return sideBySide
            ? Row(
                children: [
                  Expanded(child: secondary(half)),
                  const SizedBox(width: _gap),
                  Expanded(child: primary(half)),
                ],
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  primary(maxWidth),
                  const SizedBox(height: _gap),
                  secondary(maxWidth),
                ],
              );
      }
    }

    final fixed = width;
    return fixed == null
        ? LayoutBuilder(builder: (context, constraints) => laidOut(context, constraints.maxWidth))
        : laidOut(context, fixed);
  }
}
