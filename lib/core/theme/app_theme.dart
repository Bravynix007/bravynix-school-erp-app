import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:bravynix_school_erp/core/theme/halo_border.dart';
import 'package:bravynix_school_erp/core/theme/soft_look.dart';
import 'package:flutter/material.dart';

/// Material 3 theme from the colour tokens. The `accent` is the
/// only thing the theme switch changes: primary buttons, accent text, tonal
/// fills, the active tab and the focus ring. The plain app bar here is white.
/// Neutrals and status colours stay fixed.
abstract final class AppTheme {
  /// The keyboard focus ring of buttons, chips and tiles.
  static const focusSide = BorderSide(color: AppColors.focusRing, width: 2);

  static ThemeData light({AppAccent accent = AppAccent.defaultAccent}) {
    final scheme = ColorScheme(
      brightness: Brightness.light,
      primary: accent.primary,
      onPrimary: accent.onPrimary,
      primaryContainer: accent.tint,
      onPrimaryContainer: accent.pressed,
      secondary: AppColors.inkSecondary,
      onSecondary: Colors.white,
      secondaryContainer: accent.tint,
      onSecondaryContainer: accent.text,
      error: AppColors.error,
      onError: Colors.white,
      errorContainer: AppColors.errorBg,
      onErrorContainer: AppColors.error,
      surface: AppColors.surface,
      onSurface: AppColors.ink,
      onSurfaceVariant: AppColors.inkSecondary,
      surfaceContainerLowest: AppColors.surface,
      surfaceContainerLow: accent.canvas,
      surfaceContainer: accent.canvas,
      surfaceContainerHigh: AppColors.sunken,
      outline: AppColors.border,
      outlineVariant: AppColors.divider,
    );

    // apply() sets the colour on every body, title and label style, so it runs
    // first and the caption colour is set after it.
    final base = TextTheme(
      displayMedium: AppTextStyles.display,
      displaySmall: AppTextStyles.greeting,
      headlineLarge: AppTextStyles.headlineLg,
      headlineMedium: AppTextStyles.headlineMd,
      headlineSmall: AppTextStyles.headlineSm,
      titleLarge: AppTextStyles.headlineSm,
      titleMedium: AppTextStyles.labelLg,
      titleSmall: AppTextStyles.labelMd,
      bodyLarge: AppTextStyles.bodyLg,
      bodyMedium: AppTextStyles.bodyMd,
      bodySmall: AppTextStyles.bodySm,
      labelLarge: AppTextStyles.labelLg,
      labelMedium: AppTextStyles.labelMd,
      labelSmall: AppTextStyles.labelSm,
    ).apply(bodyColor: AppColors.ink, displayColor: AppColors.ink);
    final textTheme = base.copyWith(bodySmall: base.bodySmall?.copyWith(color: AppColors.inkSecondary));

    // A ring on keyboard focus; `rest` is the outline otherwise.
    WidgetStateProperty<BorderSide?> ringOr(BorderSide? rest) =>
        WidgetStateProperty.resolveWith((states) => states.contains(WidgetState.focused) ? focusSide : rest);

    // A pill at the usual heights. A label that wraps at a large text size makes a taller button, whose corners stay
    // this size: a stadium there would leave the words outside the fill.
    const buttonShape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)));
    OutlineInputBorder fieldBorder(Color color, {double width = 1}) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadius.field),
      borderSide: BorderSide(color: color, width: width),
    );

    return ThemeData(
      useMaterial3: true,
      extensions: [GlassTokens.forAccent(accent), SoftButtonLooks.forAccent(accent)],
      colorScheme: scheme,
      scaffoldBackgroundColor: accent.canvas,
      fontFamily: AppTextStyles.family,
      textTheme: textTheme,
      // Smaller than Material's own: the chosen day and the weekday letters of an Indian script fit a small phone.
      datePickerTheme: DatePickerThemeData(
        headerHeadlineStyle: textTheme.headlineMedium,
        weekdayStyle: textTheme.bodyMedium,
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.surface,
        foregroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
          surfaceTintColor: Colors.transparent,
          disabledBackgroundColor: Color.lerp(accent.primary, AppColors.surface, 0.6),
          disabledForegroundColor: Colors.white,
        ).copyWith(side: ringOr(null)),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style:
            OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.buttonLarge),
              shape: buttonShape,
              textStyle: textTheme.labelLarge,
              foregroundColor: AppColors.ink,
            ).copyWith(
              // Raised out of the card by its soft look (AppButton), so it needs an outline only while disabled and flat.
              side: WidgetStateProperty.resolveWith(
                (states) => states.contains(WidgetState.focused)
                    ? focusSide
                    : states.contains(WidgetState.disabled)
                    ? const BorderSide(color: AppColors.border)
                    : BorderSide.none,
              ),
            ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(AppSpacing.minTouchTarget, AppSpacing.minTouchTarget),
          textStyle: textTheme.labelLarge,
          foregroundColor: accent.text,
        ).copyWith(side: ringOr(null)),
      ),
      iconButtonTheme: IconButtonThemeData(style: ButtonStyle(side: ringOr(null))),
      // Option pickers use ChoiceChipGroup (it draws its own chip). This keeps any other Material chip on the
      // same outline and focus ring.
      chipTheme: ChipThemeData(
        side: WidgetStateBorderSide.resolveWith(
          (states) => states.contains(WidgetState.focused)
              ? focusSide
              : states.contains(WidgetState.selected)
              ? BorderSide.none
              : const BorderSide(color: AppColors.border),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + 2),
        border: fieldBorder(AppColors.fieldBorder),
        enabledBorder: fieldBorder(AppColors.fieldBorder),
        disabledBorder: fieldBorder(AppColors.divider),
        focusedBorder: HaloBorder(
          halo: accent.primary.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.field),
          borderSide: BorderSide(color: accent.primary, width: 2),
        ),
        errorBorder: fieldBorder(AppColors.error),
        focusedErrorBorder: fieldBorder(AppColors.error, width: 2),
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, space: 1),
      // The row is the control (AppSwitchTile); the switch only has to be readable: its off track is outlined in
      // the field colour (3:1), the on track is the accent.
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.disabled
              : states.contains(WidgetState.selected)
              ? accent.onPrimary
              : AppColors.inkSecondary,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.sunken
              : states.contains(WidgetState.selected)
              ? accent.primary
              : AppColors.sunken,
        ),
        trackOutlineColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.disabled)
              ? AppColors.divider
              : states.contains(WidgetState.selected)
              ? accent.primary
              : AppColors.fieldBorder,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(color: AppColors.ink),
        elevation: 6,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadius.card)),
      ),
    );
  }
}
