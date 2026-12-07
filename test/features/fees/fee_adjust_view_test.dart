import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_page.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/fees.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

/// Modify Fees on a student's Fees tab (FEE-08 to FEE-11): the sheets an Owner or an Admin changes the account in.
void main() {
  late MockFeesRepository repository;
  setUpAll(() => registerFallbackValue(feeAccount));
  setUp(() {
    repository = MockFeesRepository();
    getIt
      ..registerSingleton<FeesRepository>(repository)
      ..registerSingleton<FileOpening>(MockFileOpening())
      ..registerSingleton<AcademicYearsRepository>(MockAcademicYearsRepository());
    when(() => getIt<AcademicYearsRepository>().years('i1')).thenAnswer((_) async => [currentYear, earlierYear]);
    when(() => repository.account('p1')).thenAnswer((_) async => feeAccount);
  });
  tearDown(getIt.reset);

  const args = StudentFeesArgs(studentId: 'p1', name: 'Asha Rao', institutionId: 'i1');

  Future<void> pumpStaff(WidgetTester tester, {double textScale = 1, Size size = const Size(400, 2400)}) async {
    await tester.pumpAppScaled(
      const StudentFeesPage(args: args),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  const changed = FeeAccount(
    id: 'a1',
    version: 5,
    academicYearId: 'y1',
    summary: FeeAccountSummary(
      totalPayableAmount: '37000.00',
      paidAmount: '20000.00',
      balanceAmount: '17000.00',
      paymentStatus: FeePaymentStatus.partiallyPaid,
    ),
    breakdown: FeeBreakdown(
      lines: [],
      baseAmount: '42000.00',
      categoryDiscountAmount: '2500.00',
      additionalConcessionAmount: '2500.00',
    ),
    instalments: [],
    receipts: [],
  );

  Future<void> open(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(find.byKey(Key(key)), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> typeIn(WidgetTester tester, String key, String text) async {
    await tester.enterText(find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField)), text);
    await tester.pumpAndSettle();
  }

  bool saveEnabled(WidgetTester tester) =>
      tester
          .widget<ButtonStyleButton>(
            find.descendant(
              of: find.byKey(const Key('feeAdjust.save')),
              matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
            ),
          )
          .onPressed !=
      null;

  group('Modify Fees', () {
    testWidgets('starts from the discount and note the account has, and shows the Total Payable it would leave', (
      tester,
    ) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      expect(find.text('Modify Fees'), findsWidgets);
      expect(find.widgetWithText(TextField, '1500.00'), findsOneWidget);
      expect(find.text('Sibling concession'), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const Key('feeAdjust.newTotal')), matching: find.text('₹38,000.00')),
        findsOneWidget,
      );
      await typeIn(tester, 'feeAdjust.amount', '2500');
      expect(
        find.descendant(of: find.byKey(const Key('feeAdjust.newTotal')), matching: find.text('₹37,000.00')),
        findsOneWidget,
      );
    });

    testWidgets('sends the amount and the note, shows what the server answered, and says it worked', (tester) async {
      when(
        () => repository.setConcession(feeAccount, amount: '2500.00', note: 'Staff child'),
      ).thenAnswer((_) async => changed);
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await typeIn(tester, 'feeAdjust.amount', '2500');
      await typeIn(tester, 'feeAdjust.note', 'Staff child');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      verify(() => repository.setConcession(feeAccount, amount: '2500.00', note: 'Staff child')).called(1);
      expect(find.byKey(const Key('feeAdjust.amount')), findsNothing);
      expect(find.text('Fees updated successfully'), findsOneWidget);
      expect(find.text('₹37,000.00'), findsWidgets);
      // The tab did not read the account again: the answer is the account.
      verify(() => repository.account('p1')).called(1);
    });

    testWidgets('does not send an amount that is not one, or more than the categories leave to pay', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await typeIn(tester, 'feeAdjust.amount', '39500.01');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feeAdjust.amount')), findsOneWidget);
      expect(find.text('Discount cannot exceed total fee'), findsOneWidget);
      verifyNever(
        () => repository.setConcession(
          any(),
          amount: any(named: 'amount'),
          note: any(named: 'note'),
        ),
      );
    });

    testWidgets('takes the discount off when the amount is emptied', (tester) async {
      when(() => repository.setConcession(feeAccount, amount: '0.00', note: 'Sibling concession'))
          .thenAnswer((_) async => changed);
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await typeIn(tester, 'feeAdjust.amount', '');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      verify(() => repository.setConcession(feeAccount, amount: '0.00', note: 'Sibling concession')).called(1);
    });

    testWidgets('keeps the sheet open with the refusal of the server, and lets the person try again', (tester) async {
      when(() => repository.setConcession(feeAccount, amount: '1500.00', note: 'Sibling concession')).thenAnswer(
        (_) async => throw const ApiFailure(statusCode: 422, code: 'DISCOUNT_EXCEEDS_TOTAL', message: 'x'),
      );
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('feeAdjust.error')),
          matching: find.text('Discount cannot exceed total fee'),
        ),
        findsOneWidget,
      );
      expect(saveEnabled(tester), isTrue);
    });

    for (final (code, text) in [
      (
        'WOULD_OVERPAY',
        'This student has already paid more than the new Total Payable. Cancel a receipt, or give a smaller discount.',
      ),
      ('REFERENCE_INACTIVE', 'This academic year is closed, so its fees cannot be changed.'),
    ]) {
      testWidgets('says what $code means', (tester) async {
        when(() => repository.setConcession(feeAccount, amount: '1500.00', note: 'Sibling concession')).thenAnswer(
          (_) async => throw ApiFailure(statusCode: 409, code: code, message: 'x'),
        );
        await pumpStaff(tester);
        await open(tester, 'studentFees.modify');
        await tester.tap(find.byKey(const Key('feeAdjust.save')));
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: find.byKey(const Key('feeAdjust.error')), matching: find.text(text)),
          findsOneWidget,
        );
      });
    }

    testWidgets('closes when someone else changed the fees, and reads them again', (tester) async {
      when(() => repository.setConcession(feeAccount, amount: '1500.00', note: 'Sibling concession')).thenAnswer(
        (_) async => throw const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'),
      );
      await pumpStaff(tester);
      when(() => repository.account('p1', academicYearId: 'y1')).thenAnswer((_) async => changed);
      await open(tester, 'studentFees.modify');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feeAdjust.amount')), findsNothing);
      expect(find.text('Someone else changed these fees. They were read again.'), findsOneWidget);
      expect(find.text('₹37,000.00'), findsWidgets);
      verify(() => repository.account('p1', academicYearId: 'y1')).called(1);
    });

    testWidgets('never shows a New Total Payable below zero', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await typeIn(tester, 'feeAdjust.amount', '99999');
      expect(
        find.descendant(of: find.byKey(const Key('feeAdjust.newTotal')), matching: find.text('₹0.00')),
        findsOneWidget,
      );
    });

    testWidgets('cannot be backed away or swiped away while the change is on its way, and then shows the change', (
      tester,
    ) async {
      final slow = Completer<FeeAccount>();
      when(
        () => repository.setConcession(feeAccount, amount: '1500.00', note: 'Sibling concession'),
      ).thenAnswer((_) => slow.future);
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pump();
      // The back button, a tap outside the sheet and a swipe down all leave it where it is.
      await tester.binding.handlePopRoute();
      await tester.pump();
      expect(find.byKey(const Key('feeAdjust.amount')), findsOneWidget);
      await tester.tapAt(const Offset(200, 20));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('feeAdjust.amount')), findsOneWidget);
      await tester.drag(find.byKey(const Key('feeAdjust.amount')), const Offset(0, 600));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('feeAdjust.amount')), findsOneWidget);
      slow.complete(changed);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feeAdjust.amount')), findsNothing);
      expect(find.text('Fees updated successfully'), findsOneWidget);
      expect(find.text('₹37,000.00'), findsWidgets);
    });

    testWidgets('closes with nothing changed when the person cancels', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.modify');
      await tester.tap(find.byKey(const Key('feeAdjust.cancel')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feeAdjust.amount')), findsNothing);
      expect(find.text('Fees updated successfully'), findsNothing);
    });
  });

  group('the discount for one category', () {
    testWidgets('shows what the structure gives and the most that can be added, and sends the amount', (tester) async {
      when(() => repository.setLineDiscount(feeAccount, 'k2', '300.00')).thenAnswer((_) async => changed);
      await pumpStaff(tester);
      await open(tester, 'studentFees.lineDiscount.k2');
      expect(find.text('Discount for Transport'), findsOneWidget);
      expect(find.text('The most you can give: ₹12,000.00'), findsOneWidget);
      await typeIn(tester, 'feeAdjust.amount', '300');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      verify(() => repository.setLineDiscount(feeAccount, 'k2', '300.00')).called(1);
      expect(find.text('Fees updated successfully'), findsOneWidget);
    });

    testWidgets('opens from a screen reader as well, as an enabled button that takes the tap', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpStaff(tester);
      final edit = find.semantics.byLabel('Edit discount for Transport');
      await tester.ensureVisible(find.byKey(const Key('studentFees.lineDiscount.k2')));
      await tester.pumpAndSettle();
      expect(
        edit.evaluate().single,
        isSemantics(isButton: true, isEnabled: true, hasEnabledState: true, hasTapAction: true),
      );
      tester.semantics.tap(edit);
      await tester.pumpAndSettle();
      expect(find.text('Discount for Transport'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('does not send more than the category costs after the structure discount', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.lineDiscount.k1');
      expect(find.text('The most you can give: ₹28,000.00'), findsOneWidget);
      await typeIn(tester, 'feeAdjust.amount', '28000.01');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      expect(find.text("Enter an amount, no more than the category's amount"), findsNothing);
      verifyNever(() => repository.setLineDiscount(any(), any(), any()));
      expect(find.byKey(const Key('feeAdjust.amount')), findsOneWidget);
    });
  });

  group('the instalments', () {
    testWidgets('start as they are, and Save waits until they add up to the Total Payable', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.editInstalments');
      expect(find.text('The instalments add up to the Total Payable.'), findsOneWidget);
      expect(saveEnabled(tester), isTrue);
      await typeIn(tester, 'feeAdjust.instalment.2', '9000');
      expect(find.text('Left to share: ₹500.00'), findsOneWidget);
      expect(saveEnabled(tester), isFalse);
      await typeIn(tester, 'feeAdjust.instalment.2', '10000');
      expect(find.text('Over by ₹500.00'), findsOneWidget);
      expect(saveEnabled(tester), isFalse);
      await typeIn(tester, 'feeAdjust.instalment.2', '9000');
      await typeIn(tester, 'feeAdjust.instalment.3', '10000');
      expect(find.text('The instalments add up to the Total Payable.'), findsOneWidget);
      expect(saveEnabled(tester), isTrue);
    });

    testWidgets('send every amount in order, and show the account the server answered', (tester) async {
      when(
        () => repository.setInstalments(feeAccount, ['19000.00', '9000.00', '10000.00']),
      ).thenAnswer((_) async => changed);
      await pumpStaff(tester);
      await open(tester, 'studentFees.editInstalments');
      await typeIn(tester, 'feeAdjust.instalment.2', '9000');
      await typeIn(tester, 'feeAdjust.instalment.3', '10000');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      verify(() => repository.setInstalments(feeAccount, ['19000.00', '9000.00', '10000.00'])).called(1);
      expect(find.text('Fees updated successfully'), findsOneWidget);
    });

    testWidgets('do not add up while a field is not an amount', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.editInstalments');
      await typeIn(tester, 'feeAdjust.instalment.3', '');
      expect(find.text('Please enter a valid amount'), findsNWidgets(2));
      // The line below the fields does not claim they add up while one is not an amount.
      expect(tester.widget<Text>(find.byKey(const Key('feeAdjust.difference'))).data, 'Please enter a valid amount');
      expect(find.text('The instalments add up to the Total Payable.'), findsNothing);
      expect(saveEnabled(tester), isFalse);
    });

    testWidgets('say why the server refused them', (tester) async {
      when(() => repository.setInstalments(feeAccount, any())).thenAnswer(
        (_) async => throw const ApiFailure(statusCode: 422, code: 'INSTALMENTS_DONT_ADD_UP', message: 'x'),
      );
      await pumpStaff(tester);
      await open(tester, 'studentFees.editInstalments');
      await tester.tap(find.byKey(const Key('feeAdjust.save')));
      await tester.pumpAndSettle();
      expect(find.text('The instalments must add up to the Total Payable.'), findsWidgets);
    });
  });

  group('reverting the additional discount', () {
    testWidgets('asks first, and says what it does', (tester) async {
      await pumpStaff(tester);
      await open(tester, 'studentFees.revert');
      expect(find.text('Revert the additional discount?'), findsOneWidget);
      verifyNever(() => repository.revertConcession(any()));
      await tester.tap(find.byKey(const Key('feeAdjust.cancel')));
      await tester.pumpAndSettle();
      verifyNever(() => repository.revertConcession(any()));
    });

    testWidgets('takes it off when confirmed, and says so', (tester) async {
      when(() => repository.revertConcession(feeAccount)).thenAnswer((_) async => changed);
      await pumpStaff(tester);
      await open(tester, 'studentFees.revert');
      await tester.tap(find.byKey(const Key('feeAdjust.revert')));
      await tester.pumpAndSettle();
      verify(() => repository.revertConcession(feeAccount)).called(1);
      expect(find.text('Additional discount reverted successfully'), findsOneWidget);
    });

    testWidgets('is not offered when there is no additional discount', (tester) async {
      when(() => repository.account('p1')).thenAnswer(
        (_) async => FeeAccount(
          id: feeAccount.id,
          version: feeAccount.version,
          academicYearId: 'y1',
          summary: feeAccount.summary,
          breakdown: FeeBreakdown(
            lines: feeAccount.breakdown.lines,
            baseAmount: feeAccount.breakdown.baseAmount,
            categoryDiscountAmount: feeAccount.breakdown.categoryDiscountAmount,
            additionalConcessionAmount: '0.00',
          ),
          instalments: feeAccount.instalments,
          receipts: feeAccount.receipts,
        ),
      );
      await pumpStaff(tester);
      expect(find.byKey(const Key('studentFees.revert')), findsNothing);
      expect(find.byKey(const Key('studentFees.modify')), findsOneWidget);
    });
  });

  group("a parent's", () {
    testWidgets('tab has none of the controls', (tester) async {
      const diya = LinkedChild(studentId: 'p1', firstName: 'Diya', institutionName: 'Green Valley', isBlocked: false);
      final children = _MockActiveChildBloc();
      when(() => children.state).thenReturn(const ActiveChildReady(children: [diya], selected: diya));
      when(() => repository.account('p1')).thenAnswer((_) async => parentFeeAccount);
      await tester.pumpAppScaled(
        BlocProvider<ActiveChildBloc>.value(value: children, child: const ChildFeesPage()),
        size: const Size(400, 2400),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('studentFees.summary')), findsOneWidget);
      expect(find.byKey(const Key('studentFees.modify')), findsNothing);
      expect(find.byKey(const Key('studentFees.editInstalments')), findsNothing);
      expect(find.byKey(const Key('studentFees.revert')), findsNothing);
      expect(find.byKey(const Key('studentFees.lineDiscount.k1')), findsNothing);
    });
  });

  group('on a small phone with large text', () {
    for (final (name, key) in [
      ('Modify Fees', 'studentFees.modify'),
      ('the instalments', 'studentFees.editInstalments'),
      ('the discount for a category', 'studentFees.lineDiscount.k1'),
      ('the revert', 'studentFees.revert'),
    ]) {
      testWidgets('$name is not clipped', (tester) async {
        await pumpStaff(tester, textScale: 2, size: const Size(320, 1400));
        await open(tester, key);
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
      });
    }
  });
}
