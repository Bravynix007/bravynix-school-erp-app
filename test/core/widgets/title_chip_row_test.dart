import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/title_chip_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  Widget row({required double width, double minWidth = 60, bool chip = true}) => Scaffold(
    body: Align(
      alignment: Alignment.topLeft,
      child: SizedBox(
        width: width,
        child: TitleChipRow(
          title: const Text('Title', key: Key('title')),
          titleMinWidth: minWidth,
          chip: chip ? const StatusChip(label: 'Submitted', tone: StatusTone.success) : null,
        ),
      ),
    ),
  );

  testWidgets('puts the chip at the end of the title’s row where there is room for both', (tester) async {
    await tester.pumpApp(row(width: 400));
    expect(tester.getRect(find.byType(StatusChip)).right, closeTo(400, 0.5));
    expect(
      tester.getRect(find.byType(StatusChip)).top,
      lessThan(tester.getRect(find.byKey(const Key('title'))).bottom),
    );
  });

  testWidgets('puts it under the title when the title would have too little left', (tester) async {
    await tester.pumpApp(row(width: 400, minWidth: 380));
    expect(
      tester.getRect(find.byType(StatusChip)).top,
      greaterThanOrEqualTo(tester.getRect(find.byKey(const Key('title'))).bottom),
    );
    expect(tester.getRect(find.byType(StatusChip)).left, tester.getRect(find.byKey(const Key('title'))).left);
  });

  testWidgets('gives the title the whole row when there is no chip', (tester) async {
    await tester.pumpApp(row(width: 400, chip: false));
    expect(find.byType(StatusChip), findsNothing);
    expect(find.byKey(const Key('title')), findsOneWidget);
  });
}
