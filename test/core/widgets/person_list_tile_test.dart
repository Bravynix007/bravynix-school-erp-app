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

  testWidgets('puts it under the name rather than split a word of it that must stay whole', (tester) async {
    const long = 'Pending ₹1,37,000.00';
    await loadAppFont();
    Future<void> pump(({String text, TextStyle? style})? words) => tester.pumpAppScaled(
      Scaffold(
        body: ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          children: [
            PersonListTile(
              name: 'Asha Rao',
              inset: PersonListTile.cardInset,
              onTap: () {},
              trailing: const Text(long),
              trailingWords: words,
            ),
          ],
        ),
      ),
      textScale: 1.2,
    );

    await pump(null);
    expect(tester.getRect(find.text(long)).left, greaterThan(tester.getRect(find.text('Asha Rao')).right));

    await pump((text: long, style: null));
    expect(tester.getRect(find.text(long)).top, greaterThanOrEqualTo(tester.getRect(find.text('Asha Rao')).bottom));
    expect(clippedParagraphs(tester, within: find.byType(PersonListTile)), isEmpty);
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
