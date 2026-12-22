import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('opened from a tab, the sheet covers the navigation bar around the tab', (tester) async {
    var navTaps = 0;
    await tester.pumpApp(
      Scaffold(
        // A tab has a navigator of its own, inside the shell that draws the bar.
        body: Navigator(
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (context) => Center(
              child: TextButton(
                onPressed: () => showAppBottomSheet<void>(
                  context: context,
                  title: 'Choose',
                  builder: (_) => const Text('In the sheet'),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
        bottomNavigationBar: SizedBox(
          height: 64,
          child: TextButton(onPressed: () => navTaps++, child: const Text('Profile')),
        ),
      ),
    );
    final bar = tester.getCenter(find.text('Profile'));
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('In the sheet'), findsOneWidget);

    await tester.tapAt(bar);
    await tester.pumpAndSettle();
    expect(navTaps, 0);
  });
}
