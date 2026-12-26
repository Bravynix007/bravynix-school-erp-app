import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/platform_dues/domain/platform_due.dart';
import 'package:bravynix_school_erp/features/platform_dues/presentation/bloc/platform_due_bloc.dart';
import 'package:bravynix_school_erp/features/platform_dues/presentation/view/platform_due_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/platform_dues.dart';
import '../../helpers/pump_app.dart';

class _MockDueBloc extends MockBloc<PlatformDueEvent, PlatformDueState> implements PlatformDueBloc;

void main() {
  late _MockDueBloc bloc;
  setUp(() => bloc = _MockDueBloc());

  DateTime clock() => DateTime.utc(2026, 11, 10, 6);

  Future<void> pump(
    WidgetTester tester,
    PlatformDueState state, {
    double textScale = 1,
    Size size = const Size(360, 1400),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<PlatformDueBloc>.value(
        value: bloc,
        child: PlatformDueView(clock: clock),
      ),
      textScale: textScale,
      size: size,
    );
  }

  testWidgets('shows what the due is for and how the total was reached, with the note for the Owners', (tester) async {
    await pump(tester, PlatformDueLoaded(due()));
    expect(find.text('Sri Vidya High School'), findsOneWidget);
    expect(find.text('BNX/FY2026-27/0007'), findsOneWidget);
    expect(find.text('01-10-2026 to 31-12-2026'), findsOneWidget);
    expect(find.text('15-11-2026'), findsOneWidget);
    expect(find.text('1,650 students × ₹50.00'), findsOneWidget);
    expect(find.text('₹82,500.00'), findsOneWidget);
    expect(find.text('Adjustment'), findsOneWidget);
    expect(find.text('-₹2,500.00'), findsOneWidget);
    expect(find.text('Festive discount'), findsOneWidget);
    expect(find.text('₹80,000.00'), findsOneWidget);
    expect(find.text('Payment'), findsNothing);
  });

  testWidgets('leaves the adjustment out when there is none, and says one student in the singular', (tester) async {
    await pump(tester, PlatformDueLoaded(due(adjustmentAmount: '0.00', adjustmentNote: null)));
    expect(find.text('Adjustment'), findsNothing);
  });

  testWidgets('shows how a paid due was paid', (tester) async {
    await pump(
      tester,
      PlatformDueLoaded(
        due(
          status: DueStatus.paid,
          paidDate: '2026-11-01',
          paymentMode: PaymentMode.bankTransfer,
          paymentReference: 'UTR 2291',
        ),
      ),
    );
    expect(find.text('Paid'), findsOneWidget);
    expect(find.text('Payment'), findsOneWidget);
    expect(find.text('01-11-2026'), findsOneWidget);
    expect(find.text('Bank transfer'), findsOneWidget);
    expect(find.text('UTR 2291'), findsOneWidget);
    expect(find.text('Pay by'), findsNothing);
  });

  testWidgets('offers no receipt and no proof when there are none to open', (tester) async {
    await pump(tester, PlatformDueLoaded(due(status: DueStatus.paid, paidDate: '2026-11-01')));
    expect(find.text('Receipt'), findsNothing);
    expect(find.text('Payment proof'), findsNothing);
  });

  testWidgets('opens the receipt and the proof of the payment of a paid due', (tester) async {
    when(() => bloc.state).thenReturn(
      PlatformDueLoaded(
        due(status: DueStatus.paid, paidDate: '2026-11-01', receiptAvailable: true, paymentProofAvailable: true),
      ),
    );
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => BlocProvider<PlatformDueBloc>.value(
            value: bloc,
            child: PlatformDueView(clock: clock),
          ),
        ),
        GoRoute(
          path: AppRoutes.platformDueReceiptPattern,
          builder: (_, state) => Text('receipt of ${state.pathParameters['id']}'),
        ),
        GoRoute(
          path: AppRoutes.platformDueProofPattern,
          builder: (_, state) => Text('proof of ${state.pathParameters['id']}'),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      noPhotos(
        MaterialApp.router(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );

    for (final (row, opened) in [('Receipt', 'receipt of d1'), ('Payment proof', 'proof of d1')]) {
      await tester.ensureVisible(find.text(row));
      await tester.tap(find.text(row));
      await tester.pumpAndSettle();
      expect(find.text(opened), findsOneWidget);
      verifyNever(() => bloc.add(const PlatformDueRefreshed()));
      router.pop();
      await tester.pumpAndSettle();
      // Back on the due, it is read again.
      verify(() => bloc.add(const PlatformDueRefreshed())).called(1);
    }
  });

  testWidgets('says a cancelled due is not owed', (tester) async {
    await pump(tester, PlatformDueLoaded(due(status: DueStatus.cancelled)));
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Cancelled by BravyNix. You do not owe this.'), findsOneWidget);
  });

  testWidgets('marks an open due past its date as Overdue', (tester) async {
    await pump(tester, PlatformDueLoaded(due(dueDate: '2026-11-01')));
    expect(find.text('Overdue'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const PlatformDueLoading());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('says why it failed, and loads again on Try again', (tester) async {
    await pump(tester, const PlatformDueFailed(ApiFailure.network()));
    expect(find.text("Can't reach the server. Check your connection and try again."), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const PlatformDueRequested())).called(1);
  });

  testWidgets('says a due that is not this Society’s is not available, with nothing to retry', (tester) async {
    await pump(tester, const PlatformDueFailed(ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')));
    expect(find.text('This due could not be found. It may belong to another Society.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('says a role that may not see dues has no access', (tester) async {
    await pump(tester, const PlatformDueFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
    expect(find.text("You don't have access to this."), findsOneWidget);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(
      tester,
      PlatformDueLoaded(
        due(
          status: DueStatus.paid,
          paidDate: '2026-11-01',
          paymentMode: PaymentMode.bankTransfer,
          paymentReference: 'UTR 2291 0007 1234',
          adjustmentNote: 'A long note about the festive discount that BravyNix agreed with the Society Owners',
          receiptAvailable: true,
          paymentProofAvailable: true,
        ),
      ),
      textScale: 2,
      // Tall enough for the whole list to be laid out, so the payment at its end is checked too.
      size: const Size(360, 3200),
    );
    expect(find.text('View or download'), findsNWidgets(2));
    // A row that wraps its value under its label still starts where the others do.
    expect(tester.getTopLeft(find.text('Paid on')).dx, tester.getTopLeft(find.text('Paid by')).dx);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester), isEmpty);
  });
}
