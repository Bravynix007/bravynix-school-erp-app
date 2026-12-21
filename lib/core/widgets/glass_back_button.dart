import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// The round back (or close) button at the top of a screen: a white disc over the page, with a hairline. The tooltip is
/// required: it is the spoken name. With no [onPressed] it is shut (dimmed, no tap), as while a request is on its way.
class GlassBackButton extends StatelessWidget {
  const new({required this.onPressed, required this.tooltip, this.icon = Icons.arrow_back, super.key});

  final VoidCallback? onPressed;
  final String tooltip;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const ShapeDecoration(
        shape: CircleBorder(side: BorderSide(color: AppColors.border)),
        color: AppColors.surface,
      ),
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        icon: Icon(icon),
        style: IconButton.styleFrom(minimumSize: const Size.square(AppSpacing.minTouchTarget)),
      ),
    );
  }
}
