import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/switcher_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  const options = ['a', 'b', 'c'];

  Widget card({
    List<String> shown = options,
    String selected = 'b',
    ValueChanged<String>? onSelected,
    Widget Function(String option)? leadingOf,
    bool chip = false,
    String Function(String option)? titleOf,
  }) => Scaffold(
    body: SwitcherCard<String>(
      options: shown,
      selected: selected,
      idOf: (option) => option,
      titleOf: titleOf ?? (option) => 'Option $option',
      chip: chip,
      leadingOf: leadingOf,
      hint: 'Change',
      sheetTitle: 'Pick one',
      optionKeyPrefix: 'switch.option',
      onSelected: onSelected ?? (_) {},
    ),
  );

  testWidgets('the open sheet marks the selected option and no other', (tester) async {
    await tester.pumpApp(card());
    await tester.tap(find.text('Option b'));
    await tester.pumpAndSettle();
    Finder mark(String id, IconData icon) =>
        find.descendant(of: find.byKey(ValueKey('switch.option.$id')), matching: find.byIcon(icon));
    expect(mark('b', Icons.radio_button_checked), findsOneWidget);
    expect(mark('a', Icons.radio_button_unchecked), findsOneWidget);
    expect(mark('c', Icons.radio_button_unchecked), findsOneWidget);
    expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
  });

  testWidgets('picking another option reports it, and picking the current one does not', (tester) async {
    final picked = <String>[];
    await tester.pumpApp(card(onSelected: picked.add));
    await tester.tap(find.text('Option b'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('switch.option.b')));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
    await tester.tap(find.text('Option b'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('switch.option.c')));
    await tester.pumpAndSettle();
    expect(picked, ['c']);
  });

  testWidgets('with one option the card only names it, with no hint to tap', (tester) async {
    await tester.pumpApp(card(shown: const ['b']));
    expect(find.text('Option b'), findsOneWidget);
    expect(find.text('Change'), findsNothing);
  });

  group('a picture before the name', () {
    Widget picture(String option) => Icon(Icons.school, key: ValueKey('picture.$option'));

    testWidgets('shows the one of the selected option, and none of the others', (tester) async {
      await tester.pumpApp(card(leadingOf: picture));
      expect(find.byKey(const ValueKey('picture.b')), findsOneWidget);
      expect(find.byKey(const ValueKey('picture.a')), findsNothing);
      expect(find.text('Option b'), findsOneWidget);
    });

    testWidgets('is not read out, as the name beside it says all there is to say', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        card(
          leadingOf: (option) => Semantics(label: 'Picture of $option', child: picture(option)),
        ),
      );
      expect(find.bySemanticsLabel('Picture of b'), findsNothing);
      expect(find.byKey(const ValueKey('picture.b')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('is left out at the largest text size, which leaves the room to the words', (tester) async {
      await tester.pumpAppScaled(card(leadingOf: picture), textScale: 2);
      expect(find.byKey(const ValueKey('picture.b')), findsNothing);
      expect(find.text('Option b'), findsOneWidget);
    });
  });

  group('as a chip', () {
    testWidgets('names the selected option on one pill, with a chevron when there is something to switch to', (
      tester,
    ) async {
      await tester.pumpApp(card(chip: true));
      expect(find.text('Option b'), findsOneWidget);
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
      expect(find.text('Change'), findsNothing, reason: 'a pill has no hint line');
      expect(tester.getSize(find.byType(AppCard)).height, greaterThanOrEqualTo(48));
    });

    testWidgets('opens the same sheet, and reports the one picked', (tester) async {
      final picked = <String>[];
      await tester.pumpApp(card(chip: true, onSelected: picked.add));
      await tester.tap(find.text('Option b'));
      await tester.pumpAndSettle();
      expect(find.text('Pick one'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('switch.option.c')));
      await tester.pumpAndSettle();
      expect(picked, ['c']);
    });

    testWidgets('speaks as a button with its hint when it switches, and as a heading when it does not', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(card(chip: true));
      final node = tester.getSemantics(find.bySemanticsLabel('Option b'));
      expect(node.flagsCollection.isButton, isTrue);
      expect(node.hint, 'Change');

      await tester.pumpApp(card(chip: true, shown: const ['b']));
      expect(find.byIcon(Icons.expand_more), findsNothing);
      expect(tester.getSemantics(find.bySemanticsLabel('Option b')).flagsCollection.isHeader, isTrue);
      expect(tester.getSemantics(find.bySemanticsLabel('Option b')).flagsCollection.isButton, isFalse);
      handle.dispose();
    });

    testWidgets('keeps a long name to one line, cut with dots, and still names it whole to a screen reader', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      const name = 'Green Valley International Residential School';
      for (final scale in [1.0, 2.0]) {
        await tester.pumpAppScaled(card(chip: true, titleOf: (_) => name), textScale: scale);
        expect(tester.takeException(), isNull);
        final text = tester.widget<Text>(find.text(name));
        expect((text.maxLines, text.overflow), (1, TextOverflow.ellipsis));
        expect(find.bySemanticsLabel(name), findsOneWidget);
        expect(tester.getSize(find.byType(AppCard)).height, lessThan(100), reason: 'one line at ${scale}x');
      }
      handle.dispose();
    });

    testWidgets('shows the picture before the name, and drops it at the largest text size', (tester) async {
      Widget picture(String option) => Icon(Icons.school, key: ValueKey('picture.$option'));
      await tester.pumpApp(card(chip: true, leadingOf: picture));
      expect(find.byKey(const ValueKey('picture.b')), findsOneWidget);
      await tester.pumpAppScaled(card(chip: true, leadingOf: picture), textScale: 2);
      expect(find.byKey(const ValueKey('picture.b')), findsNothing);
    });
  });
}
