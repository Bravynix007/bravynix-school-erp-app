import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'pump_app.dart';

/// Pumps [home] on a router that has the Send Notification location, and answers the `extra` each opening of it carried.
Future<List<Object?>> pumpWithSendRoute(WidgetTester tester, {required Widget home}) async {
  final opened = <Object?>[];
  tester.view
    ..physicalSize = const Size(400, 1600)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (_, _) => home),
      GoRoute(
        path: AppRoutes.sendNotification,
        builder: (_, state) {
          opened.add(state.extra);
          return const Text('send');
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
