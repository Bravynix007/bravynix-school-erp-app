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
}
