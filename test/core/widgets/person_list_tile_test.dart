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
  Future<void> pumpRow(WidgetTester tester, String name) => tester.pumpAppScaled(
    Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          PersonListTile(
            name: name,
            subtitle: 'Roll 4',
            trailing: amount,
            inset: PersonListTile.cardInset,
            onTap: () {},
          ),
        ],
      ),
    ),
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
}
