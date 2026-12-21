import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Widget card({VoidCallback? onTap}) => Scaffold(
    body: RowCard(
      onTap: onTap,
      rows: const [
        Text('First', key: Key('first')),
        Text('Second'),
        Text('Third'),
      ],
    ),
  );

  testWidgets('puts every row in one card, with a hairline between rows and none around them', (tester) async {
    await tester.pumpApp(card());
    expect(find.byType(GlassSurface), findsOneWidget);
    expect(find.byType(Divider), findsNWidgets(2));
    expect(tester.getRect(find.text('First')).bottom, lessThan(tester.getRect(find.text('Second')).top));
  });

  testWidgets('a tap on any row does what the card does, and each row speaks as a button', (tester) async {
    final handle = tester.ensureSemantics();
    var taps = 0;
    await tester.pumpApp(card(onTap: () => taps++));
    await tester.tap(find.text('First'));
    await tester.tap(find.text('Third'));
    expect(taps, 2);
    expect(find.bySemanticsLabel('Second'), findsOneWidget);
    expect(tester.getSemantics(find.text('Second')).flagsCollection.isButton, isTrue);
    handle.dispose();
  });

  testWidgets('without onTap the rows are plain', (tester) async {
    await tester.pumpApp(card());
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('a tap for each row: a row with none is no button, and none presses it', (tester) async {
    final handle = tester.ensureSemantics();
    final pressed = <String>[];
    await tester.pumpApp(
      Scaffold(
        body: RowCard(
          rowTaps: [() => pressed.add('first'), null],
          rows: const [Text('First'), Text('Second')],
        ),
      ),
    );
    await tester.tap(find.text('First'));
    await tester.tap(find.text('Second'));
    expect(pressed, ['first']);
    expect(tester.getSemantics(find.text('First')).flagsCollection.isButton, isTrue);
    expect(tester.getSemantics(find.text('Second')).flagsCollection.isButton, isFalse);
    expect(tester.getSemantics(find.text('Second')).getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
    handle.dispose();
  });

  testWidgets('the ink of a pressed row runs the width of the card, not the width inside its padding', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: RowCard(rowTaps: [() {}], rows: const [Text('First')]),
      ),
    );
    expect(tester.getSize(find.byType(RingInkWell)).width, tester.getSize(find.byType(GlassSurface)).width);
  });
}
