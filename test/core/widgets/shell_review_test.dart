import 'package:bravynix_school_erp/core/a11y/reduce_motion.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

/// The painted bar (its glass card), without the padding that lifts it above the keyboard.
Rect _barRect(WidgetTester tester) =>
    tester.getRect(find.descendant(of: find.byType(StickyBottomActions), matching: find.byType(GlassSurface)));

SystemUiOverlayStyle _overlayOf(WidgetTester tester, Finder within) => tester
    .widget<AnnotatedRegion<SystemUiOverlayStyle>>(
      find
          .descendant(
            of: within,
            matching: find.byWidgetPredicate((w) => w is AnnotatedRegion<SystemUiOverlayStyle>),
          )
          .first,
    )
    .value;

void main() {
  group('StickyBottomActions and the keyboard', () {
    Widget screen() => Scaffold(
      body: const Padding(padding: EdgeInsets.all(16), child: TextField()),
      bottomNavigationBar: StickyBottomActions(
        primaryLabel: 'Save',
        onPrimary: () {},
        secondaryLabel: 'Cancel',
        onSecondary: () {},
      ),
    );

    testWidgets('stays above the keyboard and the body still ends above the bar', (tester) async {
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAppScaled(screen());
      final save = tester.getRect(find.text('Save'));
      expect(save.bottom, lessThanOrEqualTo(640 - 300), reason: 'the keyboard covers the bottom 300 px');
      final bar = _barRect(tester);
      expect(bar.bottom, lessThanOrEqualTo(640 - 300));
      expect(tester.getRect(find.byType(TextField)).bottom, lessThanOrEqualTo(bar.top));
    });

    testWidgets('with no keyboard it sits at the bottom of the screen as before', (tester) async {
      await tester.pumpAppScaled(screen());
      expect(_barRect(tester).bottom, 640 - AppSpacing.sm, reason: 'the card floats a small gap above the edge');
    });

    testWidgets('does not add the home indicator gap on top of the keyboard', (tester) async {
      tester.view
        ..viewInsets = const FakeViewPadding(bottom: 300)
        ..viewPadding = const FakeViewPadding(bottom: 34)
        ..padding = FakeViewPadding.zero; // what the engine reports: the keyboard covers the home indicator
      await tester.pumpAppScaled(screen());
      expect(_barRect(tester).bottom, 640 - 300 - AppSpacing.sm);
    });
  });

  group('Status bar style', () {
    testWidgets('AppTopBar asks for dark icons on a transparent bar', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(
          body: Column(children: [AppTopBar(title: 'Home')]),
        ),
      );
      final style = _overlayOf(tester, find.byType(AppTopBar));
      expect(style.statusBarIconBrightness, Brightness.dark);
      expect(style.statusBarColor, Colors.transparent);
    });
  });

  group('reduceMotion', () {
    Future<bool> ask(WidgetTester tester) async {
      late bool result;
      await tester.pumpApp(
        Builder(
          builder: (context) {
            result = reduceMotion(context);
            return const SizedBox();
          },
        ),
      );
      return result;
    }

    testWidgets('is off by default', (tester) async {
      expect(await ask(tester), isFalse);
    });

    testWidgets('is on for Android remove animations', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      expect(await ask(tester), isTrue);
    });

    testWidgets('is on for iOS Reduce Motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      expect(await ask(tester), isTrue);
    });
  });

  group('fitWordScaler', () {
    testWidgets('returns a scale at which the longest word really fits', (tester) async {
      late BuildContext captured;
      await tester.pumpAppScaled(
        Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
        textScale: 3,
      );
      final style = Theme.of(captured).textTheme.titleLarge;
      for (final word in ['Superintendent', 'Administration', 'Examinations']) {
        final scaler = fitWordScaler(captured, word, style, 200);
        expect(measureText(captured, word, style, scaler: scaler), lessThanOrEqualTo(200), reason: word);
      }
    });

    testWidgets('keeps the phone scale when the word already fits', (tester) async {
      late BuildContext captured;
      await tester.pumpAppScaled(
        Builder(
          builder: (context) {
            captured = context;
            return const SizedBox();
          },
        ),
      );
      final scaler = fitWordScaler(captured, 'Home', Theme.of(captured).textTheme.titleLarge, 200);
      expect(scaler, MediaQuery.textScalerOf(captured));
    });
  });
}
