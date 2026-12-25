import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// The soft (neumorphic) look of a button, lit from the top left: at rest it rises out of what it sits on, with a
/// dark shadow below right and a white one above left; held down, it presses in, with the shadows inside its edge.
/// A filled button is a convex gradient of its colour. AppButton draws it, with the looks of [SoftButtonLooks].
@immutable
class SoftLook {
  const new({
    required this.rest,
    required this.pressed,
    required this.raised,
    required this.pressedIn,
    this.restIn,
    this.overlay,
  });

  /// A filled button of [tone] (the accent, or red for danger): [tone] at the top left, darker to the bottom right, and
  /// pressed the other way round. It is never lighter than [tone], so white text keeps the contrast the accents were
  /// chosen for (4.5:1).
  factory convex(Color tone) {
    final dark = Color.lerp(tone, Colors.black, 0.18)!;
    return SoftLook(
      rest: _diagonal([tone, dark]),
      pressed: _diagonal([dark, tone]),
      raised: _raised(Color.lerp(tone, Colors.black, 0.5)!.withValues(alpha: 0.38), blur: 14),
      pressedIn: SoftInset(
        dark: Colors.black.withValues(alpha: 0.35),
        light: Colors.white.withValues(alpha: 0.12),
        depth: 4,
      ),
      overlay: Colors.black.withValues(alpha: 0.1),
    );
  }

  /// The outline button: white rising out of the card, pressed into a sunken fill.
  factory raisedOn(AppAccent accent) {
    final lift = accent.lift;
    return SoftLook(
      rest: _diagonal([AppColors.surface, AppColors.sunken]),
      pressed: _diagonal([AppColors.sunken, AppColors.sunken]),
      raised: _raised(lift.withValues(alpha: 0.18), blur: 12),
      pressedIn: SoftInset(dark: lift.withValues(alpha: 0.2), light: Colors.white.withValues(alpha: 0.95), depth: 3),
    );
  }

  /// The tonal button: an accent wash set into the card, a little deeper while held.
  factory pressedInto(AppAccent accent) {
    final lift = accent.lift;
    final fill = _diagonal([accent.tint, accent.tint]);
    return SoftLook(
      rest: fill,
      pressed: fill,
      raised: const [],
      restIn: SoftInset(dark: lift.withValues(alpha: 0.16), light: Colors.white.withValues(alpha: 0.9), depth: 2),
      pressedIn: SoftInset(dark: lift.withValues(alpha: 0.24), light: Colors.white.withValues(alpha: 0.9), depth: 3),
    );
  }

  final Gradient rest;
  final Gradient pressed;

  /// The two shadows of the button at rest; none while it is pressed.
  final List<BoxShadow> raised;

  /// The shadow inside the edge while the button is held down.
  final SoftInset pressedIn;

  /// The shadow inside the edge at rest, for a button that is set into the card.
  final SoftInset? restIn;

  /// The wash over the button while it is pressed, focused or hovered, in place of Material's: dark on a filled button,
  /// so it goes darker as the board shows and white text keeps its contrast. Material's own when null.
  final Color? overlay;

  static LinearGradient _diagonal(List<Color> colors) =>
      LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors);

  // The white light is small and close, so it stays inside the gap to a neighbouring button (8 px) and the edge of
  // a card.
  static List<BoxShadow> _raised(Color dark, {required double blur}) => [
    BoxShadow(color: dark, blurRadius: blur, offset: const Offset(5, 6)),
    BoxShadow(color: Colors.white.withValues(alpha: 0.9), blurRadius: 4, offset: const Offset(-2, -2)),
  ];
}

/// A shadow inside a button's edge: [dark] falls from the top left, [light] from the bottom right, each [depth] px in.
@immutable
class SoftInset {
  const new({required this.dark, required this.light, required this.depth});

  final Color dark;
  final Color light;
  final double depth;

  /// The way between [a] and [b], `t` of the way; a missing one is the other with no colour.
  static SoftInset? lerp(SoftInset? a, SoftInset? b, double t) {
    if (a == null && b == null) return null;
    final from = a ?? b!._clear;
    final to = b ?? a!._clear;
    return SoftInset(
      dark: Color.lerp(from.dark, to.dark, t)!,
      light: Color.lerp(from.light, to.light, t)!,
      depth: from.depth + (to.depth - from.depth) * t,
    );
  }

  SoftInset get _clear => SoftInset(dark: dark.withValues(alpha: 0), light: light.withValues(alpha: 0), depth: depth);

  @override
  bool operator ==(Object other) =>
      other is SoftInset && other.dark == dark && other.light == light && other.depth == depth;

  @override
  int get hashCode => Object.hash(dark, light, depth);
}

/// The soft look of each button variant for one accent. Read it with [SoftButtonLooks.of]; the theme sets it.
@immutable
class SoftButtonLooks extends ThemeExtension<SoftButtonLooks> {
  const new({required this.primary, required this.danger, required this.secondary, required this.tonal});

  factory forAccent(AppAccent accent) => SoftButtonLooks(
    primary: SoftLook.convex(accent.primary),
    danger: SoftLook.convex(AppColors.error),
    secondary: SoftLook.raisedOn(accent),
    tonal: SoftLook.pressedInto(accent),
  );

  /// The looks of the nearest theme; the default accent's when a test or a bare [MaterialApp] has none.
  factory of(BuildContext context) =>
      Theme.of(context).extension<SoftButtonLooks>() ?? SoftButtonLooks.forAccent(AppAccent.defaultAccent);

  final SoftLook primary;
  final SoftLook danger;
  final SoftLook secondary;
  final SoftLook tonal;

  @override
  SoftButtonLooks copyWith({SoftLook? primary, SoftLook? danger, SoftLook? secondary, SoftLook? tonal}) =>
      SoftButtonLooks(
        primary: primary ?? this.primary,
        danger: danger ?? this.danger,
        secondary: secondary ?? this.secondary,
        tonal: tonal ?? this.tonal,
      );

  // The looks change only with the theme colour, which swaps the whole theme at once.
  @override
  SoftButtonLooks lerp(SoftButtonLooks? other, double t) => other == null || t < 0.5 ? this : other;
}
