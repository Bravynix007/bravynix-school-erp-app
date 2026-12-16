import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/press_scale.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:flutter/material.dart';

/// A glass card with 28 px corners. With `onTap` the whole card is one button
/// and presses in under the finger.
class AppCard extends StatelessWidget {
  const new({required this.child, this.onTap, this.padding = const EdgeInsets.all(AppSpacing.md), super.key});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(padding: padding, child: child);
    if (onTap == null) return GlassSurface(child: content);
    return PressScale(
      child: GlassSurface(
        child: Semantics(
          button: true,
          child: RingInkWell(onTap: onTap, borderRadius: BorderRadius.circular(AppRadius.card), child: content),
        ),
      ),
    );
  }
}
