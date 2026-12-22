import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/split_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Finder segment(Color color) => find.byWidgetPredicate((w) => w is ColoredBox && w.color == color);

  Future<void> pump(WidgetTester tester, List<SplitSegment> segments) => tester.pumpApp(
    Scaffold(
      body: Center(
        child: SizedBox(
          width: 302,
          child: SplitBar(segments: segments, semanticLabel: '3 new, 1 visited'),
        ),
      ),
    ),
  );

  testWidgets('draws each share as tall as the bar, in its colour, as wide as its count', (tester) async {
    await pump(tester, const [
      SplitSegment(value: 3, color: AppColors.success),
      SplitSegment(value: 0, color: AppColors.error),
      SplitSegment(value: 1, color: AppColors.warning),
    ]);
    // The 2 px gap comes off the 302, and the rest is shared three to one.
    expect(tester.getSize(segment(AppColors.success)), const Size(225, 8));
    expect(tester.getSize(segment(AppColors.warning)), const Size(75, 8));
    expect(segment(AppColors.error), findsNothing);
  });

  testWidgets('with nothing to share is the empty track', (tester) async {
    await pump(tester, const [SplitSegment(value: 0, color: AppColors.success)]);
    expect(tester.getSize(segment(AppColors.sunken)), const Size(302, 8));
    expect(segment(AppColors.success), findsNothing);
  });

  testWidgets('is read as its words', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const [SplitSegment(value: 3, color: AppColors.success)]);
    expect(find.bySemanticsLabel('3 new, 1 visited'), findsOneWidget);
    handle.dispose();
  });
}
