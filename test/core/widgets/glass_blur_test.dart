import 'dart:ui';

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/contrast.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('GlassBlur', () {
    testWidgets('blurs what is behind it under the glass fill, inside its corners', (tester) async {
      const radius = BorderRadius.vertical(top: Radius.circular(28));
      await tester.pumpApp(
        const Scaffold(
          body: GlassBlur(borderRadius: radius, child: Text('Sheet')),
        ),
      );
      final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
      expect(filter.filter, ImageFilter.blur(sigmaX: 20, sigmaY: 20));
      expect(tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius, radius);
      final fill = tester.widget<ColoredBox>(
        find.descendant(of: find.byType(BackdropFilter), matching: find.byType(ColoredBox)),
      );
      expect(fill.color, GlassTokens.forAccent(AppAccent.defaultAccent).blurFill);
      expect(find.text('Sheet'), findsOneWidget);
    });

    test('the fill keeps hints, warnings and outlines readable over the dimmed page and over a dark photo', () {
      final fill = GlassTokens.forAccent(AppAccent.defaultAccent).blurFill;
      // What the blur takes in: the sheet's barrier is black at 54%, over a white page or over black.
      const barrier = Color(0x8A000000);
      for (final behind in [AppColors.surface, Colors.black]) {
        final scrimmed = Color.alphaBlend(barrier, behind);
        final seen = Color.alphaBlend(fill, scrimmed);
        expect(contrast(AppColors.inkTertiary, seen), greaterThanOrEqualTo(4.5), reason: 'hints on $behind');
        expect(contrast(AppColors.warning, seen), greaterThanOrEqualTo(4.5), reason: 'warnings on $behind');
        expect(contrast(AppColors.fieldBorder, seen), greaterThanOrEqualTo(3), reason: 'outlines on $behind');
      }
    });

    testWidgets('is plain opaque white, with no blur, under High contrast', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(highContrast: true),
            child: Scaffold(body: GlassBlur(child: Text('Sheet'))),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
      final fill = tester.widget<ColoredBox>(
        find.ancestor(of: find.text('Sheet'), matching: find.byType(ColoredBox)).first,
      );
      expect(fill.color, AppColors.surface);
      expect(fill.color.a, 1);
    });
  });
}
