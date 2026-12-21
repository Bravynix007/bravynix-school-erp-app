import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:flutter/material.dart';

/// The bell in the top bar, with an unread badge ("9+" above nine, hidden at
/// zero). The tooltip is the spoken name; `unreadLabel` ("3 unread") is added
/// to it when there is something unread, so the badge is not colour or number
/// only. Both come from the screen, which knows the language. The badge pops (swells to 130% and settles, 240 ms) when
/// the count goes up from one that was read, not when the bell is first drawn or the first answer comes ([count] null: not
/// read yet), and never under Reduce motion.
class NotificationBell extends StatefulWidget {
  const new({
    required this.tooltip,
    required this.onPressed,
    this.count = 0,
    this.unreadLabel,
    super.key,
  });

  final String tooltip;
  final VoidCallback? onPressed;

  /// How many are unread; null while that has not been read yet, which shows no badge and is no count to pop from.
  final int? count;
  final String? unreadLabel;

  @override
  State<NotificationBell> createState() => _NotificationBellState();
}

class _NotificationBellState extends State<NotificationBell> with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));

  /// 1, up to 130% in the first 40% of the time, and back to 1.
  late final Animation<double> _scale = TweenSequence<double>([
    TweenSequenceItem(tween: Tween<double>(begin: 1, end: 1.3).chain(CurveTween(curve: Curves.easeOut)), weight: 40),
    TweenSequenceItem(tween: Tween<double>(begin: 1.3, end: 1).chain(CurveTween(curve: Curves.easeInOut)), weight: 60),
  ]).animate(_pop);

  @override
  void didUpdateWidget(NotificationBell old) {
    super.didUpdateWidget(old);
    final before = old.count;
    final now = widget.count;
    if (before != null && now != null && now > before && !reduceMotion(context)) _pop.forward(from: 0);
  }

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = widget.count ?? 0;
    final spoken = count > 0 && widget.unreadLabel != null
        ? '${widget.tooltip}, ${widget.unreadLabel}'
        : widget.tooltip;
    final badge = count > 9 ? '9+' : '$count';
    // The IconButton carries the spoken name, so it stays focusable and focused for a screen reader.
    final bell = IconButton(
      onPressed: widget.onPressed,
      icon: Semantics(
        label: spoken,
        child: const Icon(Icons.notifications_none),
      ),
      style: IconButton.styleFrom(minimumSize: const Size.square(AppSpacing.minTouchTarget)),
    );
    return Tooltip(
      message: widget.tooltip,
      excludeFromSemantics: true,
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.center,
        children: [
          bell,
          if (count > 0)
            PositionedDirectional(
              top: AppSpacing.xxs,
              end: AppSpacing.xxs,
              child: ExcludeSemantics(
                child: IgnorePointer(
                  child: ScaleTransition(
                    key: const Key('notificationBell.badge'),
                    scale: _scale,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 18, minHeight: 18),
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        border: Border.all(color: AppColors.surface, width: 1.5),
                      ),
                      child: Text(
                        badge,
                        // The count is spoken too, so the badge does not need to grow past the bell.
                        textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.5),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: Colors.white,
                          textBaseline: TextBaseline.alphabetic,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
