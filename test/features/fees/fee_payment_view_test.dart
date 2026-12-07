import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_page.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/fees.dart';
import '../../helpers/files.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// Record payment and Cancel receipt on a student's Fees tab (FEE-12, FEE-14).
final FeeReceipt received0 = feeAccount.receipts.first;

void main() {
  late MockFeesRepository repository;
  late MockFilesRepository files;
  late FakeFilePicking picking;
  late MockFileOpening opening;
  setUpAll(() {
    registerFallbackValue(feeAccount);
    registerFallbackValue(
      const FeePaymentRequest(amount: '1.00', paidDate: '2026-12-06', mode: FeePaymentMode.cash),
    );
    registerFallbackValue(pdf);
    registerFallbackValue(received0);
    registerFallbackValue(FilePurpose.paymentProof);
    registerFallbackValue(Uri.parse('https://store.test/x'));
  });
  setUp(() {
    repository = MockFeesRepository();
    files = MockFilesRepository();
    picking = FakeFilePicking();
    opening = MockFileOpening();
    getIt
      ..registerSingleton<FeesRepository>(repository)
      ..registerSingleton<FilesRepository>(files)
      ..registerSingleton<FilePicking>(picking)
      ..registerSingleton<FileOpening>(opening);
    when(() => opening.open(any())).thenAnswer((_) async => true);
    when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(feeAccount));
    when(() => repository.tab('p1', academicYearId: 'y1')).thenAnswer((_) async => tabOf(feeAccount));
  });
  tearDown(getIt.reset);

  const args = StudentFeesArgs(studentId: 'p1', name: 'Asha Rao', institutionId: 'i1');
  final today = Formatters.schoolDay(DateTime.now());
  final received = feeAccount.receipts.first;

  Future<void> pumpStaff(
    WidgetTester tester, {
    StudentFeesArgs forStudent = args,
    double textScale = 1,
    Size size = const Size(400, 2400),
  }) async {
    await tester.pumpAppScaled(
      StudentFeesPage(args: forStudent),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(find.byKey(Key(key)), 300, scrollable: find.byType(Scrollable).first);
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> typeIn(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)), text);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  bool enabled(WidgetTester tester, String key) =>
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: find.byKey(Key(key)),
              matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
            ),
          )
          .onPressed !=
      null;

  void recordReturns(Future<FeeReceipt> Function() answer) => when(
    () => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')),
  ).thenAnswer((_) => answer());

  void verifyNoPayment() => verifyNever(
    () => repository.recordPayment(any(), any(), idempotencyKey: any(named: 'idempotencyKey')),
  );

  group('who sees the buttons', () {
    testWidgets('an admin sees Record payment while a balance is owed', (tester) async {
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.recordPayment')), findsOneWidget);
    });

    testWidgets('has no Record payment once the balance is paid', (tester) async {
      final paid = FeeAccount(
        id: 'a1',
        version: 4,
        academicYearId: 'y1',
        summary: const FeeAccountSummary(
          totalPayableAmount: '38000.00',
          paidAmount: '38000.00',
          balanceAmount: '0.00',
          paymentStatus: FeePaymentStatus.fullyPaid,
        ),
        breakdown: feeAccount.breakdown,
        instalments: feeAccount.instalments,
        receipts: feeAccount.receipts,
      );
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(paid));
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.recordPayment')), findsNothing);
      expect(find.byKey(const Key('studentFees.modify')), findsOneWidget);
    });

    testWidgets('a receipt already cancelled has no Cancel receipt', (tester) async {
      final cancelled = FeeAccount(
        id: 'a1',
        version: 4,
        academicYearId: 'y1',
        summary: feeAccount.summary,
        breakdown: feeAccount.breakdown,
        instalments: feeAccount.instalments,
        receipts: [
          FeeReceipt(
            id: 'r1',
            receiptNo: received.receiptNo,
            amount: received.amount,
            paidDate: received.paidDate,
            paymentMode: received.paymentMode,
            isCancelled: true,
            isPdfReady: true,
          ),
        ],
      );
      when(() => repository.tab('p1')).thenAnswer((_) async => tabOf(cancelled));
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.cancel.r1')), findsNothing);
    });
  });

  group('Cancel receipt, for a screen reader', () {
    testWidgets('tells a screen reader that Cancel receipt is not available while a receipt link is being asked for', (
      tester,
    ) async {
      final slow = Completer<Uri>();
      when(() => repository.receiptLink('r1')).thenAnswer((_) => slow.future);
      final handle = tester.ensureSemantics();
      await pumpStaff(tester);
      final cancel = find.semantics.byLabel('Cancel receipt GVS/2026-27/000123');
      await tester.ensureVisible(find.byKey(const Key('studentFees.cancel.r1')));
      await tester.pumpAndSettle();
      expect(cancel.evaluate().single, isSemantics(isButton: true, hasEnabledState: true, isEnabled: true));
      await tester.tap(find.byKey(const Key('studentFees.download.r1')));
      await tester.pump();
      expect(cancel.evaluate().single, isSemantics(isButton: true, hasEnabledState: true, isEnabled: false));
      expect(cancel.evaluate().single.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      slow.complete(Uri.parse('https://store.test/receipt.pdf'));
      await tester.pumpAndSettle();
      handle.dispose();
    });
  });

  group('Record payment', () {
    testWidgets('asks for the amount, date, mode, reference and note, and starts with cash today', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      expect(
        find.text('Balance ₹18,000.00. The receipt gets a number and the parent can download it.'),
        findsOneWidget,
      );
      for (final key in ['amount', 'date', 'mode', 'reference', 'note', 'save', 'cancel']) {
        expect(find.byKey(Key('feePayment.$key')), findsOneWidget, reason: key);
      }
      expect(find.text('Online'), findsNothing);
    });

    testWidgets('sends a cash payment with no reference, shows the receipt number and reads the fees again', (
      tester,
    ) async {
      recordReturns(() async => received);
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await typeIn(tester, 'feePayment.amount', '5000');
      await tapKey(tester, 'feePayment.save');
      final sent =
          verify(
                () => repository.recordPayment(feeAccount, captureAny(), idempotencyKey: any(named: 'idempotencyKey')),
              ).captured.single
              as FeePaymentRequest;
      expect(sent, FeePaymentRequest(amount: '5000.00', paidDate: today, mode: FeePaymentMode.cash));
      expect(find.byKey(const Key('feePayment.amount')), findsNothing);
      expect(find.text('Payment recorded. Receipt GVS/2026-27/000123.'), findsOneWidget);
      verify(() => repository.tab('p1', academicYearId: 'y1')).called(1);
    });

    testWidgets('a UPI payment needs its reference, and goes with it and the note once given', (tester) async {
      recordReturns(() async => received);
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await typeIn(tester, 'feePayment.amount', '250.5');
      await tester.ensureVisible(find.text('UPI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UPI'));
      await tester.pumpAndSettle();
      await tapKey(tester, 'feePayment.save');
      expect(find.text('Enter the reference number'), findsOneWidget);
      verifyNoPayment();
      await typeIn(tester, 'feePayment.reference', ' UPI-77 ');
      expect(find.text('Enter the reference number'), findsNothing);
      await typeIn(tester, 'feePayment.note', 'At the desk');
      await tapKey(tester, 'feePayment.save');
      final sent =
          verify(
                () => repository.recordPayment(feeAccount, captureAny(), idempotencyKey: any(named: 'idempotencyKey')),
              ).captured.single
              as FeePaymentRequest;
      expect(
        sent,
        FeePaymentRequest(
          amount: '250.50',
          paidDate: today,
          mode: FeePaymentMode.upi,
          referenceNo: 'UPI-77',
          note: 'At the desk',
        ),
      );
    });

    testWidgets('does not send an amount that is not one, or more than the balance', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await tapKey(tester, 'feePayment.save');
      expect(find.text('Please enter a valid amount'), findsOneWidget);
      await typeIn(tester, 'feePayment.amount', '18000.01');
      await tapKey(tester, 'feePayment.save');
      expect(find.text('That is more than the balance'), findsOneWidget);
      verifyNoPayment();
      await typeIn(tester, 'feePayment.amount', '18000');
      expect(find.text('That is more than the balance'), findsNothing);
    });

    testWidgets('shows a refusal that belongs to the amount under it until it is changed', (tester) async {
      recordReturns(
        () async => throw const ApiFailure(statusCode: 422, code: 'AMOUNT_EXCEEDS_BALANCE', message: 'x'),
      );
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await typeIn(tester, 'feePayment.amount', '5000');
      await tapKey(tester, 'feePayment.save');
      expect(find.text('That is more than the balance'), findsOneWidget);
      expect(find.byKey(const Key('feePayment.error')), findsNothing);
      await typeIn(tester, 'feePayment.amount', '4000');
      expect(find.text('That is more than the balance'), findsNothing);
    });

    testWidgets('shows a refusal of the reference number under its field until it is changed', (tester) async {
      recordReturns(
        () async => throw const ApiFailure.invalid([FieldError(field: 'referenceNo', code: 'REQUIRED', message: 'x')]),
      );
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await typeIn(tester, 'feePayment.amount', '5000');
      await tester.ensureVisible(find.text('UPI'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('UPI'));
      await tester.pumpAndSettle();
      await typeIn(tester, 'feePayment.reference', 'UPI-1');
      await tapKey(tester, 'feePayment.save');
      expect(find.text('Enter the reference number'), findsOneWidget);
      expect(find.byKey(const Key('feePayment.error')), findsNothing);
      await typeIn(tester, 'feePayment.reference', 'UPI-2');
      expect(find.text('Enter the reference number'), findsNothing);
    });

    for (final (code, text) in [
      ('ACCOUNT_CLOSED', 'This account is closed, so no payment can be recorded.'),
      (
        'IDEMPOTENCY_IN_PROGRESS',
        'The first try is still being recorded. Wait a moment, then tap Record payment again.',
      ),
      ('IDEMPOTENCY_KEY_REUSED', 'This payment was changed after it was tried. Check it and record it again.'),
      ('INVALID_VALUE', 'The proof file could not be used. Remove it or choose another.'),
    ]) {
      testWidgets('says what $code means above the form and lets the person try again', (tester) async {
        recordReturns(() async => throw ApiFailure(statusCode: 409, code: code, message: 'x'));
        await pumpStaff(tester);
        await open(tester, 'studentFees.recordPayment');
        await typeIn(tester, 'feePayment.amount', '5000');
        await tapKey(tester, 'feePayment.save');
        expect(
          find.descendant(of: find.byKey(const Key('feePayment.error')), matching: find.text(text)),
          findsOneWidget,
        );
        expect(enabled(tester, 'feePayment.save'), isTrue);
      });
    }

    testWidgets('cannot be backed away or swiped away while the payment is on its way', (tester) async {
      final slow = Completer<FeeReceipt>();
      recordReturns(() => slow.future);
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await typeIn(tester, 'feePayment.amount', '5000');
      await tester.ensureVisible(find.byKey(const Key('feePayment.save')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feePayment.save')));
      await tester.pump();
      expect(enabled(tester, 'feePayment.save'), isFalse);
      expect(enabled(tester, 'feePayment.cancel'), isFalse);
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byKey(const Key('feePayment.amount')), findsOneWidget);
      await tester.drag(find.byKey(const Key('feePayment.amount')), const Offset(0, 600));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('feePayment.amount')), findsOneWidget);
      slow.complete(received);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feePayment.amount')), findsNothing);
      expect(find.text('Payment recorded. Receipt GVS/2026-27/000123.'), findsOneWidget);
    });

    testWidgets('closes with nothing recorded when the person cancels', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await tapKey(tester, 'feePayment.cancel');
      expect(find.byKey(const Key('feePayment.amount')), findsNothing);
      verifyNoPayment();
    });

    testWidgets('fits a large text scale', (tester) async {
      await pumpStaff(tester, textScale: 2, size: const Size(360, 800));
      await open(tester, 'studentFees.recordPayment');
      expect(find.byKey(const Key('feePayment.amount')), findsOneWidget);
      expect(clippedParagraphs(tester, unbreakable: 360 - 6 * 16), isEmpty);
    });
  });

  group('the proof of a payment', () {
    testWidgets('is offered with the Institution it is uploaded for, and goes with the payment', (tester) async {
      picking.result = pdf;
      when(
        () => files.upload(
          any(),
          purpose: any(named: 'purpose'),
          institutionId: any(named: 'institutionId'),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => uploadedPdf);
      recordReturns(() async => received);
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await typeIn(tester, 'feePayment.amount', '5000');
      await tapKey(tester, 'document.pick');
      verify(
        () => files.upload(
          pdf,
          purpose: FilePurpose.paymentProof,
          institutionId: 'i1',
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      await tapKey(tester, 'feePayment.save');
      final sent =
          verify(
                () => repository.recordPayment(feeAccount, captureAny(), idempotencyKey: any(named: 'idempotencyKey')),
              ).captured.single
              as FeePaymentRequest;
      expect(sent.proofFileId, 'f9');
    });

    testWidgets('is not offered when the screen does not know the Institution', (tester) async {
      await pumpStaff(
        tester,
        forStudent: const StudentFeesArgs(studentId: 'p1', name: 'Asha Rao'),
      );
      await open(tester, 'studentFees.recordPayment');
      expect(find.byKey(const Key('document.pick')), findsNothing);
      expect(find.byKey(const Key('feePayment.save')), findsOneWidget);
    });

    testWidgets('holds Record payment back while the proof is still on its way', (tester) async {
      picking.result = pdf;
      final slow = Completer<UploadedFile>();
      when(
        () => files.upload(
          any(),
          purpose: any(named: 'purpose'),
          institutionId: any(named: 'institutionId'),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) => slow.future);
      await pumpStaff(tester);
      await open(tester, 'studentFees.recordPayment');
      await tapKey(tester, 'document.pick');
      expect(enabled(tester, 'feePayment.save'), isFalse);
      slow.complete(uploadedPdf);
      await tester.pumpAndSettle();
      expect(enabled(tester, 'feePayment.save'), isTrue);
    });
  });

  group('Cancel receipt', () {
    Future<void> openCancel(WidgetTester tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.cancel.r1');
    }

    testWidgets('names the receipt, and keeps it when the person says so', (tester) async {
      await openCancel(tester);
      expect(find.text('Cancel receipt GVS/2026-27/000123'), findsWidgets);
      await tapKey(tester, 'feeCancel.keep');
      expect(find.byKey(const Key('feeCancel.reason')), findsNothing);
      verifyNever(() => repository.cancelReceipt(any(), reason: any(named: 'reason')));
    });

    testWidgets('needs a reason of 5 characters, and sends it trimmed', (tester) async {
      when(() => repository.cancelReceipt(any(), reason: any(named: 'reason'))).thenAnswer((_) async => received);
      await openCancel(tester);
      await typeIn(tester, 'feeCancel.reason', ' ab ');
      await tapKey(tester, 'feeCancel.confirm');
      expect(find.text('Give a reason of at least 5 characters'), findsOneWidget);
      // Four characters are refused, five are taken (the spaces around do not count).
      await typeIn(tester, 'feeCancel.reason', ' abcd ');
      await tapKey(tester, 'feeCancel.confirm');
      expect(find.text('Give a reason of at least 5 characters'), findsOneWidget);
      verifyNever(() => repository.cancelReceipt(any(), reason: any(named: 'reason')));
      await typeIn(tester, 'feeCancel.reason', '  abcde  ');
      expect(find.text('Give a reason of at least 5 characters'), findsNothing);
      await tapKey(tester, 'feeCancel.confirm');
      verify(() => repository.cancelReceipt(received, reason: 'abcde')).called(1);
      expect(find.byKey(const Key('feeCancel.reason')), findsNothing);
      expect(find.text('Receipt GVS/2026-27/000123 cancelled.'), findsOneWidget);
      verify(() => repository.tab('p1', academicYearId: 'y1')).called(1);
    });

    testWidgets('says that the receipt was cancelled already, closes and reads the fees again', (tester) async {
      when(
        () => repository.cancelReceipt(any(), reason: any(named: 'reason')),
      ).thenAnswer((_) async => throw const ApiFailure(statusCode: 409, code: 'ALREADY_CANCELLED', message: 'x'));
      await openCancel(tester);
      await typeIn(tester, 'feeCancel.reason', 'Wrong student');
      await tapKey(tester, 'feeCancel.confirm');
      expect(find.byKey(const Key('feeCancel.reason')), findsNothing);
      expect(find.text('This receipt was already cancelled. The fees were read again.'), findsOneWidget);
      verify(() => repository.tab('p1', academicYearId: 'y1')).called(1);
    });

    testWidgets('says why another refusal came and stays open', (tester) async {
      when(() => repository.cancelReceipt(any(), reason: any(named: 'reason'))).thenAnswer(
        (_) async => throw const ApiFailure(statusCode: 409, code: 'REFERENCE_INACTIVE', message: 'x'),
      );
      await openCancel(tester);
      await typeIn(tester, 'feeCancel.reason', 'Wrong student');
      await tapKey(tester, 'feeCancel.confirm');
      expect(find.byKey(const Key('feePayment.error')), findsOneWidget);
      expect(find.byKey(const Key('feeCancel.reason')), findsOneWidget);
    });

    testWidgets('fits a large text scale', (tester) async {
      await pumpStaff(tester, textScale: 2, size: const Size(360, 800));
      await open(tester, 'studentFees.cancel.r1');
      expect(find.byKey(const Key('feeCancel.reason')), findsOneWidget);
      expect(clippedParagraphs(tester, unbreakable: 360 - 6 * 16), isEmpty);
    });
  });
}
