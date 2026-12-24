import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Opens the Profile tab of the signed-in app, from the navigation under every tab.
Future<void> openProfileTab(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Profile'));
  await tester.pumpAndSettle();
}

/// Logs out the way a person does: Profile tab, then the last row.
Future<void> logOutFromProfile(WidgetTester tester) async {
  await openProfileTab(tester);
  final logOut = find.byKey(const Key('profile.logOut'));
  // To the end of the page, where the last row is clear of the navigation over it.
  final page = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
  page.jumpTo(page.maxScrollExtent);
  await tester.pumpAndSettle();
  await tester.tap(logOut);
}
