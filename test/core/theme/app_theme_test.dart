import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/theme/halo_border.dart';
import 'package:bravynix_school_erp/core/theme/soft_look.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/contrast.dart';

void main() {
  test('the default theme is teal in Plus Jakarta Sans', () {
    final theme = AppTheme.light();
    expect(theme.colorScheme.primary, AppAccent.teal.primary);
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTextStyles.family);
    expect(theme.scaffoldBackgroundColor, AppAccent.teal.canvas);
  });

  test('the accent changes buttons, accent text, tonal fills and the focus ring, and no neutral or status colour', () {
    final teal = AppTheme.light();
    for (final accent in AppAccent.values) {
      final theme = AppTheme.light(accent: accent);
      expect(theme.colorScheme.primary, accent.primary);
      expect(theme.colorScheme.onPrimary, Colors.white);
      expect(theme.inputDecorationTheme.focusedBorder?.borderSide.color, accent.primary);
      expect(theme.colorScheme.primaryContainer, accent.tint);
      expect(theme.colorScheme.secondaryContainer, accent.tint);
      expect(theme.colorScheme.onSecondaryContainer, accent.text);
      expect(theme.textButtonTheme.style?.foregroundColor?.resolve({}), accent.text);
      for (final neutral in [
        (ColorScheme c) => c.error,
        (ColorScheme c) => c.onError,
        (ColorScheme c) => c.errorContainer,
        (ColorScheme c) => c.surface,
        (ColorScheme c) => c.onSurface,
        (ColorScheme c) => c.onSurfaceVariant,
        (ColorScheme c) => c.secondary,
        (ColorScheme c) => c.outline,
        (ColorScheme c) => c.outlineVariant,
        (ColorScheme c) => c.surfaceContainerHigh,
      ]) {
        expect(neutral(theme.colorScheme), neutral(teal.colorScheme), reason: accent.label);
      }
      expect(theme.colorScheme.surface, teal.colorScheme.surface);
    }
  });

  test('the page colour is the neutral canvas tinted by the accent, in the scaffold and the surface containers', () {
    for (final accent in AppAccent.values) {
      final theme = AppTheme.light(accent: accent);
      expect(theme.scaffoldBackgroundColor, accent.canvas, reason: accent.label);
      expect(theme.colorScheme.surfaceContainerLow, accent.canvas, reason: accent.label);
      expect(theme.colorScheme.surfaceContainer, accent.canvas, reason: accent.label);
    }
  });

  test('captions use the secondary ink and body text the primary ink', () {
    final text = AppTheme.light().textTheme;
    expect(text.bodySmall?.color, AppColors.inkSecondary);
    expect(text.bodyMedium?.color, AppColors.ink);
    expect(text.titleLarge?.color, AppColors.ink);
    expect(text.bodySmall?.fontSize, 13);
  });

  test('headline roles keep their sizes, so screens can pick the one the design shows', () {
    final text = AppTheme.light().textTheme;
    expect(text.headlineLarge?.fontSize, 24);
    expect(text.headlineMedium?.fontSize, 20);
    expect(text.headlineSmall?.fontSize, 18);
  });

  test('tonal fills use the accent tint, not the grey secondary', () {
    final scheme = AppTheme.light(accent: AppAccent.rosePink).colorScheme;
    expect(scheme.secondaryContainer, AppAccent.rosePink.tint);
    expect(scheme.secondaryContainer, isNot(scheme.secondary));
  });

  test('a disabled field has a lighter outline than an enabled one', () {
    final theme = AppTheme.light().inputDecorationTheme;
    expect(theme.disabledBorder?.borderSide.color, AppColors.divider);
    expect(theme.enabledBorder?.borderSide.color, AppColors.fieldBorder);
  });

  test('controls follow the designs: 52 px pill buttons and 18 px fields', () {
    // A radius of more than half the height, so a button of one line is a pill; a taller one keeps these corners.
    const corners = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadius.card)));
    expect(AppRadius.card * 2, greaterThanOrEqualTo(AppSizes.buttonLarge));
    final theme = AppTheme.light();
    expect(theme.filledButtonTheme.style?.minimumSize?.resolve({}), const Size.fromHeight(AppSizes.buttonLarge));
    expect(theme.outlinedButtonTheme.style?.minimumSize?.resolve({}), const Size.fromHeight(AppSizes.buttonLarge));
    expect(theme.filledButtonTheme.style?.shape?.resolve({}), corners);
    expect(theme.outlinedButtonTheme.style?.shape?.resolve({}), corners);
    final field = theme.inputDecorationTheme.enabledBorder! as OutlineInputBorder;
    expect(field.borderRadius, BorderRadius.circular(AppRadius.field));
    expect(AppRadius.field, 18);
  });

  test('the soft button looks follow the accent; danger stays red', () {
    for (final accent in AppAccent.values) {
      final looks = AppTheme.light(accent: accent).extension<SoftButtonLooks>()!;
      expect((looks.primary.rest as LinearGradient).colors.first, accent.primary, reason: accent.label);
      expect((looks.danger.rest as LinearGradient).colors.first, AppColors.error, reason: accent.label);
      expect((looks.tonal.rest as LinearGradient).colors, [accent.tint, accent.tint], reason: accent.label);
      expect(looks.secondary.raised.first.color, accent.lift.withValues(alpha: 0.18), reason: accent.label);
      // Lit from the top left: a dark shadow below right, a white one above left.
      expect(looks.primary.raised.map((s) => (s.offset.dx.sign, s.offset.dy.sign)), [(1, 1), (-1, -1)]);
      expect(looks.primary.raised.last.color, Colors.white.withValues(alpha: 0.9), reason: 'the light is white');
      for (final look in [looks.primary, looks.danger, looks.secondary]) {
        final rest = look.rest as LinearGradient;
        expect((rest.begin, rest.end), (Alignment.topLeft, Alignment.bottomRight), reason: accent.label);
        expect(
          rest.colors.first.computeLuminance(),
          greaterThan(rest.colors.last.computeLuminance()),
          reason: 'lighter at the top left (${accent.label})',
        );
      }
      expect(looks.tonal.raised, isEmpty, reason: accent.label);
      expect(looks.tonal.restIn, isNotNull, reason: 'tonal is set into the card');
    }
  });

  test('white text keeps 4.5:1 on every part of a filled button, at rest and pressed', () {
    for (final accent in AppAccent.values) {
      final looks = SoftButtonLooks.forAccent(accent);
      for (final look in [looks.primary, looks.danger]) {
        for (final colour in (look.rest as LinearGradient).colors) {
          expect(contrast(Colors.white, colour), greaterThanOrEqualTo(4.5), reason: '${accent.label} $colour');
        }
        // Held, focused or hovered, the dark overlay is over the fill.
        for (final colour in [...(look.rest as LinearGradient).colors, ...(look.pressed as LinearGradient).colors]) {
          final washed = Color.alphaBlend(look.overlay!, colour);
          expect(contrast(Colors.white, washed), greaterThanOrEqualTo(4.5), reason: '${accent.label} $washed');
          expect(washed.computeLuminance(), lessThan(colour.computeLuminance()), reason: 'darker while held');
        }
      }
    }
  });

  test('the white light stays inside the 8 px gap between two buttons', () {
    final looks = SoftButtonLooks.forAccent(AppAccent.defaultAccent);
    for (final look in [looks.primary, looks.danger, looks.secondary]) {
      final light = look.raised.last;
      expect(light.offset.dx.abs() + light.blurRadius, lessThanOrEqualTo(AppSpacing.xs));
      expect(light.offset.dy.abs() + light.blurRadius, lessThanOrEqualTo(AppSpacing.xs));
    }
  });

  test('a secondary button has an outline only while disabled, and the ring on focus', () {
    final side = AppTheme.light().outlinedButtonTheme.style!.side!;
    expect(side.resolve({}), BorderSide.none);
    expect(side.resolve({WidgetState.disabled}), const BorderSide(color: AppColors.border));
    expect(side.resolve({WidgetState.focused}), const BorderSide(color: AppColors.focusRing, width: 2));
  });

  test('a filled button lies flat on the theme, and is the accent washed out while disabled', () {
    for (final accent in AppAccent.values) {
      final style = AppTheme.light(accent: accent).filledButtonTheme.style!;
      expect(style.surfaceTintColor?.resolve({}), Colors.transparent, reason: accent.label);
      // Disabled is the accent washed out, not grey: the same button, asleep.
      final wash = style.backgroundColor?.resolve({WidgetState.disabled});
      expect(wash, Color.lerp(accent.primary, AppColors.surface, 0.6), reason: accent.label);
    }
  });

  test('a focused field has the accent outline and a ring of the accent around it', () {
    for (final accent in AppAccent.values) {
      final focused = AppTheme.light(accent: accent).inputDecorationTheme.focusedBorder! as HaloBorder;
      expect(focused.borderSide, BorderSide(color: accent.primary, width: 2), reason: accent.label);
      expect(focused.halo, accent.primary.withValues(alpha: 0.16), reason: accent.label);
      expect(focused.borderRadius, BorderRadius.circular(AppRadius.field), reason: accent.label);
    }
  });

  test('a HaloBorder keeps its gap padding through copyWith and scale', () {
    const border = HaloBorder(halo: Color(0x29000000), gapPadding: 9);
    expect(border.copyWith().gapPadding, 9);
    expect(border.copyWith(gapPadding: 2).gapPadding, 2);
    expect(border.scale(2).gapPadding, 18);
    expect((border.copyWith() as HaloBorder).halo, border.halo);
  });

  testWidgets('a focused text field paints the ring outside its outline, an unfocused one does not', (tester) async {
    final focus = FocusNode();
    addTearDown(focus.dispose);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: TextField(focusNode: focus),
          ),
        ),
      ),
    );
    // Whether any of the field's painters draws the ring: the border has one of its own.
    bool ringDrawn() =>
        find.descendant(of: find.byType(InputDecorator), matching: find.byType(CustomPaint)).evaluate().any((element) {
          try {
            expect(
              element.renderObject,
              paints
                ..rrect()
                ..rrect(
                  strokeWidth: HaloBorder.ringWidth,
                  color: AppAccent.defaultAccent.primary.withValues(alpha: 0.16),
                ),
            );
            return true;
          } on TestFailure {
            return false;
          }
        });
    expect(ringDrawn(), isFalse);
    focus.requestFocus();
    await tester.pumpAndSettle();
    expect(ringDrawn(), isTrue);
  });

  testWidgets('text grows with the phone font setting', (tester) async {
    Future<double> heightAt(double scale) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Builder(
              builder: (context) => Center(child: Text('Attendance', style: Theme.of(context).textTheme.bodyLarge)),
            ),
          ),
        ),
      );
      return tester.getSize(find.text('Attendance')).height;
    }

    final normal = await heightAt(1);
    final large = await heightAt(2);
    expect(large, greaterThan(normal));
  });
}
