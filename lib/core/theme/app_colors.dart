import 'package:flutter/material.dart';

/// Colour tokens, named by job, never by hue. Only the accent follows the theme
/// switch ([AppAccent]); neutrals and status colours are fixed, so a present
/// mark or an overdue fee never changes meaning. The page colour is a neutral
/// that each accent tints a little ([AppAccent.canvas]).
abstract final class AppColors {
  // Surfaces
  /// The neutral page colour; screens use [AppAccent.canvas], which tints it.
  static const canvas = Color(0xFFF1F3F1);
  static const surface = Color(0xFFFFFFFF);
  static const sunken = Color(0xFFE8ECEA);

  // Text
  static const ink = Color(0xFF16222C);

  /// Labels and captions: over 8.5:1 on the page colour, so 13 px text stays easy to read.
  static const inkSecondary = Color(0xFF34443F);
  static const inkTertiary = Color(0xFF616B74);
  static const disabled = Color(0xFF9AA3AA);

  // Lines
  /// Cards, outlined buttons and chips: decoration, not a control boundary.
  static const border = Color(0xFFDCE2DF);

  /// The outline of a text field. A field's edge must be 3:1 against what it
  /// sits on (WCAG 1.4.11), which [border] is not.
  static const fieldBorder = Color(0xFF80878D);
  static const divider = Color(0xFFE6EBE8);

  /// The keyboard focus ring on buttons, chips, tiles and cards: 2 px, ink, so
  /// it shows against every surface and every accent fill (fields use the
  /// accent ring from the theme).
  static const Color focusRing = ink;

  /// An accent a little darker, for a card raised on the accent header.
  static Color raised(Color accent) => Color.alphaBlend(const Color(0x24000000), accent);

  // Status: one value each, whatever the screen.
  static const success = Color(0xFF1E7347);
  static const successBg = Color(0xFFE6F2EA);
  static const warning = Color(0xFF9A5407);
  static const warningBg = Color(0xFFFBEFDF);
  static const error = Color(0xFFB3261E);
  static const errorBg = Color(0xFFFBE9E8);
  static const info = Color(0xFF2B5A94);
  static const infoBg = Color(0xFFE7EEF7);

  // Attendance (PRD attendance marks; never themed).
  static const Color present = success;
  static const Color absent = error;
  static const Color late = warning;
  static const halfDay = Color(0xFF6B4FA0);
  static const Color leave = info;
  static const holiday = Color(0xFFFBA86F);
  static const Color onHoliday = ink;
}

/// BravyNix brand colours for authentication artwork and surfaces.
abstract final class AuthColors {
  static const canvas = Color(0xFFFAF8F1);
  static const brand = Color(0xFF102F2A);
  static const onBrand = Color(0xFFFFF9EC);
  static const onBrandMuted = Color(0xFFD5E5DC);
  static const gold = Color(0xFFE3BE82);
  static const ornament = Color(0x40AAD8BA);
  static const progressTrack = Color(0xFF31564D);
  static const heroShade = Color(0xEA082722);
  static const heroEdge = Color(0x21082722);
}

/// The seven theme accents (UI alignment spec, Theme switch). The four light
/// originals are darkened so white text on the header and primary buttons
/// passes WCAG AA (4.5:1).
enum AppAccent {
  teal('BravyNix Teal', Color(0xFF0E5E5A)),
  forestGreen('Forest Green', Color(0xFF3A8163)),
  royalPurple('Royal Purple', Color(0xFF8465B7)),
  steelBlue('Steel Blue', Color(0xFF3A79AD)),
  rosePink('Rose Pink', Color(0xFFC84277)),
  sunsetOrange('Sunset Orange', Color(0xFFB15F1F)),
  darkCyan('Dark Cyan', Color(0xFF327F7F));

  new(this.label, this.primary);

  static const AppAccent defaultAccent = AppAccent.teal;

  final String label;

  /// Header, primary buttons, active tab and focus ring.
  final Color primary;

  /// The pressed state of [primary].
  Color get pressed => Color.lerp(primary, Colors.black, 0.2)!;

  /// Accent-coloured text and icons on the light surfaces (canvas, white,
  /// sunken, [tint]). Six of the seven [primary] values are under 4.5:1 there,
  /// so text uses the darker [pressed] shade.
  Color get text => pressed;

  /// The page colour: the neutral [AppColors.canvas] with 5% of [primary], so
  /// every theme colour feels like one family.
  Color get canvas => Color.lerp(AppColors.canvas, primary, 0.05)!;

  /// A light wash of [primary] for selected rows and tonal buttons.
  Color get tint => Color.lerp(AppColors.surface, primary, 0.12)!;

  /// Text and icons on [primary].
  Color get onPrimary => Colors.white;

  /// The raised card inside the module header: [primary] a little darker, so
  /// white text on it is at least as readable as on the header itself.
  Color get raised => AppColors.raised(primary);
}
