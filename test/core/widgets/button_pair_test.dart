import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/button_pair.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

void main() {
  Widget pair({
    String primary = 'Save',
    String? secondary = 'Cancel',
    AppButtonVariant variant = AppButtonVariant.primary,
    double? width,
    IconData? icon,
    bool loading = false,
    void Function()? onPrimary,
  }) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: ButtonPair(
        primaryLabel: primary,
        onPrimary: onPrimary ?? () {},
        primaryIcon: icon,
        primaryLoading: loading,
        primaryVariant: variant,
        secondaryLabel: secondary,
        onSecondary: secondary == null ? null : () {},
        width: width,
      ),
    ),
  );

  testWidgets('is one full-width primary button when there is no secondary', (tester) async {
    await tester.pumpAppScaled(pair(secondary: null), size: const Size(360, 640));
    expect(find.byType(AppButton), findsOneWidget);
    expect(tester.getSize(find.byType(AppButton)).width, 360 - 32);
  });

  testWidgets('puts the secondary first beside the primary, of the same width', (tester) async {
    await tester.pumpAppScaled(pair(), size: const Size(360, 640));
    final secondary = tester.getRect(find.widgetWithText(OutlinedButton, 'Cancel'));
    final primary = tester.getRect(find.widgetWithText(FilledButton, 'Save'));
    expect(secondary.top, primary.top);
    expect(secondary.left, lessThan(primary.left));
    expect(secondary.width, primary.width);
  });

  testWidgets('stacks them, primary on top, at a large text size', (tester) async {
    await tester.pumpAppScaled(pair(), textScale: 2);
    final secondary = tester.getRect(find.widgetWithText(OutlinedButton, 'Cancel'));
    final primary = tester.getRect(find.widgetWithText(FilledButton, 'Save'));
    expect(primary.bottom, lessThanOrEqualTo(secondary.top));
    expect(primary.width, secondary.width);
  });

  testWidgets('takes the width it is told, without asking for room', (tester) async {
    await tester.pumpAppScaled(pair(width: 120), size: const Size(360, 640));
    // 120 px cannot hold two labels at 16 px each side: they stack.
    final secondary = tester.getRect(find.widgetWithText(OutlinedButton, 'Cancel'));
    final primary = tester.getRect(find.widgetWithText(FilledButton, 'Save'));
    expect(primary.bottom, lessThanOrEqualTo(secondary.top));
  });

  testWidgets('an icon on the primary takes room: it stacks where the same label without one fits beside', (
    tester,
  ) async {
    await tester.pumpAppScaled(pair(secondary: 'No', width: 220), size: const Size(360, 640));
    final plain = (
      tester.getRect(find.widgetWithText(OutlinedButton, 'No')),
      tester.getRect(find.widgetWithText(FilledButton, 'Save')),
    );
    expect(plain.$1.top, plain.$2.top, reason: 'side by side without an icon');
    await tester.pumpAppScaled(
      pair(secondary: 'No', width: 220, icon: Icons.check),
      size: const Size(360, 640),
    );
    final withIcon = (
      tester.getRect(find.widgetWithText(OutlinedButton, 'No')),
      tester.getRect(find.widgetWithText(FilledButton, 'Save')),
    );
    expect(withIcon.$2.bottom, lessThanOrEqualTo(withIcon.$1.top), reason: 'stacked with an icon');
  });

  testWidgets('a danger primary is the red button', (tester) async {
    await tester.pumpAppScaled(pair(variant: AppButtonVariant.danger), size: const Size(360, 640));
    final material = find
        .descendant(of: find.widgetWithText(FilledButton, 'Save'), matching: find.byType(Material))
        .first;
    expect(tester.widget<Material>(material).color, AppColors.error);
  });

  testWidgets('the primary taps, and waits while it loads', (tester) async {
    var taps = 0;
    await tester.pumpAppScaled(pair(onPrimary: () => taps += 1), size: const Size(360, 640));
    await tester.tap(find.text('Save'));
    expect(taps, 1);
    await tester.pumpAppScaled(pair(onPrimary: () => taps += 1, loading: true), size: const Size(360, 640));
    await tester.tap(find.byType(FilledButton));
    expect(taps, 1);
  });

  testWidgets('breaks no word at 300% text on a 320 px phone', (tester) async {
    await loadAppFont();
    await tester.pumpAppScaled(
      pair(primary: 'Confirm and submit'),
      textScale: 3,
      size: const Size(320, 800),
    );
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 32 - 32), isEmpty);
  });
}
