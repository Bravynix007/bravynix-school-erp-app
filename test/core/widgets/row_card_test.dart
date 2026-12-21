import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:flutter/material.dart';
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

  group('SliverRowCard', () {
    Widget sliverCard({int rows = 3}) => Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverRowCard(
            itemCount: rows,
            rowBuilder: (_, i) => SizedBox(height: 40, child: Text('Row $i')),
          ),
        ],
      ),
    );

    testWidgets('has a hairline between rows and none after the last', (tester) async {
      await tester.pumpApp(sliverCard());
      expect(find.byType(Divider), findsNWidgets(2));
      for (final (above, below) in [('Row 0', 'Row 1'), ('Row 1', 'Row 2')]) {
        final line = tester.getRect(find.byType(Divider).at(above == 'Row 0' ? 0 : 1));
        expect(line.top, greaterThan(tester.getRect(find.text(above)).bottom));
        expect(line.bottom, lessThan(tester.getRect(find.text(below)).top));
      }
      expect(find.byType(Divider).evaluate().length, 2);
      expect(tester.getRect(find.byType(Divider).last).top, lessThan(tester.getRect(find.text('Row 2')).top));
    });

    testWidgets('puts each row on its own transparent Material, inside the card, so its ink shows above the glass', (
      tester,
    ) async {
      await tester.pumpApp(sliverCard());
      for (var i = 0; i < 3; i++) {
        final nearest = find.ancestor(of: find.text('Row $i'), matching: find.byType(Material)).first;
        expect(tester.widget<Material>(nearest).type, MaterialType.transparency);
        expect(
          find.descendant(of: find.byType(SliverRowCard), matching: find.byWidget(tester.widget(nearest))),
          findsOneWidget,
          reason: 'row $i has its Material inside the card',
        );
      }
    });

    testWidgets('gives each row the room of a row of a RowCard', (tester) async {
      await tester.pumpApp(sliverCard(rows: 1));
      final row = tester.getRect(find.ancestor(of: find.text('Row 0'), matching: find.byType(Material)).first);
      expect(row.height, 40 + 2 * AppSpacing.sm);
    });
  });
}
