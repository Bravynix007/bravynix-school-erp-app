import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/glass_back_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/contrast.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('is a white disc with a hairline, at least 48 px, that reports the tap', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      Scaffold(
        body: Center(
          child: GlassBackButton(onPressed: () => taps += 1, tooltip: 'Back'),
        ),
      ),
    );
    final size = tester.getSize(find.byType(GlassBackButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, size.width, reason: 'a disc, not a pill');
    final disc = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(GlassBackButton), matching: find.byType(DecoratedBox)).first,
    );
    final shape = disc.decoration as ShapeDecoration;
    expect(shape.color, AppColors.surface);
    expect(shape.shape, const CircleBorder(side: BorderSide(color: AppColors.border)));
    await tester.tap(find.byTooltip('Back'));
    expect(taps, 1);
  });

  testWidgets('the tooltip is its spoken name, and the icon can be a cross', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      Scaffold(
        body: Center(
          child: GlassBackButton(onPressed: () {}, tooltip: 'Close', icon: Icons.close),
        ),
      ),
    );
    expect(find.byIcon(Icons.close), findsOneWidget);
    expect(find.byIcon(Icons.arrow_back), findsNothing);
    expect(
      tester.getSemantics(find.byTooltip('Close')),
      isSemantics(tooltip: 'Close', isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('the arrow is readable on the white disc', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: Center(
          child: GlassBackButton(onPressed: () {}, tooltip: 'Back'),
        ),
      ),
    );
    final icon = tester.widget<Icon>(find.byIcon(Icons.arrow_back));
    final colour = icon.color ?? IconTheme.of(tester.element(find.byIcon(Icons.arrow_back))).color!;
    expect(contrast(colour, AppColors.surface), greaterThanOrEqualTo(3), reason: 'WCAG 1.4.11 for a symbol');
  });

  testWidgets('with no handler it is shut: a tap does nothing and it is announced as disabled', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(
      const Scaffold(
        body: Center(child: GlassBackButton(onPressed: null, tooltip: 'Back')),
      ),
    );
    expect(tester.widget<IconButton>(find.byType(IconButton)).onPressed, isNull);
    expect(
      tester.getSemantics(find.byTooltip('Back')),
      isSemantics(tooltip: 'Back', isButton: true, isEnabled: false, hasEnabledState: true),
    );
    handle.dispose();
  });
}
