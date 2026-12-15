import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_page.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';
import '../../helpers/opened_routes.dart';
import '../../helpers/pump_app.dart';

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

final Uri _link = Uri.parse('https://files.test/r1.pdf');

/// A student's Fees tab (FEE-07, FEE-15): the school's from the student's profile, and a parent's for the child shown.
void main() {
  late MockFeesRepository repository;
  late MockFileOpening opening;
  setUpAll(() => registerFallbackValue(Uri()));
  setUp(() {
    repository = MockFeesRepository();
    opening = MockFileOpening();
    getIt
      ..registerSingleton<FeesRepository>(repository)
      ..registerSingleton<FileOpening>(opening);
    when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(feeAccount));
    when(() => opening.open(any())).thenAnswer((_) async => true);
    when(() => repository.receiptLink('r1')).thenAnswer((_) async => _link);
  });
  tearDown(getIt.reset);

  const args = StudentFeesArgs(studentId: 'p1', name: 'Asha Rao');

  Future<void> pumpStaff(
    WidgetTester tester, {
    StudentFeesArgs page = args,
    double textScale = 1,
    Size size = const Size(400, 2400),
  }) async {
    await tester.pumpAppScaled(
      StudentFeesPage(args: page),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  Finder within(String key, Finder matching) => find.descendant(of: find.byKey(ValueKey(key)), matching: matching);

  group('the account', () {
    testWidgets('shows the summary with its status chip', (tester) async {
      await pumpStaff(tester);
      expect(find.text('Fees'), findsOneWidget);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(within('studentFees.summary', find.text('Partially paid')), findsOneWidget);
      expect(within('studentFees.summary', find.text('₹38,000.00')), findsOneWidget);
      expect(within('studentFees.summary', find.text('₹20,000.00')), findsOneWidget);
      expect(within('studentFees.summary', find.text('₹18,000.00')), findsOneWidget);
    });

    for (final (status, label) in [
      (FeePaymentStatus.notPaid, 'Not paid'),
      (FeePaymentStatus.fullyPaid, 'Fully paid'),
    ]) {
      testWidgets('shows the chip $label', (tester) async {
        when(() => repository.tab('p1')).thenAnswer(
          (_) async => tabOf(
            FeeAccount(
              id: feeAccount.id,
              version: feeAccount.version,
              academicYearId: feeAccount.academicYearId,
              summary: FeeAccountSummary(
                totalPayableAmount: '100.00',
                paidAmount: '0.00',
                balanceAmount: '100.00',
                paymentStatus: status,
              ),
              breakdown: feeAccount.breakdown,
              instalments: feeAccount.instalments,
              receipts: const [],
            ),
          ),
        );
        await pumpStaff(tester);
        expect(within('studentFees.summary', find.text(label)), findsOneWidget);
      });
    }

    testWidgets('shows each instalment with its due date, amount and status', (tester) async {
      await pumpStaff(tester);
      const paid = 'studentFees.instalment.1';
      expect(within(paid, find.text('Instalment 1')), findsOneWidget);
      expect(within(paid, find.text('Paid')), findsOneWidget);
      expect(within(paid, find.text('Due 15-06-2026')), findsOneWidget);
      expect(within(paid, find.text('₹19,000.00')), findsOneWidget);
      const overdue = 'studentFees.instalment.2';
      expect(within(overdue, find.text('Overdue')), findsOneWidget);
      expect(within(overdue, find.text('₹1,000.00 paid of ₹9,500.00')), findsOneWidget);
      const upcoming = 'studentFees.instalment.3';
      expect(within(upcoming, find.text('Upcoming')), findsOneWidget);
      expect(within(upcoming, find.textContaining('paid of')), findsNothing);
    });

    testWidgets('shows the other instalment statuses', (tester) async {
      when(() => repository.tab('p1')).thenAnswer(
        (_) async => tabOf(
          FeeAccount(
            id: feeAccount.id,
            version: feeAccount.version,
            academicYearId: feeAccount.academicYearId,
            summary: feeAccount.summary,
            breakdown: feeAccount.breakdown,
            instalments: const [
              FeeInstalment(
                instalmentNo: 1,
                dueDate: '2026-06-15',
                amountDue: '100.00',
                amountPaid: '40.00',
                status: FeeInstalmentStatus.partiallyPaid,
              ),
              FeeInstalment(
                instalmentNo: 2,
                dueDate: '2026-07-15',
                amountDue: '100.00',
                amountPaid: '0.00',
                status: FeeInstalmentStatus.due,
              ),
            ],
            receipts: const [],
          ),
        ),
      );
      await pumpStaff(tester);
      expect(within('studentFees.instalment.1', find.text('Partially paid')), findsOneWidget);
      expect(within('studentFees.instalment.1', find.text('₹40.00 paid of ₹100.00')), findsOneWidget);
      expect(within('studentFees.instalment.2', find.text('Due')), findsOneWidget);
    });

    testWidgets("shows each receipt with its number, mode, date and amount, and an admin's notes", (tester) async {
      await pumpStaff(tester);
      expect(within('studentFees.receipt.r1', find.text('GVS/2026-27/000123')), findsOneWidget);
      expect(within('studentFees.receipt.r1', find.text('UPI · 10-06-2026')), findsOneWidget);
      expect(within('studentFees.receipt.r1', find.text('₹20,000.00')), findsOneWidget);
      expect(within('studentFees.receipt.r1', find.text('Reference UPI-8841')), findsOneWidget);
      expect(within('studentFees.receipt.r1', find.text('Note: Paid at the office')), findsOneWidget);
      expect(within('studentFees.receipt.r1', find.text('Cancelled')), findsNothing);
      expect(within('studentFees.receipt.r2', find.text('Cash · 09-06-2026')), findsOneWidget);
      expect(within('studentFees.receipt.r2', find.text('Cancelled')), findsOneWidget);
      expect(within('studentFees.receipt.r2', find.text('Cancelled: Entered twice')), findsOneWidget);
    });

    testWidgets('names every payment mode', (tester) async {
      FeeReceipt receipt(FeePaymentMode mode) => FeeReceipt(
        id: 'r${mode.code}',
        receiptNo: 'N${mode.code}',
        amount: '10.00',
        paidDate: '2026-06-10',
        paymentMode: mode,
        isCancelled: false,
        isPdfReady: true,
      );
      when(() => repository.tab('p1')).thenAnswer(
        (_) async => tabOf(
          FeeAccount(
            id: feeAccount.id,
            version: feeAccount.version,
            academicYearId: feeAccount.academicYearId,
            summary: feeAccount.summary,
            breakdown: feeAccount.breakdown,
            instalments: feeAccount.instalments,
            receipts: [for (final mode in FeePaymentMode.values) receipt(mode)],
          ),
        ),
      );
      await pumpStaff(tester, size: const Size(400, 4000));
      for (final label in ['Cash', 'Bank transfer', 'UPI', 'Cheque', 'Online']) {
        expect(find.textContaining('$label · '), findsOneWidget);
      }
    });

    testWidgets('says there are no payments yet', (tester) async {
      when(() => repository.tab('p1')).thenAnswer(
        (_) async => tabOf(
          FeeAccount(
            id: feeAccount.id,
            version: feeAccount.version,
            academicYearId: feeAccount.academicYearId,
            summary: feeAccount.summary,
            breakdown: feeAccount.breakdown,
            instalments: feeAccount.instalments,
            receipts: const [],
          ),
        ),
      );
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.noReceipts')), findsOneWidget);
    });

    testWidgets('shows the full breakdown with the discounts, the concession and its note for an admin', (
      tester,
    ) async {
      await pumpStaff(tester);
      const breakdown = 'studentFees.breakdown';
      expect(within(breakdown, find.text('Tuition')), findsOneWidget);
      expect(within(breakdown, find.text('₹27,500.00')), findsOneWidget);
      expect(within(breakdown, find.text('Category discount ₹2,000.00')), findsOneWidget);
      expect(within(breakdown, find.text('Discount for this student ₹500.00')), findsOneWidget);
      expect(within(breakdown, find.text('Transport')), findsOneWidget);
      expect(within(breakdown, find.text('Total Base Fee')), findsOneWidget);
      expect(within(breakdown, find.text('₹42,000.00')), findsOneWidget);
      expect(within(breakdown, find.text('Category Discounts')), findsOneWidget);
      expect(within(breakdown, find.text('Additional Discount')), findsOneWidget);
      expect(within(breakdown, find.text('Note: Sibling concession')), findsOneWidget);
      expect(within(breakdown, find.text('Total Payable')), findsOneWidget);
      expect(within(breakdown, find.text('Total Paid')), findsOneWidget);
      expect(within(breakdown, find.text('Balance')), findsOneWidget);
    });

    testWidgets('leaves out a discount line that is nothing', (tester) async {
      await pumpStaff(tester);
      // Transport has no discounts, so only Tuition has the two lines.
      expect(find.textContaining('Category discount ₹'), findsOneWidget);
      expect(find.textContaining('Discount for this student'), findsOneWidget);
    });
  });

  group('the year', () {
    testWidgets('is the current one, and an admin may choose another', (tester) async {
      when(() => repository.tab('p1', academicYearId: 'y0')).thenAnswer((_) async => tabOf(null));
      await pumpStaff(tester);
      expect(find.text('Academic year: 2026-2027'), findsOneWidget);
      await tester.tap(find.text('Academic year: 2026-2027'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('feesYear.option.y0')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('feesYear.option.y0')));
      await tester.pumpAndSettle();
      expect(find.text('Academic year: 2025-2026'), findsOneWidget);
      verify(() => repository.tab('p1', academicYearId: 'y0')).called(1);
    });

    testWidgets('reads nothing again when the year shown is chosen', (tester) async {
      await pumpStaff(tester);
      await tester.tap(find.text('Academic year: 2026-2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('feesYear.option.y1')));
      await tester.pumpAndSettle();
      verify(() => repository.tab('p1')).called(1);
    });

    testWidgets('is not offered when there is only one to choose', (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(feeAccount, years: [feeYears.first]));
      await pumpStaff(tester);
      expect(find.textContaining('Academic year'), findsNothing);
      expect(find.byKey(const Key('studentFees.summary')), findsOneWidget);
    });

    testWidgets('can be changed in a year no structure bills the student, and says so', (tester) async {
      when(() => repository.tab('p1', academicYearId: 'y0')).thenAnswer((_) async => tabOf(null));
      await pumpStaff(tester);
      await tester.tap(find.text('Academic year: 2026-2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('feesYear.option.y0')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('studentFees.noStructure')), findsOneWidget);
      expect(find.text('No fees for this year'), findsOneWidget);
      expect(find.text('Academic year: 2025-2026'), findsOneWidget);
    });
  });

  group('the receipts', () {
    Finder download(String id) =>
        find.descendant(of: find.byKey(ValueKey('studentFees.download.$id')), matching: find.byType(TextButton));

    testWidgets('open the PDF link on the phone', (tester) async {
      await pumpStaff(tester);
      await tester.tap(download('r1'));
      await tester.pumpAndSettle();
      verify(() => repository.receiptLink('r1')).called(1);
      verify(() => opening.open(_link)).called(1);
      expect(find.byKey(const Key('studentFees.receiptError')), findsNothing);
    });

    testWidgets('are downloaded by a screen reader as well: an enabled button that takes the tap', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpStaff(tester);
      final ready = find.semantics.byLabel('Download receipt GVS/2026-27/000123');
      expect(
        ready.evaluate().single,
        isSemantics(isButton: true, isEnabled: true, hasEnabledState: true, hasTapAction: true),
      );
      tester.semantics.tap(ready);
      await tester.pumpAndSettle();
      verify(() => opening.open(_link)).called(1);
      handle.dispose();
    });

    testWidgets('are told to a screen reader as not ready, with no tap to take, while the PDF is prepared', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpStaff(tester);
      final preparing = find.semantics.byLabel('Download receipt GVS/2026-27/000122').evaluate().single;
      expect(preparing, isSemantics(isButton: true, hasEnabledState: true, isEnabled: false));
      expect(preparing.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('are viewed in the app, as the receipt with its number', (tester) async {
      final opened = await pumpWithRoutes(
        tester,
        home: const StudentFeesPage(args: args),
        patterns: [AppRoutes.receiptPattern],
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('studentFees.view.r1')));
      await tester.pumpAndSettle();
      expect(opened, [AppRoutes.receipt('r1', number: 'GVS/2026-27/000123')]);
      verifyNever(() => repository.receiptLink(any()));
    });

    testWidgets('are named for a screen reader on View as well', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpStaff(tester);
      expect(
        find.semantics.byLabel('View receipt GVS/2026-27/000123').evaluate().single,
        isSemantics(isButton: true, hasTapAction: true),
      );
      handle.dispose();
    });

    testWidgets('have nothing to view while the PDF is being prepared', (tester) async {
      await pumpStaff(tester);
      expect(find.byKey(const ValueKey('studentFees.view.r1')), findsOneWidget);
      expect(find.byKey(const ValueKey('studentFees.view.r2')), findsNothing);
    });

    testWidgets('cannot be downloaded while the PDF is being prepared', (tester) async {
      await pumpStaff(tester);
      expect(tester.widget<TextButton>(download('r2')).onPressed, isNull);
      expect(within('studentFees.receipt.r2', find.text('The receipt is being prepared.')), findsOneWidget);
      expect(find.text('The receipt is being prepared.'), findsOneWidget);
    });

    testWidgets('say when the PDF is not ready after all', (tester) async {
      when(() => repository.receiptLink('r1')).thenThrow(
        const ApiFailure(statusCode: 409, code: 'FILE_NOT_READY', message: 'x', retryAfter: Duration(seconds: 5)),
      );
      await pumpStaff(tester);
      await tester.tap(download('r1'));
      await tester.pumpAndSettle();
      expect(find.text('The receipt is still being prepared. Try again in a few seconds.'), findsOneWidget);
      verifyNever(() => opening.open(any()));
    });

    testWidgets('say when the phone cannot open the link', (tester) async {
      when(() => opening.open(any())).thenAnswer((_) async => false);
      await pumpStaff(tester);
      await tester.tap(download('r1'));
      await tester.pumpAndSettle();
      expect(find.text('This phone could not open the file.'), findsOneWidget);
    });
  });

  group('when it cannot be read', () {
    testWidgets('a teacher is told they may not see it, with no Try again', (tester) async {
      when(
        () => repository.tab('p1'),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'));
      await pumpStaff(
        tester,
      );
      expect(find.byKey(const Key('studentFees.forbidden')), findsOneWidget);
      expect(find.text('You are not authorized to view this page'), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets("a blocked child's refusal reads as that, not as the teacher's", (tester) async {
      when(
        () => repository.tab('p1'),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'CHILD_ACCESS_BLOCKED', message: 'x'));
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.forbidden')), findsOneWidget);
      expect(find.text('You are not authorized to view this page'), findsNothing);
    });

    testWidgets('a student who is not found says so', (tester) async {
      when(
        () => repository.tab('p1'),
      ).thenThrow(const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'));
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.notFound')), findsOneWidget);
      expect(find.text("This student's fees could not be found."), findsOneWidget);
    });

    testWidgets('any other failure says what went wrong, and Try again reads it again', (tester) async {
      when(() => repository.tab('p1')).thenThrow(const ApiFailure.network());
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.failed')), findsOneWidget);
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(feeAccount));
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('studentFees.summary')), findsOneWidget);
    });

    testWidgets('shows a skeleton while it reads', (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) => Future.delayed(const Duration(seconds: 1), () => tabOf(null)));
      await tester.pumpAppScaled(const StudentFeesPage(args: args), size: const Size(400, 1200));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      await tester.pumpAndSettle();
    });
  });

  group("a parent's", () {
    const diya = LinkedChild(studentId: 'p1', firstName: 'Diya', institutionName: 'Green Valley', isBlocked: false);
    const meera = LinkedChild(studentId: 'p2', firstName: 'Meera', institutionName: 'Green Valley', isBlocked: false);
    const left = LinkedChild(
      studentId: 'p3',
      firstName: 'Arun',
      institutionName: 'Green Valley',
      isBlocked: false,
      feesOnly: true,
    );

    Future<void> pumpParent(
      WidgetTester tester, {
      ActiveChildReady ready = const ActiveChildReady(children: [diya, meera], selected: diya),
      Stream<ActiveChildState>? changes,
    }) async {
      final children = _MockActiveChildBloc();
      if (changes == null) {
        when(() => children.state).thenReturn(ready);
      } else {
        whenListen(children, changes, initialState: ready);
      }
      await tester.pumpAppScaled(
        BlocProvider<ActiveChildBloc>.value(value: children, child: const ChildFeesPage()),
        size: const Size(400, 2400),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('tab reads the child shown, for the current year', (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(parentFeeAccount));
      await pumpParent(tester);
      expect(find.text('Fees'), findsOneWidget);
      expect(find.byKey(const Key('child.switcher')), findsOneWidget);
      expect(find.byKey(const Key('studentFees.summary')), findsOneWidget);
      expect(find.text('Academic year: 2026-2027'), findsOneWidget);
      // A parent only reads: no payment to record and no receipt to cancel.
      expect(find.byKey(const Key('studentFees.recordPayment')), findsNothing);
      expect(find.byKey(const Key('studentFees.cancel.r1')), findsNothing);
    });

    testWidgets('tab goes back to a past year from the years the answer carries', (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(parentFeeAccount));
      when(() => repository.tab('p1', academicYearId: 'y0')).thenAnswer((_) async => tabOf(null));
      await pumpParent(tester);
      await tester.tap(find.text('Academic year: 2026-2027'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('feesYear.option.y0')));
      await tester.pumpAndSettle();
      expect(find.text('Academic year: 2025-2026'), findsOneWidget);
      expect(find.byKey(const Key('studentFees.summary')), findsNothing);
      verify(() => repository.tab('p1', academicYearId: 'y0')).called(1);
    });

    testWidgets('tab shows neither the concession note, nor a receipt note, nor a cancel reason', (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(parentFeeAccount));
      await pumpParent(tester);
      expect(find.textContaining('Note:'), findsNothing);
      expect(find.textContaining('Sibling concession'), findsNothing);
      expect(find.textContaining('Cancelled:'), findsNothing);
      expect(within('studentFees.receipt.r1', find.text('Reference UPI-8841')), findsOneWidget);
      expect(within('studentFees.receipt.r2', find.text('Cancelled')), findsOneWidget);
    });

    testWidgets('tab opens a receipt as the school does', (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(parentFeeAccount));
      await pumpParent(tester);
      await tester.tap(
        find.descendant(of: find.byKey(const ValueKey('studentFees.download.r1')), matching: find.byType(TextButton)),
      );
      await tester.pumpAndSettle();
      verify(() => opening.open(_link)).called(1);
    });

    testWidgets("tab reads the other child's when the child changes, and none of the last child's", (tester) async {
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(parentFeeAccount));
      when(() => repository.tab('p2')).thenAnswer((_) async => tabOf(null));
      await pumpParent(
        tester,
        changes: Stream.value(const ActiveChildReady(children: [diya, meera], selected: meera)),
      );
      expect(find.byKey(const Key('studentFees.noStructure')), findsOneWidget);
      expect(find.byKey(const Key('studentFees.summary')), findsNothing);
      verify(() => repository.tab('p2')).called(1);
    });

    testWidgets('tab of a child who has left reads the same way', (tester) async {
      when(() => repository.tab('p3')).thenAnswer((_) async => tabOf(parentFeeAccount));
      await pumpParent(
        tester,
        ready: const ActiveChildReady(children: [left], selected: left),
      );
      expect(find.byKey(const Key('studentFees.summary')), findsOneWidget);
    });

    testWidgets('tab shows nothing while there is no child', (tester) async {
      final children = _MockActiveChildBloc();
      when(() => children.state).thenReturn(const ActiveChildNone());
      await tester.pumpAppScaled(
        BlocProvider<ActiveChildBloc>.value(value: children, child: const ChildFeesPage()),
        size: const Size(400, 1200),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('studentFees.summary')), findsNothing);
    });
  });

  group('the breakdown', () {
    testWidgets("shows each category's base amount, its discounts and its final amount (PRD 8.3.5)", (tester) async {
      await pumpStaff(tester);
      expect(within('studentFees.breakdown', find.text('Base amount ₹30,000.00')), findsOneWidget);
      expect(within('studentFees.breakdown', find.text('Base amount ₹12,000.00')), findsOneWidget);
      expect(within('studentFees.breakdown', find.text('Category discount ₹2,000.00')), findsOneWidget);
      expect(within('studentFees.breakdown', find.text('₹27,500.00')), findsOneWidget);
    });
  });

  group('the chips', () {
    StatusTone toneOf(WidgetTester tester, String label) =>
        tester.widget<StatusChip>(find.widgetWithText(StatusChip, label)).tone;

    for (final (status, label, tone) in [
      (FeePaymentStatus.fullyPaid, 'Fully paid', StatusTone.success),
      (FeePaymentStatus.partiallyPaid, 'Partially paid', StatusTone.warning),
      (FeePaymentStatus.notPaid, 'Not paid', StatusTone.error),
    ]) {
      testWidgets('say $label in its tone', (tester) async {
        when(() => repository.tab('p1')).thenAnswer(
          (_) async => tabOf(
            FeeAccount(
              id: feeAccount.id,
              version: feeAccount.version,
              academicYearId: feeAccount.academicYearId,
              summary: FeeAccountSummary(
                totalPayableAmount: '100.00',
                paidAmount: '0.00',
                balanceAmount: '100.00',
                paymentStatus: status,
              ),
              breakdown: feeAccount.breakdown,
              instalments: const [],
              receipts: const [],
            ),
          ),
        );
        await pumpStaff(tester);
        expect(toneOf(tester, label), tone);
      });
    }

    testWidgets('of the instalments say Paid, Partially paid, Overdue, Due and Upcoming in theirs', (
      tester,
    ) async {
      FeeInstalment instalment(int no, FeeInstalmentStatus status, String paid) => FeeInstalment(
        instalmentNo: no,
        dueDate: '2026-0$no-15',
        amountDue: '100.00',
        amountPaid: paid,
        status: status,
      );
      when(() => repository.tab('p1')).thenAnswer(
        (_) async => tabOf(
          FeeAccount(
            id: feeAccount.id,
            version: feeAccount.version,
            academicYearId: feeAccount.academicYearId,
            summary: feeAccount.summary,
            breakdown: feeAccount.breakdown,
            instalments: [
              instalment(1, FeeInstalmentStatus.paid, '100.00'),
              instalment(2, FeeInstalmentStatus.partiallyPaid, '40.00'),
              instalment(3, FeeInstalmentStatus.overdue, '0.00'),
              instalment(4, FeeInstalmentStatus.due, '0.00'),
              instalment(5, FeeInstalmentStatus.upcoming, '0.00'),
            ],
            receipts: const [],
          ),
        ),
      );
      await pumpStaff(tester);
      Finder chip(String key, String label) =>
          find.descendant(of: find.byKey(ValueKey(key)), matching: find.widgetWithText(StatusChip, label));
      StatusTone toneIn(String key, String label) => tester.widget<StatusChip>(chip(key, label)).tone;
      expect(toneIn('studentFees.instalment.1', 'Paid'), StatusTone.success);
      expect(toneIn('studentFees.instalment.2', 'Partially paid'), StatusTone.warning);
      expect(toneIn('studentFees.instalment.3', 'Overdue'), StatusTone.error);
      expect(toneIn('studentFees.instalment.4', 'Due'), StatusTone.info);
      expect(toneIn('studentFees.instalment.5', 'Upcoming'), StatusTone.neutral);
    });
  });

  group('on a small phone with large text', () {
    for (final (name, account) in <(String, FeeAccount?)>[
      ('a full account', feeAccount),
      ("a parent's account", parentFeeAccount),
      ('a year with no structure', null),
    ]) {
      testWidgets('$name is not clipped', (tester) async {
        when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(account));
        await pumpStaff(tester, textScale: 2, size: const Size(320, 6000));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      });
    }
  });
}
