import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/glass_back_button.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The bar at the top of module screens: clear over the page, with the soft glow ([TopGlow]) behind it and on down
/// under the first part of the page. An optional logo (or any leading widget), a small label over the title, and
/// actions such as the bell. With `onBack` it becomes the back-arrow variant. It is 64 px at the default text size and
/// grows with larger text instead of cutting the title, so it is a normal widget (put it at the top of a Column) and
/// not a fixed-height `Scaffold.appBar`. The home tabs use `GlassBar` instead.
class AppTopBar extends StatelessWidget {
  const new({
    required this.title,
    this.overline,
    this.leading,
    this.onBack,
    this.backTooltip,
    this.backIcon = Icons.arrow_back,
    this.actions = const [],
    super.key,
  }) : assert(onBack == null || backTooltip != null, 'The back button needs a tooltip: it is its spoken name');

  final String title;

  /// A small line above the title ("Good afternoon").
  final String? overline;

  /// A logo tile or similar, shown when there is no back button. It is assumed
  /// to be 40 px wide (a [_leadingWidth] with its gap); other widths make the
  /// "does the title fit beside it" decision a few pixels off.
  final Widget? leading;
  final VoidCallback? onBack;
  final String? backTooltip;

  /// The back button's icon: a cross for a screen that is closed rather than gone back from, such as a file viewer.
  final IconData backIcon;
  final List<Widget> actions;

  /// Dark clock and battery over the light page, with the page showing through the status bar. A screen with its own
  /// bar over the page (`GlassBar`) sets the same.
  static final SystemUiOverlayStyle statusBarStyle = SystemUiOverlayStyle.dark.copyWith(
    statusBarColor: Colors.transparent,
  );

  /// The least height of the bar, below the status bar.
  static const height = 64.0;

  /// The width assumed for [leading] (a 40 px logo tile and its gap).
  static const _leadingWidth = 52.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final lead = onBack != null ? GlassBackButton(onPressed: onBack!, tooltip: backTooltip!, icon: backIcon) : leading;
    final start = onBack != null ? AppSpacing.xxs : AppSpacing.screenMargin;
    const end = AppSpacing.xxs;
    final leadWidth = onBack != null
        ? AppSpacing.minTouchTarget + AppSpacing.xxs
        : (leading == null ? 0.0 : _leadingWidth);

    // AppBar normally sets the status bar style; this bar replaces it, so it does: dark icons over the light page.
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: statusBarStyle,
      child: Material(
        type: MaterialType.transparency,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // The glow of a module screen: behind the bar, and on down under what follows it in the column.
            const Positioned(top: 0, left: 0, right: 0, child: TopGlow()),
            SafeArea(
              bottom: false,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: height),
                child: Padding(
                  padding: EdgeInsetsDirectional.only(
                    start: start,
                    end: end,
                    top: AppSpacing.xs,
                    bottom: AppSpacing.xs,
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final overlineStyle = theme.textTheme.labelMedium?.copyWith(color: AppColors.inkSecondary);
                      final titleStyle = theme.textTheme.titleLarge;
                      // Beside the logo and actions only if the longest word fits there; else on a line of its own.
                      final beside = constraints.maxWidth - leadWidth - actions.length * AppSpacing.minTouchTarget;
                      final need = [
                        longestWordWidth(context, title, titleStyle),
                        if (overline != null) longestWordWidth(context, overline!, overlineStyle),
                      ].reduce((a, b) => a > b ? a : b);
                      final stacked = need > beside;
                      final room = stacked ? constraints.maxWidth : beside;
                      final text = Semantics(
                        header: true,
                        container: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (overline != null)
                              Text(
                                overline!,
                                style: overlineStyle,
                                textScaler: fitWordScaler(context, overline!, overlineStyle, room),
                              ),
                            Text(title, style: titleStyle, textScaler: fitWordScaler(context, title, titleStyle, room)),
                          ],
                        ),
                      );
                      if (stacked) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(children: [?lead, const Spacer(), ...actions]),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
                              child: text,
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          if (lead != null) ...[lead, SizedBox(width: onBack != null ? AppSpacing.xxs : AppSpacing.sm)],
                          Expanded(child: text),
                          ...actions,
                        ],
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
