import 'package:bravynix_school_erp/core/widgets/count_up.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Widget figure(StatCount count, String text) => Scaffold(
    body: Center(
      child: CountUp(count: count, text: text),
    ),
  );

  String shown(WidgetTester tester) => tester.widget<Text>(find.byType(Text)).data!;

  group('StatCount', () {
    test('counts of things are written the Indian way', () {
      expect(const StatCount.of(124500).format(124500), '1,24,500');
      expect(const StatCount.of(124500).format(7), '7');
    });

    test('an amount counts in whole rupees and is written as the tiles write it', () {
      final count = StatCount.rupees('124500.75')!;
      expect(count.to, 124500);
      expect(count.format(124500), '₹1,24,500');
      expect(count.format(99), '₹99');
    });

    test('something that is not an amount does not count', () {
      expect(StatCount.rupees('lots'), isNull);
    });
  });

  group('CountUp', () {
    testWidgets('counts up from 0 and ends on the figure it was given', (tester) async {
      await tester.pumpApp(figure(const StatCount.of(1240), '1,240'));
      expect(shown(tester), '0');
      await tester.pump(const Duration(milliseconds: 350));
      final middle = shown(tester);
      expect(middle, isNot(anyOf('0', '1,240')));
      await tester.pump(const Duration(milliseconds: 400));
      expect(shown(tester), '1,240');
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('slows down towards the end: more than half is counted in the first half of the time', (tester) async {
      await tester.pumpApp(figure(const StatCount.of(1000), '1000'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(int.parse(shown(tester)), greaterThan(500));
    });

    testWidgets('ends on the text given, whatever the count would write', (tester) async {
      await tester.pumpApp(figure(StatCount(50, (n) => 'about $n'), '₹50 (exact: 50.40)'));
      await tester.pumpAndSettle();
      expect(shown(tester), '₹50 (exact: 50.40)');
    });

    testWidgets('counts from the old figure to the new one, and not from 0 again', (tester) async {
      await tester.pumpApp(figure(const StatCount.of(1000), '1,000'));
      await tester.pumpAndSettle();
      await tester.pumpApp(figure(const StatCount.of(1100), '1,100'));
      await tester.pump(const Duration(milliseconds: 100));
      expect(int.parse(shown(tester).replaceAll(',', '')), allOf(greaterThan(1000), lessThan(1100)));
      await tester.pumpAndSettle();
      expect(shown(tester), '1,100');
    });

    testWidgets('a screen reader hears the figure, never a number on the way', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(figure(const StatCount.of(1240), '1,240'));
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.bySemanticsLabel('1,240'), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp(r'^\d+$')), findsNothing);
      handle.dispose();
    });

    testWidgets('is the figure at once under Reduce motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await tester.pumpApp(figure(const StatCount.of(1240), '1,240'));
      expect(shown(tester), '1,240');
      expect(tester.hasRunningAnimations, isFalse);
    });

    testWidgets('is the figure at once when the system turns animations off', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: figure(const StatCount.of(1240), '1,240'),
          ),
        ),
      );
      expect(shown(tester), '1,240');
    });
  });

  group('StatTile', () {
    testWidgets('counts its figure when it is given a count, and shows it as it is when not', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Column(
            children: [
              StatTile(label: 'Staff', value: '86', count: StatCount.of(86)),
              StatTile(label: 'Plain', value: '12'),
            ],
          ),
        ),
      );
      expect(find.text('12'), findsOneWidget, reason: 'a figure without a count is not animated');
      expect(find.text('86'), findsNothing, reason: 'the counted one starts from 0');
      await tester.pumpAndSettle();
      expect(find.text('86'), findsOneWidget);
    });

    testWidgets('a hero counts too', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: StatTile.hero(label: 'Students', value: '1,240', count: StatCount.of(1240)),
        ),
      );
      expect(find.text('1,240'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.text('1,240'), findsOneWidget);
    });
  });
}
