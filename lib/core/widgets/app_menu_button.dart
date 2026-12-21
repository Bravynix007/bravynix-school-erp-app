import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// One choice of an [AppMenuButton]: an icon, a label and what it does.
class AppMenuItem {
  const new({required this.icon, required this.label, required this.onSelected, this.itemKey});

  final IconData icon;
  final String label;
  final VoidCallback onSelected;

  /// The key of the choice in the open menu, for tests.
  final Key? itemKey;
}

/// The "more" button of a screen: a round button (48 px) that opens a short menu of actions that do not earn a place of
/// their own on it (Promote a class, Import). The tooltip is required: it is the spoken name. Choices are one line each
/// and wrap at a large text size instead of being cut.
class AppMenuButton extends StatelessWidget {
  const new({required this.tooltip, required this.items, this.icon = Icons.more_vert, super.key})
    : assert(items.length > 0, 'A menu with nothing in it should not be shown');

  final String tooltip;
  final List<AppMenuItem> items;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<AppMenuItem>(
      tooltip: tooltip,
      icon: Icon(icon),
      iconSize: 24,
      style: IconButton.styleFrom(minimumSize: const Size.square(AppSpacing.minTouchTarget)),
      color: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.field),
        side: const BorderSide(color: AppColors.border),
      ),
      onSelected: (item) => item.onSelected(),
      itemBuilder: (context) => [
        for (final item in items)
          PopupMenuItem<AppMenuItem>(
            key: item.itemKey,
            value: item,
            child: Row(
              children: [
                Icon(item.icon, size: 20, color: AppColors.inkSecondary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: Text(item.label, style: Theme.of(context).textTheme.bodyLarge)),
              ],
            ),
          ),
      ],
    );
  }
}
