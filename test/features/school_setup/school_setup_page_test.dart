import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/school_setup/presentation/school_setup_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('lists the setup screens that exist', (tester) async {
    // Tall enough to show every tile without scrolling.
    tester.view
      ..physicalSize = const Size(800, 2000)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(const SchoolSetupPage());
    expect(find.text('School setup'), findsOneWidget);
    expect(find.text('Institutions'), findsOneWidget);
    expect(find.text('Academic years'), findsOneWidget);
    expect(find.text('Period timings'), findsOneWidget);
    expect(find.text('Subjects'), findsOneWidget);
    expect(find.text('Grade bands'), findsOneWidget);
    expect(find.text('Exams'), findsOneWidget);
    expect(find.text('Classes'), findsOneWidget);
    expect(find.text('Manage Fees'), findsOneWidget);
    expect(find.text('Fee receipt'), findsOneWidget);
  });

  for (final (name, key, route) in [
    ('Institutions', 'institutions', AppRoutes.institutions),
    ('Academic years', 'academicYears', AppRoutes.academicYears),
    ('Period timings', 'timeSlots', AppRoutes.timeSlots),
    ('Subjects', 'subjects', AppRoutes.subjects),
    ('Grade bands', 'gradeBands', AppRoutes.gradeBands),
    ('Exams', 'exams', AppRoutes.exams),
    ('Classes', 'classes', AppRoutes.classes),
    ('Teachers / Staff', 'staff', AppRoutes.staff),
    ('Students', 'students', AppRoutes.students),
    ('Manage Fees', 'fees', AppRoutes.fees),
    ('Fee receipt', 'feeReceipt', AppRoutes.feeReceipt),
  ]) {
    testWidgets('opens the $name', (tester) async {
      // Tall enough to show every tile without scrolling.
      tester.view
        ..physicalSize = const Size(800, 2000)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => const SchoolSetupPage()),
          GoRoute(path: route, builder: (_, _) => const Text('opened screen')),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      );
      await tester.tap(find.byKey(Key('schoolSetup.$key')));
      await tester.pumpAndSettle();
      expect(find.text('opened screen'), findsOneWidget);
    });
  }

  testWidgets('is usable at a large text scale on a small phone', (tester) async {
    await tester.pumpAppScaled(const SchoolSetupPage(), textScale: 2);
    expect(tester.takeException(), isNull);
  });
}
