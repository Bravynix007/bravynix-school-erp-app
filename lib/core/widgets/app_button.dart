import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/theme/soft_look.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum AppButtonVariant { primary, secondary, tonal, text, danger }

enum AppButtonSize {
  large(AppSizes.buttonLarge),
  medium(AppSizes.buttonMedium),
  small(AppSizes.buttonSmall);

  new(this.height);

  final double height;
}

/// The one button. Variants follow the designs: primary (accent fill),
/// secondary (white on the card), tonal (accent wash), text, and danger (red fill).
/// All but text have the soft look ([SoftLook]): primary, danger and secondary
/// rise out of the page and press in while held; tonal is set into it.
/// Large buttons fill the width; medium and small hug their label. While
/// `loading` the label is replaced by a spinner and taps do nothing, so a
/// double tap cannot send twice. The hit area stays at least 48 px.
class AppButton extends StatelessWidget {
  const new({
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.large,
    this.icon,
    this.iconAlignment = IconAlignment.start,
    this.loading = false,
    this.expand,
    this.labelRoom,
    this.fitLabel = false,
    this.autofocus = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconAlignment iconAlignment;
  final bool loading;

  /// Fill the available width. Defaults to true for large buttons only.
  final bool? expand;

  /// The width the label has, when the caller knows it (a bar that lays two
  /// buttons out). A word wider than that is drawn smaller instead of being
  /// broken in half, as a last resort at the largest text sizes.
  final double? labelRoom;

  /// The same for a button whose caller does not know its room: the button finds it with a [LayoutBuilder], so it
  /// cannot sit where a parent asks for intrinsic sizes.
  final bool fitLabel;

  final bool autofocus;

  static const _iconSize = 20.0;

  @override
  Widget build(BuildContext context) {
    if (!fitLabel) return _button(context, labelRoom);
    return LayoutBuilder(
      builder: (context, constraints) {
        final iconRoom = icon == null ? 0.0 : _iconSize + AppSpacing.xs;
        return _button(context, constraints.maxWidth - 2 * _sidePadding - iconRoom);
      },
    );
  }

  double get _sidePadding => size == AppButtonSize.small ? AppSpacing.sm : AppSpacing.md;

  Widget _button(BuildContext context, double? room) {
    final fill = expand ?? size == AppButtonSize.large;
    final minimumSize = fill ? Size.fromHeight(size.height) : Size(AppSpacing.minTouchTarget, size.height);
    final textStyle = size == AppButtonSize.small
        ? Theme.of(context).textTheme.labelMedium
        : Theme.of(context).textTheme.labelLarge;
    final padding = EdgeInsets.symmetric(horizontal: _sidePadding);
    // While loading a live button stays enabled (so it keeps its colour) but
    // does nothing; a button that was disabled stays disabled.
    final callback = loading && onPressed != null ? () {} : onPressed;
    final child = loading
        ? Semantics(label: label, excludeSemantics: true, child: const _Spinner())
        : _Label(label: label, icon: icon, iconAlignment: iconAlignment, fill: fill, style: textStyle, room: room);

    final looks = SoftButtonLooks.of(context);
    // The soft fill is drawn behind the label, so the button's own fill is clear unless it is disabled; a disabled
    // button is flat.
    ButtonStyle soft(SoftLook look, {Color? disabledFill}) => ButtonStyle(
      backgroundColor: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.disabled) ? disabledFill : Colors.transparent,
      ),
      elevation: const WidgetStatePropertyAll(0),
      overlayColor: look.overlay == null ? null : WidgetStatePropertyAll(look.overlay),
      backgroundBuilder: (context, states, child) => states.contains(WidgetState.disabled)
          ? child!
          : _SoftFill(
              look: look,
              pressed: states.contains(WidgetState.pressed),
              focused: states.contains(WidgetState.focused),
              child: child!,
            ),
    );
    final base = switch (variant) {
      AppButtonVariant.text => TextButton.styleFrom(minimumSize: minimumSize, textStyle: textStyle, padding: padding),
      _ => ButtonStyle(
        minimumSize: WidgetStatePropertyAll(minimumSize),
        textStyle: WidgetStatePropertyAll(textStyle),
        padding: WidgetStatePropertyAll(padding),
      ),
    };

    return switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: callback,
        autofocus: autofocus,
        style: base.merge(soft(looks.primary)),
        child: child,
      ),
      AppButtonVariant.danger => FilledButton(
        onPressed: callback,
        autofocus: autofocus,
        style: base
            .merge(soft(looks.danger, disabledFill: AppColors.sunken))
            .merge(
              FilledButton.styleFrom(
                foregroundColor: Colors.white,
                disabledForegroundColor: AppColors.disabled,
              ),
            ),
        child: child,
      ),
      AppButtonVariant.tonal => FilledButton.tonal(
        onPressed: callback,
        autofocus: autofocus,
        // The washed-accent disabled look is the primary's; a disabled tonal button is sunken.
        style: base
            .merge(soft(looks.tonal, disabledFill: AppColors.sunken))
            .merge(FilledButton.styleFrom(disabledForegroundColor: AppColors.disabled)),
        child: child,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: callback,
        autofocus: autofocus,
        clipBehavior: Clip.none,
        style: base.merge(soft(looks.secondary)),
        child: child,
      ),
      AppButtonVariant.text => TextButton(onPressed: callback, autofocus: autofocus, style: base, child: child),
    };
  }
}

/// The soft fill behind an enabled button's label: [SoftLook.rest] with its two shadows, and [SoftLook.pressed] with
/// the shadow inside the edge while a finger is on it. The gradient is ink on the button's [Material], so the ripple
/// of a tap shows over it; ink is clipped to the button's box, so the shadows are painted outside the shape by
/// [_SoftEdgePainter] instead. The focus ring is drawn on top, as the button's own side would be under the fill. It
/// takes the button's corners, which the theme sets.
class _SoftFill extends StatelessWidget {
  const new({required this.look, required this.pressed, required this.focused, required this.child});

  final SoftLook look;
  final bool pressed;
  final bool focused;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppRadius.card);
    return TweenAnimationBuilder<double>(
      tween: Tween(end: pressed ? 1 : 0),
      duration: reduceMotion(context) ? Duration.zero : Duration(milliseconds: pressed ? 90 : 200),
      curve: Curves.easeOut,
      builder: (context, t, child) => Ink(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: switch (t) {
            0 => look.rest,
            1 => look.pressed,
            _ => Gradient.lerp(look.rest, look.pressed, t),
          },
        ),
        child: CustomPaint(
          painter: _SoftEdgePainter(
            radius: radius,
            // The shadows fade as the button goes in (BoxShadow.lerp would shrink them but keep their colour).
            raised: [
              for (final shadow in look.raised)
                if (t < 1) shadow.copyWith(color: shadow.color.withValues(alpha: shadow.color.a * (1 - t))),
            ],
            inset: SoftInset.lerp(look.restIn, look.pressedIn, t),
          ),
          child: child,
        ),
      ),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: focused ? const Border.fromBorderSide(AppTheme.focusSide) : null,
        ),
        child: child,
      ),
    );
  }
}

/// Draws the edges of a soft button of rounded rectangle shape: the [raised] shadows outside it only, so they never
/// cover the fill or the ripple, and the [inset] inside it, each shadow being the blurred ring around the shape moved
/// in from its side.
class _SoftEdgePainter extends CustomPainter {
  const new({required this.radius, required this.raised, this.inset});

  final BorderRadius radius;
  final List<BoxShadow> raised;
  final SoftInset? inset;

  @override
  void paint(Canvas canvas, Size size) {
    final shape = radius.toRRect(Offset.zero & size);
    if (raised.isNotEmpty) {
      final reach = raised.fold<double>(0, (most, shadow) => most + shadow.blurRadius + shadow.offset.distance);
      canvas
        ..save()
        ..clipPath(
          Path()
            ..fillType = PathFillType.evenOdd
            ..addRect(shape.outerRect.inflate(reach))
            ..addRRect(shape),
        );
      for (final shadow in raised) {
        canvas.drawRRect(shape.shift(shadow.offset).inflate(shadow.spreadRadius), shadow.toPaint());
      }
      canvas.restore();
    }
    final inset = this.inset;
    if (inset == null) return;
    canvas
      ..save()
      ..clipRRect(shape);
    void ring(Color color, Offset shift) {
      final path = Path()
        ..fillType = PathFillType.evenOdd
        ..addRect(shape.outerRect.inflate(inset.depth * 4))
        ..addRRect(shape.shift(shift));
      canvas.drawPath(
        path,
        Paint()
          ..color = color
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, inset.depth),
      );
    }

    ring(inset.dark, Offset(inset.depth, inset.depth));
    ring(inset.light, Offset(-inset.depth, -inset.depth));
    canvas.restore();
  }

  @override
  bool shouldRepaint(_SoftEdgePainter old) =>
      old.radius != radius || !listEquals(old.raised, raised) || old.inset != inset;
}

class _Label extends StatelessWidget {
  const new({
    required this.label,
    required this.style,
    required this.iconAlignment,
    required this.fill,
    this.icon,
    this.room,
  });

  final String label;
  final TextStyle? style;
  final IconData? icon;
  final IconAlignment iconAlignment;
  final bool fill;
  final double? room;

  @override
  Widget build(BuildContext context) {
    final trailing = icon != null && iconAlignment == IconAlignment.end;
    final text = Text(
      label,
      textAlign: trailing ? TextAlign.start : TextAlign.center,
      textScaler: room == null ? null : fitWordScaler(context, label, style, room!),
    );
    if (icon == null) return text;
    final spread = fill && trailing;
    final glyph = Padding(
      padding: trailing
          ? const EdgeInsetsDirectional.only(start: AppSpacing.xs)
          : const EdgeInsetsDirectional.only(end: AppSpacing.xs),
      child: Icon(icon, size: AppButton._iconSize),
    );
    return Row(
      mainAxisSize: spread ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: spread ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
      children: [
        if (!trailing) glyph,
        Flexible(child: text),
        if (trailing) glyph,
      ],
    );
  }
}

class _Spinner extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 20,
      child: CircularProgressIndicator(strokeWidth: 2, color: DefaultTextStyle.of(context).style.color),
    );
  }
}
