import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

void main() {
  const amount = Text('Pending ₹12,000');

  // As a list draws it: between the page margins, with the chevron.
  Future<void> pumpRow(WidgetTester tester, String name, {double textScale = 1, Widget? under}) => tester.pumpAppScaled(
    Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          PersonListTile(
            name: name,
            subtitle: 'Roll 4',
            trailing: amount,
            trailingUnder: under,
            inset: PersonListTile.cardInset,
            onTap: () {},
          ),
        ],
      ),
    ),
    textScale: textScale,
    size: const Size(360, 640),
  );

  testWidgets('keeps the trailing widget beside a name whose words fit', (tester) async {
    await loadAppFont();
    await pumpRow(tester, 'Asha Rao');

    final name = tester.getRect(find.text('Asha Rao'));
    final trailing = tester.getRect(find.byWidget(amount));
    expect(trailing.left, greaterThan(name.right));
    expect(trailing.top, lessThan(tester.getRect(find.text('Roll 4')).bottom));
  });

  testWidgets('puts it under the name rather than break a long name in half', (tester) async {
    await loadAppFont();
    await pumpRow(tester, 'Ravi Venkataraghavan');

    expect(tester.getRect(find.byWidget(amount)).top, greaterThanOrEqualTo(tester.getRect(find.text('Roll 4')).bottom));
    expect(clippedParagraphs(tester, within: find.byType(PersonListTile)), isEmpty);
    // The surname is one box: all of it on one line.
    final paragraph = tester.renderObject<RenderParagraph>(find.text('Ravi Venkataraghavan'));
    final surname = paragraph.getBoxesForSelection(const TextSelection(baseOffset: 5, extentOffset: 20));
    expect(surname, hasLength(1));
  });

  testWidgets('gives the trailing widget the least width it asks for, and moves it under a name that leaves less', (
    tester,
  ) async {
    const wide = SizedBox(key: Key('wide'), width: 500, height: 10);
    await loadAppFont();
    Future<void> pump(String name, double least, {String? subtitle}) => tester.pumpAppScaled(
      Scaffold(
        body: ListView(
          children: [
            PersonListTile(name: name, subtitle: subtitle, onTap: () {}, trailing: wide, trailingMinWidth: least),
          ],
        ),
      ),
      size: const Size(360, 640),
    );
    final trailing = find.byKey(const Key('wide'));

    // More than half the row, beside a name that still fits what is left.
    await pump('Asha', 180);
    expect(tester.getSize(trailing).width, 180);
    expect(tester.getRect(trailing).left, greaterThan(tester.getRect(find.text('Asha')).right));

    await pump('Venkataraghavan', 180);
    expect(tester.getRect(trailing).top, greaterThanOrEqualTo(tester.getRect(find.text('Venkataraghavan')).bottom));

    // A word of the line under the name that would not fit what is left moves it under too.
    await pump('Asha', 180, subtitle: 'ADM-2026-0012-000345');
    expect(
      tester.getRect(trailing).top,
      greaterThanOrEqualTo(tester.getRect(find.text('ADM-2026-0012-000345')).bottom),
    );
  });

  testWidgets('puts it under even a short name once the text is well above the default', (tester) async {
    await loadAppFont();
    await pumpRow(tester, 'Asha Rao', textScale: 1.4);

    expect(tester.getRect(find.byWidget(amount)).top, greaterThanOrEqualTo(tester.getRect(find.text('Roll 4')).bottom));
  });

  testWidgets('draws the one made for under the name there, and only there', (tester) async {
    const below = Text('Below');
    await loadAppFont();
    await pumpRow(tester, 'Asha Rao', under: below);
    expect(find.byWidget(amount), findsOneWidget);
    expect(find.byWidget(below), findsNothing);

    await pumpRow(tester, 'Ravi Venkataraghavan', under: below);
    expect(find.byWidget(below), findsOneWidget);
    expect(find.byWidget(amount), findsNothing);
  });
}
