import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The bar at the top of a screen whose content scrolls under it, below the status bar. [frosted] draws the glass
/// (what scrolls under it blurs, and there is a hairline at its foot); without it the bar is clear, so its row sits
/// straight on the page, and the glass fades in or out. At least [AppTopBar.height] tall, and taller with larger text.
/// It sets the status bar's icons dark, as `AppTopBar` does. A screen with a plain bar uses `AppTopBar`.
class GlassBar extends StatelessWidget {
  const new({required this.child, this.frosted = true, super.key});

  /// The row of the bar; it is given the bar's side margins.
  final Widget child;
  final bool frosted;

  @override
  Widget build(BuildContext context) {
    final duration = reduceMotion(context) ? Duration.zero : const Duration(milliseconds: 200);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTopBar.statusBarStyle,
      child: Stack(
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: AnimatedOpacity(
                duration: duration,
                opacity: frosted ? 1 : 0,
                child: const GlassBlur(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.divider)),
                    ),
                    child: SizedBox.expand(),
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTopBar.height),
              child: Padding(
                padding: const EdgeInsetsDirectional.only(start: AppSpacing.screenMargin, end: AppSpacing.xxs),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
