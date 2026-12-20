import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_bar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Finder glassFade() => find.ancestor(of: find.byType(GlassBlur), matching: find.byType(AnimatedOpacity));

  group('GlassBar', () {
    testWidgets('draws the glass with a hairline at its foot, and keeps the row clear of the status bar', (
      tester,
    ) async {
      await tester.pumpApp(
        const MediaQuery(
          data: MediaQueryData(padding: EdgeInsets.only(top: 40)),
          child: Scaffold(
            body: Align(
              alignment: Alignment.topCenter,
              child: GlassBar(child: Text('Row')),
            ),
          ),
        ),
      );
      expect(tester.widget<AnimatedOpacity>(glassFade()).opacity, 1);
      expect(find.byType(BackdropFilter), findsOneWidget);
      final foot = tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(BackdropFilter), matching: find.byType(DecoratedBox)),
      );
      expect(
        foot.decoration,
        const BoxDecoration(
          border: Border(bottom: BorderSide(color: AppColors.divider)),
        ),
      );
      expect(tester.getSize(find.byType(GlassBar)).height, 40 + AppTopBar.height);
      expect(tester.getTopLeft(find.text('Row')).dy, greaterThanOrEqualTo(40));
    });

    testWidgets('is clear, with the row still on show, until it is frosted, and the glass fades without a tap', (
      tester,
    ) async {
      Future<void> pumpBar({required bool frosted}) => tester.pumpApp(
        Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: GlassBar(
              frosted: frosted,
              child: TextButton(onPressed: () {}, child: const Text('Row')),
            ),
          ),
        ),
      );
      await pumpBar(frosted: false);
      expect(tester.widget<AnimatedOpacity>(glassFade()).opacity, 0);
      expect(find.text('Row'), findsOneWidget);

      await pumpBar(frosted: true);
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.widget<AnimatedOpacity>(glassFade()).duration, const Duration(milliseconds: 200));
      expect(tester.widget<AnimatedOpacity>(glassFade()).opacity, 1);
    });

    testWidgets('lets a tap on the glass through to the page under it, and the row still takes its own', (
      tester,
    ) async {
      var page = 0;
      var row = 0;
      await tester.pumpApp(
        Scaffold(
          body: Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => page++),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: GlassBar(
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(onPressed: () => row++, child: const Text('Row')),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
      await tester.tapAt(const Offset(20, 20));
      await tester.tap(find.text('Row'));
      expect((page, row), (1, 1));
    });

    testWidgets('sets the status bar icons dark over the light page, clear or frosted', (tester) async {
      for (final frosted in [false, true]) {
        await tester.pumpApp(
          Scaffold(
            body: GlassBar(frosted: frosted, child: const Text('Row')),
          ),
        );
        final region = tester.widget<AnnotatedRegion<SystemUiOverlayStyle>>(
          find.descendant(of: find.byType(GlassBar), matching: find.byType(AnnotatedRegion<SystemUiOverlayStyle>)),
        );
        expect(region.value.statusBarIconBrightness, Brightness.dark);
        expect(region.value.statusBarColor, Colors.transparent);
      }
    });

    testWidgets('changes at once under Reduce motion', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(disableAnimations: true),
            child: Scaffold(body: GlassBar(child: Text('Row'))),
          ),
        ),
      );
      expect(tester.widget<AnimatedOpacity>(glassFade()).duration, Duration.zero);
    });

    testWidgets('grows with the text, so large text is not cut', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Align(
            alignment: Alignment.topCenter,
            child: GlassBar(child: SizedBox(height: 90, child: Text('Row'))),
          ),
        ),
      );
      expect(tester.getSize(find.byType(GlassBar)).height, 90);
    });
  });
}
