import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'pump_app.dart';

/// Pumps [home] on a tall phone, on a router that also has each of [patterns], and answers the location of every page
/// opened from it, as `/school-setup/students/s1`. An opened page shows the text "opened".
Future<List<String>> pumpWithRoutes(WidgetTester tester, {required Widget home, required List<String> patterns}) async {
  final opened = <String>[];
  tester.view
    ..physicalSize = const Size(400, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      for (final pattern in patterns)
        GoRoute(
          path: pattern,
          builder: (_, state) {
            opened.add(state.uri.toString());
            return const Scaffold(body: Text('opened'));
          },
        ),
    ],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    noPhotos(
      MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
      ),
    ),
  );
  return opened;
}
