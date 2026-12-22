import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:flutter/material.dart';

/// Opens a modal sheet of frosted glass with a drag handle, a title and a scrolling body. It
/// rises above the keyboard and never taller than the screen, so a form in it
/// stays reachable at large text sizes. [enableDrag] (default: as [isDismissible]) is false for a sheet that must not be
/// swiped away, such as one whose change is on its way; its drag handle is left out then.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool? enableDrag,
}) {
  final draggable = enableDrag ?? isDismissible;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Above the tabs' navigation bar, which would otherwise cover the sheet and stay live under it.
    useRootNavigator: true,
    isDismissible: isDismissible,
    enableDrag: draggable,
    backgroundColor: Colors.transparent,
    elevation: 0,
    builder: (sheetContext) => PopScope(
      canPop: isDismissible,
      child: GlassBlur(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(AppRadius.sheet)),
        child: Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(sheetContext).bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (draggable) const _DragHandle(),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  AppSpacing.screenMargin,
                  draggable ? 0 : AppSpacing.md,
                  AppSpacing.screenMargin,
                  0,
                ),
                child: Semantics(
                  header: true,
                  child: Text(title, style: Theme.of(sheetContext).textTheme.headlineSmall),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Flexible(
                child: SingleChildScrollView(
                  // Clear of the home indicator or gesture bar; the keyboard, when
                  // open, already lifts the sheet above it.
                  padding: EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    0,
                    AppSpacing.screenMargin,
                    AppSpacing.screenMargin +
                        (MediaQuery.viewInsetsOf(sheetContext).bottom > 0
                            ? 0
                            : MediaQuery.paddingOf(sheetContext).bottom),
                  ),
                  child: builder(sheetContext),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

/// The bar at the top of a sheet that can be dragged. For a screen reader it is the way to close the sheet.
class _DragHandle extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      button: true,
      label: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      onTap: () => Navigator.of(context).maybePop(),
      child: SizedBox(
        height: AppSpacing.minTouchTarget,
        child: Center(
          child: DecoratedBox(
            decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(AppRadius.full)),
            child: const SizedBox(width: 36, height: 4),
          ),
        ),
      ),
    );
  }
}
