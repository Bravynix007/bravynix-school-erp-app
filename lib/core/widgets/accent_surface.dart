import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/press_scale.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:flutter/material.dart';

/// The accent fill of a card that stands out from the glass ones (the hero tile, the period that is on now): a little
/// deeper at the top left than at the bottom right, with the accent's own lift under it. With [onTap] it is one button
/// and presses in under the finger.
class AccentSurface extends StatelessWidget {
  const new({required this.child, required this.onTap, super.key});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.card);
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(scheme.primary, AppColors.ink, 0.2)!, scheme.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.35),
            blurRadius: 28,
            spreadRadius: -12,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? child
            : Semantics(
                button: true,
                child: RingInkWell(onTap: onTap, borderRadius: radius, ringColor: scheme.onPrimary, child: child),
              ),
      ),
    );
    return onTap == null ? surface : PressScale(child: surface);
  }
}
