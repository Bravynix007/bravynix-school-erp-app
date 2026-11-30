import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_results_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_results_tile.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  testWidgets('opens the results of the student, with their name and Institution', (tester) async {
    StudentResultsArgs? opened;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => const Scaffold(
            body: StudentResultsTile(studentId: 's1', name: 'Asha Rao', institutionId: 'i1'),
          ),
        ),
        GoRoute(
          path: AppRoutes.studentResults,
          builder: (_, state) {
            opened = state.extra as StudentResultsArgs?;
            return const Text('results');
          },
        ),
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
    expect(find.text('Exam results'), findsOneWidget);
    await tester.tap(find.byKey(const Key('student.results')));
    await tester.pumpAndSettle();
    expect(opened?.studentId, 's1');
    expect(opened?.name, 'Asha Rao');
    expect(opened?.institutionId, 'i1');
  });

  test('the results of a student need the student the profile passes, or go home', () {
    expect(
      studentResultsRedirect(const StudentResultsArgs(studentId: 's1', name: 'Asha', institutionId: 'i1')),
      isNull,
    );
    expect(studentResultsRedirect(null), AppRoutes.home);
    expect(studentResultsRedirect('s1'), AppRoutes.home);
  });
}
