import 'dart:math' as math;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pump(WidgetTester tester, AppAccent accent) => tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(accent: accent),
      home: const AuroraBackdrop(child: Text('Tab')),
    ),
  );

  List<RadialGradient> lights(WidgetTester tester) => tester
      .widgetList<DecoratedBox>(find.descendant(of: find.byType(AuroraBackdrop), matching: find.byType(DecoratedBox)))
      .map((box) => (box.decoration as BoxDecoration).gradient)
      .whereType<RadialGradient>()
      .toList();

  for (final accent in AppAccent.values) {
    testWidgets('${accent.label}: three soft lights, the first the accent, over the page colour', (tester) async {
      await pump(tester, accent);
      final found = lights(tester);
      expect(found, hasLength(3));
      expect(found[0].colors.first.toARGB32(), accent.primary.withValues(alpha: 0.3).toARGB32());
      expect(found[1].colors.first.toARGB32(), AppColors.info.withValues(alpha: 0.14).toARGB32());
      expect(found[2].colors.first.toARGB32(), AppColors.warning.withValues(alpha: 0.08).toARGB32());
      for (final light in found) {
        expect(light.colors.last.a, 0, reason: 'each light fades to nothing, not to grey');
      }
      final page = tester.widget<ColoredBox>(
        find.descendant(of: find.byType(AuroraBackdrop), matching: find.byType(ColoredBox)).first,
      );
      expect(page.color, accent.canvas);
      expect(find.text('Tab'), findsOneWidget);
    });
  }

  testWidgets('the lights are painted once: they sit in their own layer, apart from the scrolling tab', (tester) async {
    await pump(tester, AppAccent.teal);
    expect(
      find.descendant(of: find.byType(AuroraBackdrop), matching: find.byType(RepaintBoundary)),
      findsWidgets,
    );
    final boundary = find.ancestor(of: find.byType(DecoratedBox).first, matching: find.byType(RepaintBoundary)).first;
    expect(find.descendant(of: boundary, matching: find.text('Tab')), findsNothing);
  });

  group('TopGlow', () {
    Future<void> pumpGlow(WidgetTester tester, {AppAccent accent = AppAccent.teal, double? height}) =>
        tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(accent: accent),
            home: Scaffold(
              body: Align(
                alignment: Alignment.topCenter,
                child: height == null ? const TopGlow() : TopGlow(height: height),
              ),
            ),
          ),
        );

    List<RadialGradient> glowLights(WidgetTester tester) => tester
        .widgetList<DecoratedBox>(find.descendant(of: find.byType(TopGlow), matching: find.byType(DecoratedBox)))
        .map((box) => (box.decoration as BoxDecoration).gradient)
        .whereType<RadialGradient>()
        .toList();

    for (final accent in AppAccent.values) {
      testWidgets('${accent.label}: the accent from the top left and a cool blue from the top right, each to nothing', (
        tester,
      ) async {
        await pumpGlow(tester, accent: accent);
        final found = glowLights(tester);
        expect(found, hasLength(2));
        expect(found[0].center, Alignment.topLeft);
        expect(found[0].colors.first.toARGB32(), accent.primary.withValues(alpha: 0.3).toARGB32());
        expect(found[1].center, Alignment.topRight);
        expect(found[1].colors.first.toARGB32(), AppColors.info.withValues(alpha: 0.18).toARGB32());
        for (final light in found) {
          expect(light.colors.last.a, 0, reason: 'each light fades to nothing, not to grey');
        }
      });
    }

    testWidgets('neither light reaches past the bottom edge, so there is no hard line where the glow ends', (
      tester,
    ) async {
      for (final height in [260.0, 180.0]) {
        await pumpGlow(tester, height: height);
        final size = tester.getSize(find.byType(TopGlow));
        expect(size.height, height);
        for (final light in glowLights(tester)) {
          // A radial gradient's radius is a share of the box's shorter side.
          final reach = light.radius * math.min(size.width, size.height);
          expect(reach, lessThanOrEqualTo(height));
        }
      }
    });

    testWidgets('is only light: it takes no taps, says nothing to a screen reader and paints in its own layer', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Stack(
              children: [
                const TopGlow(),
                Positioned.fill(
                  child: GestureDetector(behavior: HitTestBehavior.translucent, onTap: () => taps += 1),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tapAt(const Offset(40, 40));
      expect(taps, 1);
      expect(find.descendant(of: find.byType(TopGlow), matching: find.byType(ExcludeSemantics)), findsWidgets);
      expect(find.descendant(of: find.byType(TopGlow), matching: find.byType(RepaintBoundary)), findsWidgets);
      handle.dispose();
    });
  });
}
