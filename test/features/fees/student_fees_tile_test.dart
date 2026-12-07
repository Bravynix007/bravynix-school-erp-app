import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_tile.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

void main() {
  Future<StudentFeesArgs?> tapTile(WidgetTester tester, StudentFeesTile tile) async {
    StudentFeesArgs? opened;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(body: tile),
        ),
        GoRoute(
          path: AppRoutes.studentFees,
          builder: (_, state) {
            opened = state.extra as StudentFeesArgs?;
            return const Text('fees');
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
    expect(find.text('Fees'), findsOneWidget);
    await tester.tap(find.byKey(const Key('student.fees')));
    await tester.pumpAndSettle();
    return opened;
  }

  testWidgets("opens the student's Fees tab with their name", (tester) async {
    final opened = await tapTile(tester, const StudentFeesTile(studentId: 's1', name: 'Asha Rao'));
    expect((opened?.studentId, opened?.name), ('s1', 'Asha Rao'));
  });

  testWidgets('hands the Institution on, which the proof of a payment is uploaded for', (tester) async {
    final opened = await tapTile(
      tester,
      const StudentFeesTile(studentId: 's1', name: 'Asha Rao', institutionId: 'i1'),
    );
    expect(opened?.institutionId, 'i1');
  });

  test('the Fees tab of a student needs the student the profile passes, or goes home', () {
    expect(studentFeesRedirect(const StudentFeesArgs(studentId: 's1', name: 'Asha')), isNull);
    expect(studentFeesRedirect(null), AppRoutes.home);
    expect(studentFeesRedirect('s1'), AppRoutes.home);
  });
}
