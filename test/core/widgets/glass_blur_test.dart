import 'dart:ui';

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  group('GlassBlur', () {
    testWidgets('blurs what is behind it under the glass fill, inside its corners', (tester) async {
      const radius = BorderRadius.vertical(top: Radius.circular(28));
      await tester.pumpApp(
        const Scaffold(
          body: GlassBlur(borderRadius: radius, sigma: 12, child: Text('Sheet')),
        ),
      );
      final filter = tester.widget<BackdropFilter>(find.byType(BackdropFilter));
      expect(filter.filter, ImageFilter.blur(sigmaX: 12, sigmaY: 12));
      expect(tester.widget<ClipRRect>(find.byType(ClipRRect)).borderRadius, radius);
      final fill = tester.widget<ColoredBox>(
        find.descendant(of: find.byType(BackdropFilter), matching: find.byType(ColoredBox)),
      );
      expect(fill.color, GlassTokens.forAccent(AppAccent.defaultAccent).fillStart);
      expect(find.text('Sheet'), findsOneWidget);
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
