import 'dart:math' as math;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/button_pair.dart';
import 'package:flutter/material.dart';

const double _inset = AppSpacing.screenMargin;
const double _contentPadding = 24;
const double _maxWidth = 360;

/// Asks the user to confirm. Resolves to true on confirm, false on cancel and
/// null when dismissed. `destructive` makes the confirm button red, for
/// deletes, blocks and anything that cannot be undone. An `icon` is drawn in a
/// tinted circle above the title. The title and the message are centred, and
/// Cancel and the confirm button are a [ButtonPair] under them (side by side,
/// stacked when the labels do not fit). The body scrolls, so a long translated
/// message or large text is never clipped.
Future<bool?> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required String cancelLabel,
  bool destructive = false,
  IconData? icon,
}) {
  return showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final width = math.min(_maxWidth, MediaQuery.sizeOf(dialogContext).width - 2 * _inset - 2 * _contentPadding);
      return AlertDialog(
        scrollable: true,
        icon: icon == null ? null : _DialogIcon(icon: icon, destructive: destructive),
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
        title: Text(
          title,
          textAlign: TextAlign.center,
          style: Theme.of(dialogContext).textTheme.headlineSmall,
        ),
        insetPadding: const EdgeInsets.symmetric(horizontal: _inset, vertical: AppSpacing.lg),
        // A fixed width: a dialog asks its content how wide it would like to be, which a layout by the room it has
        // (the pair of buttons) cannot say.
        content: SizedBox(
          width: width,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(message, textAlign: TextAlign.center, style: Theme.of(dialogContext).textTheme.bodyMedium),
              const SizedBox(height: AppSpacing.md),
              ButtonPair(
                primaryLabel: confirmLabel,
                onPrimary: () => Navigator.of(dialogContext).pop(true),
                primaryVariant: destructive ? AppButtonVariant.danger : AppButtonVariant.primary,
                secondaryLabel: cancelLabel,
                onSecondary: () => Navigator.of(dialogContext).pop(false),
                width: width,
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _DialogIcon extends StatelessWidget {
  const new({required this.icon, required this.destructive});

  final IconData icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: Center(
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: destructive ? AppColors.errorBg : scheme.primaryContainer,
          ),
          child: SizedBox.square(
            dimension: 64,
            child: Icon(icon, size: 28, color: destructive ? AppColors.error : scheme.onPrimaryContainer),
          ),
        ),
      ),
    );
  }
}
