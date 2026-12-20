import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:flutter/material.dart';

/// The look of a glass card: a soft white fill, a rim of light on the top-left
/// edge, a faint inner highlight and two shadows (a tight one where the card
/// touches the page, a wide tinted one that lifts it). Cards get this look
/// from layers, not from blur, so a long list stays smooth on a cheaper phone.
/// Read it with [GlassTokens.of]; the theme sets it from the accent.
@immutable
class GlassTokens extends ThemeExtension<GlassTokens> {
  const new({
    required this.fillStart,
    required this.fillEnd,
    required this.blurFill,
    required this.rimBright,
    required this.rimClear,
    required this.rimMid,
    required this.rimEdge,
    required this.highlight,
    required this.shadow,
  });

  /// The tokens for [accent]: the lift shadow is a little of the accent in ink.
  factory forAccent(AppAccent accent) {
    final lift = Color.lerp(AppColors.ink, accent.primary, 0.3)!;
    final contact = BoxShadow(color: lift.withValues(alpha: 0.08), blurRadius: 2, offset: const Offset(0, 1));
    return GlassTokens(
      fillStart: AppColors.surface.withValues(alpha: 0.8),
      fillEnd: AppColors.surface.withValues(alpha: 0.5),
      blurFill: AppColors.surface.withValues(alpha: 0.92),
      rimBright: AppColors.surface,
      rimClear: AppColors.surface.withValues(alpha: 0),
      rimMid: AppColors.surface.withValues(alpha: 0.2),
      rimEdge: AppColors.surface.withValues(alpha: 0.75),
      highlight: AppColors.surface.withValues(alpha: 0.95),
      shadow: [
        contact,
        BoxShadow(color: lift.withValues(alpha: 0.3), blurRadius: 28, spreadRadius: -16, offset: const Offset(0, 14)),
      ],
    );
  }

  /// The tokens of the nearest theme; the default accent's when a test or a
  /// bare [MaterialApp] has none.
  factory of(BuildContext context) =>
      Theme.of(context).extension<GlassTokens>() ?? GlassTokens.forAccent(AppAccent.defaultAccent);

  /// The fill runs diagonally from [fillStart] (top left) to [fillEnd].
  final Color fillStart;
  final Color fillEnd;

  /// The fill of a surface that blurs what is behind it and floats over a dimmed page (a sheet). More solid than a
  /// card's, so hints, captions and outlines keep their contrast on it even over a dark photo and the scrim.
  final Color blurFill;

  /// The 1 px rim, light at the top-left, clear, then light again at the
  /// bottom-right corner.
  final Color rimBright;
  final Color rimClear;
  final Color rimMid;
  final Color rimEdge;

  /// The faint light line just inside the top edge.
  final Color highlight;

  /// The finished card: a contact shadow and a soft lift.
  final List<BoxShadow> shadow;

  @override
  GlassTokens copyWith({
    Color? fillStart,
    Color? fillEnd,
    Color? blurFill,
    Color? rimBright,
    Color? rimClear,
    Color? rimMid,
    Color? rimEdge,
    Color? highlight,
    List<BoxShadow>? shadow,
  }) => GlassTokens(
    fillStart: fillStart ?? this.fillStart,
    fillEnd: fillEnd ?? this.fillEnd,
    blurFill: blurFill ?? this.blurFill,
    rimBright: rimBright ?? this.rimBright,
    rimClear: rimClear ?? this.rimClear,
    rimMid: rimMid ?? this.rimMid,
    rimEdge: rimEdge ?? this.rimEdge,
    highlight: highlight ?? this.highlight,
    shadow: shadow ?? this.shadow,
  );

  @override
  GlassTokens lerp(GlassTokens? other, double t) {
    if (other == null) return this;
    return GlassTokens(
      fillStart: Color.lerp(fillStart, other.fillStart, t)!,
      fillEnd: Color.lerp(fillEnd, other.fillEnd, t)!,
      blurFill: Color.lerp(blurFill, other.blurFill, t)!,
      rimBright: Color.lerp(rimBright, other.rimBright, t)!,
      rimClear: Color.lerp(rimClear, other.rimClear, t)!,
      rimMid: Color.lerp(rimMid, other.rimMid, t)!,
      rimEdge: Color.lerp(rimEdge, other.rimEdge, t)!,
      highlight: Color.lerp(highlight, other.highlight, t)!,
      shadow: BoxShadow.lerpList(shadow, other.shadow, t)!,
    );
  }
}
