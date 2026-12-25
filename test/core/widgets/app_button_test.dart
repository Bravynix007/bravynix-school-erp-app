import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/theme/soft_look.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';
import '../../helpers/soft_button.dart';

Color? _fill(WidgetTester tester, Finder button) {
  final material = find.descendant(of: button, matching: find.byType(Material)).first;
  return tester.widget<Material>(material).color;
}

/// The raised shadows of [look], painted outside the button's shape (clipped to the ring around it).
PaintPattern _raisedOn(SoftLook look) => paints
  ..clipPath()
  ..rrect(color: look.raised.first.color)
  ..rrect(color: look.raised.last.color);

void main() {
  group('AppButton', () {
    testWidgets('keeps the words of a wrapped label inside its fill', (tester) async {
      // Short words that fill the width, so the last line reaches into the lower corners.
      const label = 'Save the day and send it';
      await tester.pumpAppScaled(
        Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: AppButton(label: label, onPressed: () {}),
          ),
        ),
        textScale: 3,
      );
      final fill = find.descendant(of: find.byType(FilledButton), matching: find.byType(Material));
      final outline = tester.widget<Material>(fill).shape!.getOuterPath(tester.getRect(fill));
      final words = tester.renderObject<RenderParagraph>(find.text(label));
      final lines = [
        for (final word in RegExp(r'\S+').allMatches(label))
          ...words.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end)),
      ];
      expect(tester.getSize(fill).height, greaterThan(AppSizes.buttonLarge), reason: 'the label has wrapped');
      for (final line in lines) {
        // The part of a line box the letters themselves are in.
        final box = line.toRect().shift(words.localToGlobal(Offset.zero));
        final letters = Rect.fromLTRB(box.left, box.top + box.height / 5, box.right, box.bottom - box.height / 5);
        for (final corner in [letters.topLeft, letters.topRight, letters.bottomLeft, letters.bottomRight]) {
          expect(outline.contains(corner), isTrue, reason: '$corner of $letters');
        }
      }
    });

    testWidgets('shows its label and calls onPressed', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Save', onPressed: () => taps += 1),
        ),
      );
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    });

    testWidgets('a disabled button does nothing', (tester) async {
      await tester.pumpApp(const Center(child: AppButton(label: 'Save', onPressed: null)));
      await tester.tap(find.text('Save'), warnIfMissed: false);
      expect(tester.widget<FilledButton>(find.byType(FilledButton)).onPressed, isNull);
    });

    testWidgets('while loading it shows a spinner, hides the label and ignores taps', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Save', loading: true, onPressed: () => taps += 1),
        ),
      );
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save'), findsNothing);
      await tester.tap(find.byType(FilledButton));
      expect(taps, 0);
    });

    testWidgets('while loading it still has its name, and a disabled button stays disabled', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Column(
          children: [
            AppButton(label: 'Save', loading: true, onPressed: () {}),
            const AppButton(label: 'Send', loading: true, onPressed: null),
          ],
        ),
      );
      expect(find.bySemanticsLabel('Save'), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel('Save')),
        isSemantics(label: 'Save', isButton: true, hasTapAction: true),
      );
      expect(tester.widgetList<FilledButton>(find.byType(FilledButton)).last.onPressed, isNull);
      handle.dispose();
    });

    testWidgets('heights follow the sizes: 52, 44 and 36 px, with a 48 px hit area', (tester) async {
      for (final (size, height) in [
        (AppButtonSize.large, AppSizes.buttonLarge),
        (AppButtonSize.medium, AppSizes.buttonMedium),
        (AppButtonSize.small, AppSizes.buttonSmall),
      ]) {
        await tester.pumpApp(
          Center(
            child: AppButton(label: 'Go', size: size, onPressed: () {}),
          ),
        );
        final padded = tester.getSize(find.byType(FilledButton)).height;
        expect(padded, greaterThanOrEqualTo(AppSpacing.minTouchTarget), reason: '$size hit area');
        final surface = find.descendant(of: find.byType(FilledButton), matching: find.byType(Material)).first;
        expect(tester.getSize(surface).height, height, reason: '$size');
      }
    });

    testWidgets('large fills the width, medium and small hug the label', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Go', onPressed: () {}),
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)).width, 800);
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Go', size: AppButtonSize.medium, onPressed: () {}),
        ),
      );
      expect(tester.getSize(find.byType(FilledButton)).width, lessThan(200));
    });

    testWidgets('each variant draws its soft look: filled ones convex and raised, tonal set in, text flat', (
      tester,
    ) async {
      await tester.pumpApp(
        Column(
          children: [
            AppButton(label: 'Primary', onPressed: () {}),
            AppButton(label: 'Danger', variant: AppButtonVariant.danger, onPressed: () {}),
            AppButton(label: 'Secondary', variant: AppButtonVariant.secondary, onPressed: () {}),
            AppButton(label: 'Tonal', variant: AppButtonVariant.tonal, onPressed: () {}),
            AppButton(label: 'Text', variant: AppButtonVariant.text, onPressed: () {}),
          ],
        ),
      );
      final looks = SoftButtonLooks.forAccent(AppAccent.teal);
      void expectLook(Finder button, SoftLook look) {
        final fill = softFillOf(tester, button)!;
        expect(fill.gradient, look.rest);
        if (look.raised.isNotEmpty) expect(button, _raisedOn(look), reason: 'the two shadows, outside the shape');
        // The button's own fill is clear, so the soft one shows.
        expect(_fill(tester, button), Colors.transparent);
      }

      expectLook(find.widgetWithText(FilledButton, 'Primary'), looks.primary);
      expect(softToneOf(tester, find.widgetWithText(FilledButton, 'Primary')), AppAccent.teal.primary);
      expectLook(find.widgetWithText(FilledButton, 'Danger'), looks.danger);
      expect(softToneOf(tester, find.widgetWithText(FilledButton, 'Danger')), AppColors.error);
      expectLook(find.widgetWithText(OutlinedButton, 'Secondary'), looks.secondary);
      expectLook(find.widgetWithText(FilledButton, 'Tonal'), looks.tonal);
      expect(softFillOf(tester, find.widgetWithText(TextButton, 'Text')), isNull);

      // Only tonal has a shadow inside its edge at rest.
      final setIn = looks.tonal.restIn!;
      expect(
        find.widgetWithText(FilledButton, 'Tonal'),
        paints
          // The first path is the button's own side, none here.
          ..path()
          ..path(color: setIn.dark)
          ..path(color: setIn.light),
      );
      expect(
        find.widgetWithText(FilledButton, 'Primary'),
        isNot(
          paints
            ..path()
            ..path(color: looks.primary.pressedIn.dark),
        ),
      );
      // Every fill has the card's rounded corners.
      for (final fill in find.byType(Ink).evaluate()) {
        expect(((fill.widget as Ink).decoration! as BoxDecoration).borderRadius, BorderRadius.circular(AppRadius.card));
      }
    });

    testWidgets('a button presses in while held and rises again on release', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Go', onPressed: () {}),
        ),
      );
      final button = find.byType(FilledButton);
      final look = SoftButtonLooks.forAccent(AppAccent.teal).primary;
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pumpAndSettle();
      final held = softFillOf(tester, button)!;
      expect(held.gradient, look.pressed);
      expect(button, isNot(_raisedOn(look)), reason: 'no shadows outside while pressed');
      expect(
        button,
        paints
          ..path()
          ..path(color: look.pressedIn.dark)
          ..path(color: look.pressedIn.light),
        reason: 'the shadow inside the edge',
      );

      await gesture.up();
      await tester.pumpAndSettle();
      final rest = softFillOf(tester, button)!;
      expect(rest.gradient, look.rest);
      expect(button, _raisedOn(look));
    });

    testWidgets('a disabled button is flat, each variant with its own look', (tester) async {
      Future<Finder> pumpOne(AppButtonVariant variant, Type type) async {
        await tester.pumpApp(
          Center(
            child: AppButton(label: 'Go', variant: variant, onPressed: null),
          ),
        );
        final button = find.widgetWithText(type, 'Go');
        expect(softFillOf(tester, button), isNull, reason: '$variant');
        return button;
      }

      const accent = AppAccent.teal;
      final primary = await pumpOne(AppButtonVariant.primary, FilledButton);
      expect(_fill(tester, primary), Color.lerp(accent.primary, AppColors.surface, 0.6));
      final danger = await pumpOne(AppButtonVariant.danger, FilledButton);
      expect(_fill(tester, danger), AppColors.sunken);
      final tonal = await pumpOne(AppButtonVariant.tonal, FilledButton);
      expect(_fill(tester, tonal), AppColors.sunken);
      final secondary = await pumpOne(AppButtonVariant.secondary, OutlinedButton);
      final shape = tester
          .widget<Material>(find.descendant(of: secondary, matching: find.byType(Material)).first)
          .shape;
      expect((shape! as OutlinedBorder).side, const BorderSide(color: AppColors.border));
    });

    testWidgets('a quick tap shows the ripple over the soft fill', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Go', onPressed: () {}),
        ),
      );
      final button = find.byType(FilledButton);
      expect(
        button,
        isNot(
          paints
            ..clipPath()
            ..rect(),
        ),
        reason: 'no ripple before the tap',
      );
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 30));
      await gesture.up();
      await tester.pump(const Duration(milliseconds: 30));
      // The gradient, then the ripple on top of it.
      expect(
        button,
        paints
          ..rrect()
          ..clipPath()
          ..rect(),
      );
    });

    testWidgets('a focused button draws the ring over its fill, on every soft variant', (tester) async {
      for (final variant in [
        AppButtonVariant.primary,
        AppButtonVariant.danger,
        AppButtonVariant.secondary,
        AppButtonVariant.tonal,
      ]) {
        await tester.pumpApp(
          Center(
            child: AppButton(key: ValueKey(variant), label: 'Go', variant: variant, autofocus: true, onPressed: () {}),
          ),
        );
        await tester.pump();
        final button = find.byKey(ValueKey(variant));
        expect(
          button,
          paints
            ..paragraph()
            ..drrect(color: AppColors.focusRing),
          reason: '$variant',
        );
      }
    });

    testWidgets('with Reduce motion the press shows at once', (tester) async {
      await tester.pumpApp(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: Center(
            child: AppButton(label: 'Go', onPressed: () {}),
          ),
        ),
      );
      final button = find.byType(FilledButton);
      await tester.startGesture(tester.getCenter(button));
      await tester.pump();
      await tester.pump();
      final held = softFillOf(tester, button)!;
      expect(held.gradient, SoftButtonLooks.forAccent(AppAccent.teal).primary.pressed);
      final tween = tester.widget<TweenAnimationBuilder<double>>(
        find.descendant(of: button, matching: find.byType(TweenAnimationBuilder<double>)),
      );
      expect(tween.duration, Duration.zero);
    });

    testWidgets('an enabled secondary button has no outline', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Go', variant: AppButtonVariant.secondary, onPressed: () {}),
        ),
      );
      final button = find.byType(OutlinedButton);
      final shape = tester.widget<Material>(find.descendant(of: button, matching: find.byType(Material)).first).shape;
      expect((shape! as OutlinedBorder).side, BorderSide.none);
    });

    testWidgets('a filled button goes darker while pressed or focused, with the overlay of its soft look', (
      tester,
    ) async {
      final looks = SoftButtonLooks.forAccent(AppAccent.teal);
      for (final (variant, look) in [
        (AppButtonVariant.primary, looks.primary),
        (AppButtonVariant.danger, looks.danger),
      ]) {
        await tester.pumpApp(
          Center(
            child: AppButton(label: 'Go', variant: variant, onPressed: () {}),
          ),
        );
        final overlay = tester.widget<FilledButton>(find.byType(FilledButton)).style!.overlayColor!;
        expect(overlay.resolve({WidgetState.pressed}), look.overlay, reason: '$variant');
        expect(overlay.resolve({WidgetState.focused}), look.overlay, reason: '$variant');
      }
    });

    testWidgets('follows the accent', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(accent: AppAccent.rosePink),
          home: Center(
            child: AppButton(label: 'Go', onPressed: () {}),
          ),
        ),
      );
      expect(softToneOf(tester, find.byType(FilledButton)), AppAccent.rosePink.primary);
    });

    testWidgets('an icon sits beside the label', (tester) async {
      await tester.pumpApp(
        Center(
          child: AppButton(label: 'Add', icon: Icons.add, onPressed: () {}),
        ),
      );
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(find.text('Add'), findsOneWidget);
    });

    testWidgets('a long label wraps at 200% text on a narrow phone instead of overflowing', (tester) async {
      Future<(double, double)> measure(double scale) async {
        await tester.pumpAppScaled(
          Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(16),
              child: AppButton(label: 'Mark all students present', icon: Icons.check, onPressed: () {}),
            ),
          ),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        return (tester.textHeight('Mark all students present'), tester.getSize(find.byType(FilledButton)).height);
      }

      final (textAt1, _) = await measure(1);
      final (textAt2, buttonAt2) = await measure(2);
      expect(textAt2, greaterThan(textAt1 * 1.9), reason: 'text is really drawn at 200%, not shrunk');
      expect(buttonAt2, greaterThan(AppSizes.buttonLarge), reason: 'the button grows to hold two lines');
    });
  });

  group('AppIconButton', () {
    testWidgets('has a tooltip as its spoken name and a 48 px target', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Center(
          child: AppIconButton(icon: Icons.edit, tooltip: 'Edit', onPressed: () => taps += 1),
        ),
      );
      expect(find.byTooltip('Edit'), findsOneWidget);
      expect(tester.getSize(find.byType(IconButton)).shortestSide, greaterThanOrEqualTo(48));
      await tester.tap(find.byType(IconButton));
      expect(taps, 1);
    });
  });
}
