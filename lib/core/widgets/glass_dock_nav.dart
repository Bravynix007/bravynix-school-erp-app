import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_shadows.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';

/// One tab of [GlassDockNav]: an icon, or the signed-in person's own avatar.
class DockNavItem {
  /// A tab drawn as [icon], filled as [selectedIcon] while it is chosen.
  const new icon({required IconData this.icon, required this.label, this.selectedIcon}) : avatarName = null;

  /// A tab drawn as the avatar of [avatarName] (the person's initial), ringed in the accent while it is chosen.
  const new avatar({required String this.avatarName, required this.label}) : icon = null, selectedIcon = null;

  final IconData? icon;
  final IconData? selectedIcon;
  final String? avatarName;

  /// Shown under the tab and spoken for it.
  final String label;
}

/// The one action that rises from the middle of [GlassDockNav]: a round button in the accent, named under it. It is a
/// button, not a tab: it opens a screen over the tabs.
class DockAction {
  const new({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback onPressed;
}

/// The bottom navigation: a dock of frosted glass with two to five tabs, each an icon (or the person's avatar) over its
/// name, and the chosen one in the accent. An [action], when there is one, rises from the middle as the one big round
/// button. Content scrolling under the dock fades out above it. When a name cannot fit its column at a large text
/// size, the names go and the tabs keep their icons, named for screen readers and in a tooltip. Put it in
/// `Scaffold.bottomNavigationBar` with `extendBody`, so a list padded by `MediaQuery.paddingOf(context).bottom`
/// clears the dock, the rising button and the fade.
class GlassDockNav extends StatelessWidget {
  const new({required this.items, required this.currentIndex, required this.onSelected, this.action, super.key});

  final List<DockNavItem> items;
  final int currentIndex;
  final ValueChanged<int> onSelected;
  final DockAction? action;

  /// The box each tab's icon or avatar sits in.
  static const double iconBox = 40;

  /// The round action button, and the ring of glass light around it.
  static const double actionSize = 56;
  static const double _actionRim = 4;
  static const double _actionOuter = actionSize + 2 * _actionRim;

  /// How far the action rises above the dock: its bottom lines up with the tabs' icons.
  static const double actionRise = _actionOuter - iconBox - _padding;

  /// Room above the dock where content fades out.
  static const double fadeHeight = AppSpacing.xl;

  static const double _padding = AppSpacing.xs;
  static const double _gap = AppSpacing.xxs;

  @override
  Widget build(BuildContext context) {
    assert(items.length >= 2 && items.length <= 5, 'A dock has two to five tabs');
    assert(currentIndex >= 0 && currentIndex < items.length, 'currentIndex is outside the tabs');
    final theme = Theme.of(context);
    final localizations = MaterialLocalizations.of(context);
    final canvas = theme.scaffoldBackgroundColor;
    final action = this.action;
    final radius = BorderRadius.circular(AppRadius.card);
    // The action takes the middle column: the tabs split around it.
    final split = action == null ? items.length : items.length ~/ 2;

    return Stack(
      children: [
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [canvas.withValues(alpha: 0), canvas.withValues(alpha: 0.85), canvas],
                  stops: const [0, 0.55, 1],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, fadeHeight, AppSpacing.xxl, AppSpacing.sm),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final columns = items.length + (action == null ? 0 : 1);
                final column = (constraints.maxWidth - 2 * _padding) / columns;
                // Measured bold, as the chosen tab's and the action's names are drawn, so no tab's name comes and goes
                // as the choice moves.
                final style = theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w700);
                final names = [...items.map((item) => item.label), ?action?.label];
                // A name that cannot fit its column whole would break mid-word: then every tab keeps its icon only.
                final showLabels = names.every((name) => longestWordWidth(context, name, style) <= column);
                final tabs = [
                  for (var i = 0; i < items.length; i++)
                    Expanded(
                      child: _Tab(
                        item: items[i],
                        selected: i == currentIndex,
                        showLabel: showLabels,
                        // The web's role="tab" already announces the position; saying it twice is noise (as TabBar does).
                        hint: kIsWeb ? null : localizations.tabLabel(tabIndex: i + 1, tabCount: items.length),
                        onTap: () => onSelected(i),
                      ),
                    ),
                ];
                final dock = DecoratedBox(
                  decoration: BoxDecoration(borderRadius: radius, boxShadow: AppShadows.floatingNav),
                  child: GlassBlur(
                    borderRadius: radius,
                    child: Padding(
                      padding: const EdgeInsets.all(_padding),
                      child: Semantics(
                        role: SemanticsRole.tabBar,
                        container: true,
                        explicitChildNodes: true,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ...tabs.take(split),
                            // Holds the action's column open, as tall as its name, so a name that wraps grows the dock.
                            if (action != null)
                              Expanded(
                                child: SizedBox(
                                  height:
                                      iconBox +
                                      (showLabels
                                          ? _gap +
                                                measureTextHeight(
                                                  context,
                                                  action.label,
                                                  _ActionName.styleOf(context),
                                                  column,
                                                )
                                          : 0),
                                ),
                              ),
                            ...tabs.skip(split),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
                if (action == null) return dock;
                return Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: actionRise),
                      child: dock,
                    ),
                    // Over the dock's middle column, as tall as the dock and the rise: a tap on its rising part lands.
                    Positioned.fill(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: _padding),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Spacer(flex: split),
                            Expanded(
                              child: _Action(action: action, showLabel: showLabels),
                            ),
                            Spacer(flex: items.length - split),
                          ],
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}

class _Tab extends StatelessWidget {
  const new({required this.item, required this.selected, required this.showLabel, required this.onTap, this.hint});

  final DockNavItem item;
  final bool selected;
  final bool showLabel;
  final String? hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Accent ink that keeps 4.5:1 on the glass in every theme colour.
    final colour = selected ? scheme.onSecondaryContainer : AppColors.inkSecondary;
    final avatarName = item.avatarName;
    final mark = avatarName != null
        ? DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: selected ? colour : Colors.transparent, width: 2),
            ),
            child: Padding(
              padding: const EdgeInsets.all(2),
              // The initial stands in for an icon, so it keeps its size at a large text size, as icons do.
              child: MediaQuery.withNoTextScaling(
                child: ExcludeSemantics(
                  child: AppAvatar(name: avatarName, size: AvatarSize.small),
                ),
              ),
            ),
          )
        : Icon(selected ? (item.selectedIcon ?? item.icon) : item.icon, size: 24, color: colour);
    final radius = BorderRadius.circular(AppRadius.chip);

    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        selected: selected,
        inMutuallyExclusiveGroup: true,
        label: item.label,
        hint: hint,
        child: Tooltip(
          message: item.label,
          excludeFromSemantics: true,
          child: Material(
            type: MaterialType.transparency,
            child: RingInkWell(
              onTap: onTap,
              borderRadius: radius,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppSpacing.minTouchTarget),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox.square(
                      dimension: GlassDockNav.iconBox,
                      child: Center(
                        child: _Pop(selected: selected, child: mark),
                      ),
                    ),
                    if (showLabel) ...[
                      const SizedBox(height: GlassDockNav._gap),
                      ExcludeSemantics(
                        child: Text(
                          item.label,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: colour,
                            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: GlassDockNav._gap),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const new({required this.action, required this.showLabel});

  final DockAction action;
  final bool showLabel;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        MergeSemantics(
          child: Semantics(
            button: true,
            label: action.label,
            child: Tooltip(
              message: action.label,
              excludeFromSemantics: true,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: GlassTokens.of(context).highlight,
                  boxShadow: AppShadows.floatingNav,
                ),
                child: Padding(
                  padding: const EdgeInsets.all(GlassDockNav._actionRim),
                  child: Material(
                    color: scheme.primary,
                    shape: const CircleBorder(),
                    clipBehavior: Clip.antiAlias,
                    child: RingInkWell(
                      onTap: action.onPressed,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                      ringColor: scheme.onPrimary,
                      child: SizedBox.square(
                        dimension: GlassDockNav.actionSize,
                        child: Icon(action.icon, color: scheme.onPrimary),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        // A caption: the button above already carries the name.
        if (showLabel) ExcludeSemantics(child: _ActionName(action.label)),
      ],
    );
  }
}

/// The action's name under it, in the accent.
class _ActionName extends StatelessWidget {
  const new(this.label);

  final String label;

  static TextStyle? styleOf(BuildContext context) {
    final theme = Theme.of(context);
    return theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSecondaryContainer,
      fontWeight: FontWeight.w700,
    );
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: GlassDockNav._gap),
    child: Text(label, textAlign: TextAlign.center, style: styleOf(context)),
  );
}

/// The chosen tab's mark pops in with the spring as it is chosen: from 80% it runs a little past full size and settles.
/// Not when the dock is first drawn, and never for Reduce Motion.
class _Pop extends StatefulWidget {
  const new({required this.selected, required this.child});

  final bool selected;
  final Widget child;

  @override
  State<_Pop> createState() => _PopState();
}

class _PopState extends State<_Pop> with SingleTickerProviderStateMixin {
  static const _curve = SpringCurve();
  static const _from = 0.8;

  late final AnimationController _controller = AnimationController(vsync: this, duration: _curve.settle, value: 1);

  @override
  void didUpdateWidget(_Pop oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.selected && !oldWidget.selected && !reduceMotion(context)) _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) =>
        Transform.scale(scale: _from + (1 - _from) * _curve.transform(_controller.value), child: child),
    child: widget.child,
  );
}
