import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fees_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_payment_chip.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_structure_form_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fees_page.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_filters_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/fees.dart';
import '../../helpers/opened_routes.dart';
import '../../helpers/photo_links.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/students.dart';

class _MockFeesBloc extends MockBloc<FeesEvent, FeesState> implements FeesBloc;

class _MockFiltersBloc extends MockBloc<StudentFiltersEvent, StudentFiltersState> implements StudentFiltersBloc;

const _filter = StudentFilter(academicYearId: 'y1', classId: 'c1');

FeesLoaded _loaded({
  FeeStructure? structure = feeStructure,
  FeeSummary summary = feeSummary,
  List<FeeStudentRow> students = const [ashaFees, balaFees],
  bool hasMore = false,
  bool loadingMore = false,
  ApiFailure? moreFailure,
  bool deleting = false,
  ApiFailure? deleteFailure,
  FeePaymentStatus? status,
  bool changingStatus = false,
  ApiFailure? statusFailure,
}) => FeesLoaded(
  _filter,
  structure,
  summary,
  students,
  hasMore: hasMore,
  loadingMore: loadingMore,
  moreFailure: moreFailure,
  deleting: deleting,
  deleteFailure: deleteFailure,
  status: status,
  changingStatus: changingStatus,
  statusFailure: statusFailure,
);

void main() {
  late _MockFeesBloc bloc;
  late _MockFiltersBloc filters;
  setUpAll(() {
    registerFallbackValue(const FeesRefreshed());
    registerFallbackValue(const StudentFiltersStarted());
  });
  setUp(() {
    bloc = _MockFeesBloc();
    filters = _MockFiltersBloc();
    when(() => bloc.institutionId).thenReturn('i1');
    when(() => bloc.isClosed).thenReturn(false);
    when(() => filters.state).thenReturn(const StudentFiltersReady(studentOptions, filter: _filter));
  });

  Widget screen() => Scaffold(
    body: MultiBlocProvider(
      providers: [
        BlocProvider<FeesBloc>.value(value: bloc),
        BlocProvider<StudentFiltersBloc>.value(value: filters),
      ],
      child: const FeesView(),
    ),
  );

  Future<void> pump(
    WidgetTester tester,
    FeesState state, {
    double textScale = 1,
    Size size = const Size(400, 1400),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(screen(), textScale: textScale, size: size);
  }

  Finder button(String key) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));

  group('shows', () {
    testWidgets('a person can reach and read every control: tap targets, labels and text contrast', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, _loaded());
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('the breakdown with each category, its discount and the total, and the tiles', (tester) async {
      await pump(tester, _loaded());
      final card = find.byKey(const Key('fees.breakdown'));
      expect(find.descendant(of: card, matching: find.text('Fees Breakdown')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Whole class')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Tuition')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('Transport')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.textContaining('₹2,000.00')), findsOneWidget);
      expect(find.descendant(of: card, matching: find.text('₹38,000.00')), findsOneWidget);
    });

    testWidgets('what is collected, with how far along it is, beside what is pending', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, _loaded());
      await tester.pumpAndSettle();
      final tiles = find.byKey(const Key('fees.tiles'));
      expect(find.descendant(of: tiles, matching: find.text('Collected')), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.text('₹20,000')), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.text('26%')), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.text('of ₹76,000')), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.text('Pending')), findsOneWidget);
      expect(find.descendant(of: tiles, matching: find.text('₹56,000')), findsOneWidget);
      expect(
        tester.getSemantics(find.byType(AppProgressBar)),
        isSemantics(label: 'Fees collected, 26% of ₹76,000', value: '26%'),
      );
      semantics.dispose();
    });

    for (final (paid, pending, shown) in const [
      ('99800.00', '200.00', '99%'),
      ('100.00', '99900.00', '1%'),
      ('100000.00', '0.00', '100%'),
      ('0.00', '100000.00', '0%'),
    ]) {
      testWidgets('says $shown of 100000.00 when $paid is paid and $pending pending, never 100% or 0% falsely', (
        tester,
      ) async {
        await pump(
          tester,
          _loaded(
            summary: FeeSummary(
              studentCount: 2,
              totalFeesAmount: '100000.00',
              paidAmount: paid,
              pendingAmount: pending,
              owingStudentCount: 1,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.descendant(of: find.byKey(const Key('fees.tiles')), matching: find.text(shown)), findsOneWidget);
      });
    }

    testWidgets('the tiles have no bar or percent while nothing is billed', (tester) async {
      await pump(
        tester,
        _loaded(
          summary: const FeeSummary(
            studentCount: 0,
            totalFeesAmount: '0.00',
            paidAmount: '0.00',
            pendingAmount: '0.00',
            owingStudentCount: 1,
          ),
          students: const [],
        ),
      );
      expect(find.byType(AppProgressBar), findsNothing);
      expect(find.textContaining('%'), findsNothing);
    });

    testWidgets('who owes the pending amount, in words, under it', (tester) async {
      await pump(tester, _loaded());
      expect(
        find.descendant(of: find.byKey(const Key('fees.tiles')), matching: find.text('2 students owe')),
        findsOneWidget,
      );
    });

    testWidgets('the chip of who owes is red, as the pending amount it sits under', (tester) async {
      await pump(tester, _loaded());
      final chip = tester.widget<StatusChip>(find.widgetWithText(StatusChip, '2 students owe'));
      expect(chip.tone, StatusTone.error);
    });

    testWidgets('the list of students ends above the Add Fees button, at the end of a long list', (tester) async {
      await pump(
        tester,
        _loaded(students: List.filled(14, ashaFees)),
        size: const Size(400, 700),
      );
      await tester.drag(find.byType(ListView), const Offset(0, -6000));
      await tester.pumpAndSettle();
      final last = tester.getRect(find.byType(RowCard).last);
      final fab = tester.getRect(find.byKey(const Key('fees.add')));
      expect(last.bottom, lessThanOrEqualTo(fab.top), reason: 'the list leaves room under its last row');
    });

    testWidgets('says 1 student owes for one, and nothing when nobody does', (tester) async {
      await pump(
        tester,
        _loaded(
          summary: const FeeSummary(
            studentCount: 3,
            totalFeesAmount: '100.00',
            paidAmount: '0.00',
            pendingAmount: '100.00',
            owingStudentCount: 1,
          ),
        ),
      );
      expect(find.text('1 student owes'), findsOneWidget);
    });

    testWidgets('has no chip of who owes when nobody does', (tester) async {
      await pump(
        tester,
        _loaded(
          summary: const FeeSummary(
            studentCount: 3,
            totalFeesAmount: '100.00',
            paidAmount: '100.00',
            pendingAmount: '0.00',
            owingStudentCount: 0,
          ),
        ),
      );
      expect(find.textContaining('owe'), findsNothing);
    });

    testWidgets('the totals first, then the breakdown they are over, then the students', (tester) async {
      await pump(tester, _loaded());
      double top(String key) => tester.getTopLeft(find.byKey(Key(key))).dy;
      expect(top('fees.tiles'), lessThan(top('fees.breakdown')));
      expect(top('fees.breakdown'), lessThan(top('fees.students')));
    });

    testWidgets('the students as rows of one glass card, under how many there are', (tester) async {
      await pump(tester, _loaded());
      expect(find.byKey(const Key('fees.count')), findsOneWidget);
      expect(find.text('2 students'), findsOneWidget);
      final card = find.byKey(const Key('fees.students'));
      expect(find.byType(RowCard), findsOneWidget);
      expect(find.descendant(of: card, matching: find.byKey(const ValueKey('fees.student.p1'))), findsOneWidget);
      expect(find.descendant(of: card, matching: find.byKey(const ValueKey('fees.student.p2'))), findsOneWidget);
    });

    testWidgets('a pressed student row inks the whole width of the card', (tester) async {
      await pump(tester, _loaded());
      final ink = find.descendant(of: find.byType(PersonListTile).first, matching: find.byType(RingInkWell));
      expect(tester.getSize(ink).width, tester.getSize(find.byKey(const Key('fees.students'))).width);
    });

    testWidgets('keeps the avatar the card padding inside it', (tester) async {
      await pump(tester, _loaded());
      expect(
        tester.getRect(find.byType(UserAvatar).first).left,
        tester.getRect(find.byKey(const Key('fees.students'))).left + AppSpacing.md,
      );
    });

    testWidgets('says 1 student for one', (tester) async {
      await pump(
        tester,
        _loaded(
          summary: const FeeSummary(
            studentCount: 1,
            totalFeesAmount: '100.00',
            paidAmount: '0.00',
            pendingAmount: '100.00',
            owingStudentCount: 1,
          ),
        ),
      );
      expect(find.text('1 student'), findsOneWidget);
    });

    testWidgets('the due date of each instalment on the breakdown card, in order', (tester) async {
      await pump(tester, _loaded());
      final card = find.byKey(const Key('fees.breakdown'));
      expect(find.descendant(of: card, matching: find.text('Instalments')), findsOneWidget);
      for (final (key, label, date) in [
        ('fees.instalment.1', 'Instalment 1', '15-06-2026'),
        ('fees.instalment.2', 'Instalment 2', '15-11-2026'),
      ]) {
        final row = find.descendant(of: card, matching: find.byKey(ValueKey(key)));
        expect(find.descendant(of: row, matching: find.text(label)), findsOneWidget);
        expect(find.descendant(of: row, matching: find.text(date)), findsOneWidget);
      }
    });

    testWidgets('a section structure as one for the whole section', (tester) async {
      await pump(tester, _loaded(structure: sectionFeeStructure));
      expect(find.text('Whole section'), findsOneWidget);
    });

    testWidgets('each student with what they paid and what is pending, and a status', (tester) async {
      await pump(tester, _loaded());
      final asha = find.byKey(const ValueKey('fees.student.p1'));
      expect(find.descendant(of: asha, matching: find.text('Asha Rao')), findsOneWidget);
      expect(find.descendant(of: asha, matching: find.text('Section A · Roll 7 · Admission ID A-101')), findsOneWidget);
      expect(find.descendant(of: asha, matching: find.text('Partially paid')), findsOneWidget);
      expect(find.descendant(of: asha, matching: find.text('Pending ₹18,000.00')), findsOneWidget);
      expect(find.descendant(of: asha, matching: find.textContaining('Paid ₹')), findsNothing);
      expect(
        find.descendant(
          of: asha,
          matching: avatarOf('Asha Rao', photoFileId: 'f1'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a student no structure bills as having none', (tester) async {
      await pump(tester, _loaded());
      final bala = find.byKey(const ValueKey('fees.student.p2'));
      expect(find.descendant(of: bala, matching: find.text('Bala')), findsOneWidget);
      expect(find.descendant(of: bala, matching: find.text('Section A · Roll 8')), findsOneWidget);
      expect(find.descendant(of: bala, matching: find.text('No fees structure')), findsOneWidget);
      expect(find.descendant(of: bala, matching: find.textContaining('Paid')), findsNothing);
      expect(find.descendant(of: bala, matching: avatarOf('Bala')), findsOneWidget);
    });

    testWidgets('the three payment statuses, with what is still to pay, or what was paid once it is all paid', (
      tester,
    ) async {
      FeeStudentRow row(String id, FeePaymentStatus status) => FeeStudentRow(
        studentId: id,
        firstName: id,
        lastName: null,
        rollNumber: '1',
        account: FeeAccountBrief(
          id: 'a$id',
          totalPayableAmount: '100.00',
          paidAmount: status == FeePaymentStatus.fullyPaid ? '100.00' : '0.00',
          balanceAmount: status == FeePaymentStatus.fullyPaid ? '0.00' : '100.00',
          paymentStatus: status,
        ),
      );
      await pump(
        tester,
        _loaded(
          students: [
            row('s1', FeePaymentStatus.notPaid),
            row('s2', FeePaymentStatus.partiallyPaid),
            row('s3', FeePaymentStatus.fullyPaid),
          ],
        ),
      );
      expect(find.text('Not paid'), findsOneWidget);
      expect(find.text('Partially paid'), findsOneWidget);
      expect(find.text('Fully paid'), findsOneWidget);
      expect(find.text('Pending ₹100.00'), findsNWidgets(2));
      expect(find.text('Paid ₹100.00'), findsOneWidget);
      expect(find.text('Pending ₹0.00'), findsNothing);
    });

    testWidgets('a row under a long name starts its amount and its chip at the same edge', (tester) async {
      const long = FeeStudentRow(
        studentId: 's1',
        firstName: 'Ravi',
        lastName: 'Venkataraghavan',
        rollNumber: '1',
        account: FeeAccountBrief(
          id: 'as1',
          totalPayableAmount: '37000.00',
          paidAmount: '0.00',
          balanceAmount: '37000.00',
          paymentStatus: FeePaymentStatus.notPaid,
        ),
      );
      await pump(tester, _loaded(students: const [long]));
      final name = tester.getRect(find.text('Ravi Venkataraghavan'));
      final amount = tester.getRect(find.text('Pending ₹37,000.00'));
      expect(amount.top, greaterThan(name.bottom));
      expect(amount.left, name.left);
      expect(tester.getRect(find.byType(FeePaymentChip)).left, name.left);
      // And a second line of the amount would start there too.
      expect(tester.widget<Text>(find.text('Pending ₹37,000.00')).textAlign, TextAlign.start);
    });

    testWidgets('a row whose amount would not fit beside the name puts it under, whole', (tester) async {
      // The name fits its half of this width; the test font's figures do not.
      await pump(tester, _loaded(students: const [ashaFees]), size: const Size(340, 1400));
      final row = find.byKey(const ValueKey('fees.student.p1'));
      final amount = find.descendant(of: row, matching: find.textContaining('₹'));
      expect(tester.getRect(amount).left, tester.getRect(find.text('Asha Rao')).left);
    });

    testWidgets('a row beside a short name ends its amount and its chip at the same edge', (tester) async {
      // Wide enough for the test font's figures beside the name.
      await pump(tester, _loaded(students: const [ashaFees]), size: const Size(600, 1400));
      final row = find.byKey(const ValueKey('fees.student.p1'));
      final chip = find.descendant(of: row, matching: find.byType(FeePaymentChip));
      final amount = find.descendant(of: row, matching: find.textContaining('₹'));
      final name = tester.getRect(find.text('Asha Rao'));
      expect(tester.getRect(amount).left, greaterThan(name.right));
      expect(tester.getRect(chip).right, tester.getRect(amount).right);
      expect(tester.widget<Text>(amount).textAlign, TextAlign.end);
    });
  });

  group('states', () {
    testWidgets('ask for a class before anything is read, and still offer Add Fees', (tester) async {
      await pump(tester, const FeesChooseClass());
      expect(find.byKey(const Key('fees.chooseClass')), findsOneWidget);
      expect(find.text('Choose a class'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('fees.add')), matching: find.text('Add Fees')), findsOneWidget);
      expect(find.byKey(const Key('fees.add')), findsOneWidget);
    });

    testWidgets('show a skeleton while it loads, and keep Add Fees, so it does not flicker', (tester) async {
      await pump(tester, const FeesLoading());
      expect(find.byKey(const Key('fees.loading')), findsOneWidget);
      expect(find.byKey(const Key('fees.add')), findsOneWidget);
    });

    testWidgets('say a class has no structure, with the tiles still showing', (tester) async {
      await pump(tester, _loaded(structure: null));
      expect(find.byKey(const Key('fees.noStructure')), findsOneWidget);
      expect(find.text('No fees structure yet'), findsOneWidget);
      expect(find.byKey(const Key('fees.breakdown')), findsNothing);
      expect(find.byKey(const Key('fees.tiles')), findsOneWidget);
    });

    testWidgets('say a class has no students', (tester) async {
      await pump(tester, _loaded(students: const []));
      expect(find.byKey(const Key('fees.noStudents')), findsOneWidget);
      expect(find.text('No students found in this class'), findsOneWidget);
    });

    testWidgets('say what went wrong, and try again', (tester) async {
      when(() => filters.state).thenReturn(const StudentFiltersReady(studentOptions, filter: _filter));
      await pump(tester, const FeesFailed(ApiFailure.network()));
      expect(find.byKey(const Key('fees.failed')), findsOneWidget);
      expect(find.text("Can't reach the server. Check your connection and try again."), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const FeesRefreshed())).called(1);
      verifyNever(() => filters.add(any()));
    });

    testWidgets('on a failure, try the filters again too when they had failed', (tester) async {
      when(() => filters.state).thenReturn(const StudentFiltersFailed(ApiFailure.network()));
      await pump(tester, const FeesFailed(ApiFailure.network()));
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const FeesRefreshed())).called(1);
      verify(() => filters.add(const StudentFiltersStarted())).called(1);
    });

    testWidgets('say the person may not see fees, without a Try again', (tester) async {
      await pump(tester, const FeesFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
      expect(find.text("You don't have access to this."), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  });

  group('Load more', () {
    testWidgets('is offered while more pages remain, and asks for the next', (tester) async {
      await pump(tester, _loaded(hasMore: true));
      await tester.ensureVisible(find.byKey(const Key('fees.loadMore')));
      await tester.tap(find.text('Load more'));
      verify(() => bloc.add(const FeesMoreRequested())).called(1);
    });

    testWidgets('is not offered on the last page', (tester) async {
      await pump(tester, _loaded());
      expect(find.byKey(const Key('fees.loadMore')), findsNothing);
    });

    testWidgets('waits while a page loads', (tester) async {
      await pump(tester, _loaded(hasMore: true, loadingMore: true));
      expect(tester.widget<ButtonStyleButton>(button('fees.loadMore')).onPressed, isNull);
    });

    testWidgets('says why a page failed, above the button that tries again', (tester) async {
      await pump(tester, _loaded(hasMore: true, moreFailure: const ApiFailure.network()));
      await tester.scrollUntilVisible(
        find.byKey(const Key('fees.loadMore')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(const Key('fees.moreError')), findsOneWidget);
      expect(find.byKey(const Key('fees.loadMore')), findsOneWidget);
    });
  });

  group('status chips', () {
    Finder chip(String label) =>
        find.descendant(of: find.byKey(const Key('fees.statusChips')), matching: find.text(label));

    testWidgets('are All, Paid, Partial and Due, with All chosen', (tester) async {
      await pump(tester, _loaded());
      for (final label in ['All', 'Paid', 'Partial', 'Due']) {
        expect(chip(label), findsOneWidget);
      }
      expect(
        tester.getSemantics(chip('All')),
        isSemantics(isButton: true, hasSelectedState: true, isSelected: true, hasTapAction: true, label: 'All'),
      );
    });

    for (final (label, status) in [
      ('Paid', FeePaymentStatus.fullyPaid),
      ('Partial', FeePaymentStatus.partiallyPaid),
      ('Due', FeePaymentStatus.notPaid),
      ('All', null),
    ]) {
      testWidgets('$label asks for ${status ?? 'every student'}', (tester) async {
        await pump(tester, _loaded(status: status == null ? FeePaymentStatus.notPaid : null));
        await tester.tap(chip(label));
        verify(() => bloc.add(FeesStatusChosen(status))).called(1);
      });
    }

    testWidgets('mark the one chosen', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, _loaded(status: FeePaymentStatus.partiallyPaid));
      expect(
        tester.getSemantics(chip('Partial')),
        isSemantics(isSelected: true, hasSelectedState: true, isButton: true, hasTapAction: true, label: 'Partial'),
      );
      expect(
        tester.getSemantics(chip('All')),
        isSemantics(isSelected: false, hasSelectedState: true, isButton: true, hasTapAction: true, label: 'All'),
      );
      semantics.dispose();
    });

    testWidgets('are there when the status chosen has no students, so All can be chosen again', (tester) async {
      await pump(tester, _loaded(status: FeePaymentStatus.fullyPaid, students: const []));
      expect(find.byKey(const Key('fees.noneWithStatus')), findsOneWidget);
      expect(find.text('No students here'), findsOneWidget);
      expect(find.byKey(const Key('fees.noStudents')), findsNothing);
      expect(chip('All'), findsOneWidget);
    });

    testWidgets('are not there for a class with no students', (tester) async {
      await pump(
        tester,
        _loaded(
          summary: const FeeSummary(
            studentCount: 0,
            totalFeesAmount: '0.00',
            paidAmount: '0.00',
            pendingAmount: '0.00',
            owingStudentCount: 0,
          ),
          students: const [],
        ),
      );
      expect(find.byKey(const Key('fees.statusChips')), findsNothing);
      expect(find.byKey(const Key('fees.noStudents')), findsOneWidget);
    });

    testWidgets('leave out how many students there are while a status is chosen, as that is not the count shown', (
      tester,
    ) async {
      await pump(tester, _loaded(status: FeePaymentStatus.notPaid, students: const [balaFees]));
      expect(find.byKey(const Key('fees.count')), findsNothing);
      expect(find.byKey(const ValueKey('fees.student.p2')), findsOneWidget);
    });

    testWidgets('dim the list of before while the new one is read, and keep it', (tester) async {
      await pump(tester, _loaded(status: FeePaymentStatus.notPaid, changingStatus: true));
      expect(
        tester
            .widget<Opacity>(
              find.ancestor(of: find.byKey(const Key('fees.list')), matching: find.byType(Opacity)).first,
            )
            .opacity,
        0.5,
      );
      expect(find.byKey(const ValueKey('fees.student.p1')), findsOneWidget);
    });

    testWidgets('say why a status could not be read, above the list of before', (tester) async {
      await pump(tester, _loaded(statusFailure: const ApiFailure.network()));
      expect(find.byKey(const Key('fees.statusError')), findsOneWidget);
      expect(find.byKey(const ValueKey('fees.student.p1')), findsOneWidget);
    });

    testWidgets('keep Load more waiting while a status is read', (tester) async {
      await pump(tester, _loaded(hasMore: true, changingStatus: true));
      await tester.scrollUntilVisible(
        find.byKey(const Key('fees.loadMore')),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.widget<ButtonStyleButton>(button('fees.loadMore')).onPressed, isNull);
    });
  });

  group('filters', () {
    testWidgets('are the year, the class and the section, shown as chosen', (tester) async {
      await pump(tester, _loaded());
      expect(find.text('Academic year: 2026-2027'), findsOneWidget);
      expect(find.text('Class: Class 1'), findsOneWidget);
      expect(find.text('Section'), findsOneWidget);
    });

    testWidgets('send the filter a change of the state carries to the bloc', (tester) async {
      whenListen(
        filters,
        Stream.value(const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c2'))),
        initialState: const StudentFiltersReady(studentOptions),
      );
      await pump(tester, const FeesChooseClass());
      await tester.pump();
      verify(() => bloc.add(const FeesFiltered(StudentFilter(classId: 'c2')))).called(1);
    });

    testWidgets('open a sheet of choices, and send the one picked', (tester) async {
      await pump(tester, _loaded());
      await tester.tap(find.text('Section'));
      await tester.pumpAndSettle();
      expect(find.text('Class 1 · Blue'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('feesFilter.option.e2')));
      await tester.pumpAndSettle();
      verify(() => filters.add(const StudentFiltersSectionChosen('e2'))).called(1);
    });

    testWidgets('send null for Any', (tester) async {
      await pump(tester, _loaded());
      await tester.tap(find.text('Class: Class 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('feesFilter.any')));
      await tester.pumpAndSettle();
      verify(() => filters.add(const StudentFiltersClassChosen(null))).called(1);
    });

    testWidgets('Clear filters clears them', (tester) async {
      await pump(tester, _loaded());
      await tester.tap(find.text('Clear filters'));
      verify(() => filters.add(const StudentFiltersCleared())).called(1);
    });

    testWidgets('are left alone while a delete goes', (tester) async {
      await pump(tester, _loaded(deleting: true));
      await tester.tap(find.text('Class: Class 1'));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('feesFilter.any')), findsNothing);
      expect(find.text('Clear filters'), findsNothing);
      verifyNever(() => filters.add(any()));
    });

    testWidgets('keep their places until the options are read', (tester) async {
      when(() => filters.state).thenReturn(const StudentFiltersLoading());
      await pump(tester, const FeesChooseClass());
      expect(find.text('Year'), findsNothing);
      expect(tester.widget<AppFilterBarSkeleton>(find.byType(AppFilterBarSkeleton)).pills, 3);
      expect(find.text('Choose a class'), findsOneWidget);
    });
  });

  group('Delete', () {
    testWidgets('asks first, and deletes once confirmed', (tester) async {
      await pump(tester, _loaded());
      await tester.tap(find.byKey(const Key('fees.delete')));
      await tester.pumpAndSettle();
      expect(find.text('Delete this fees structure?'), findsOneWidget);
      verifyNever(() => bloc.add(any()));
      await tester.tap(find.descendant(of: find.byType(AlertDialog), matching: find.text('Delete')));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const FeesStructureDeactivated())).called(1);
    });

    testWidgets('deletes nothing when the question is cancelled', (tester) async {
      await pump(tester, _loaded());
      await tester.tap(find.byKey(const Key('fees.delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('waits while it goes, with Edit and Delete off', (tester) async {
      await pump(tester, _loaded(deleting: true));
      expect(tester.widget<ButtonStyleButton>(button('fees.delete')).onPressed, isNull);
      expect(tester.widget<ButtonStyleButton>(button('fees.edit')).onPressed, isNull);
    });

    testWidgets('says why it was refused', (tester) async {
      await pump(
        tester,
        _loaded(
          deleteFailure: const ApiFailure(statusCode: 409, code: 'FEE_STRUCTURE_IN_USE', message: 'x'),
        ),
      );
      expect(find.byKey(const Key('fees.deleteError')), findsOneWidget);
      expect(find.text('A student under this structure has an active receipt. Cancel those receipts first.'), findsOne);
    });

    testWidgets('says it is deleted', (tester) async {
      whenListen(bloc, Stream.value(_loaded(structure: null).copyWith(deactivated: true)), initialState: _loaded());
      await pump(tester, _loaded());
      await tester.pump();
      await tester.pump();
      expect(find.text('Fees structure deleted successfully'), findsOneWidget);
    });
  });

  group('the form', () {
    /// The page on a router that has the form's location, which closes with [result] (null: backed out).
    Future<List<FeeFormArgs>> pumpWithForm(WidgetTester tester, FeesState state, {required bool? result}) async {
      when(() => bloc.state).thenReturn(state);
      final opened = <FeeFormArgs>[];
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => screen()),
          GoRoute(
            path: AppRoutes.feeForm,
            builder: (context, routeState) {
              opened.add(routeState.extra! as FeeFormArgs);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
      tester.view
        ..physicalSize = const Size(400, 1400)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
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

    testWidgets('Add opens it for this Institution and the filter, and the tiles are read again once saved', (
      tester,
    ) async {
      final opened = await pumpWithForm(tester, _loaded(), result: true);
      await tester.tap(find.byKey(const Key('fees.add')));
      await tester.pumpAndSettle();
      expect(opened.single.institutionId, 'i1');
      expect(opened.single.filter, _filter);
      expect(opened.single.structure, isNull);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const FeesRefreshed())).called(1);
    });

    testWidgets('Edit opens it for the structure shown', (tester) async {
      final opened = await pumpWithForm(tester, _loaded(), result: true);
      await tester.tap(find.byKey(const Key('fees.edit')));
      await tester.pumpAndSettle();
      expect(opened.single.structure, feeStructure);
    });

    testWidgets('leaves the page alone when the form closed without saving', (tester) async {
      await pumpWithForm(tester, _loaded(), result: null);
      await tester.tap(find.byKey(const Key('fees.add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('Add is offered before a class is chosen, with no filter', (tester) async {
      when(() => filters.state).thenReturn(const StudentFiltersLoading());
      final opened = await pumpWithForm(tester, const FeesChooseClass(), result: null);
      await tester.tap(find.byKey(const Key('fees.add')));
      await tester.pumpAndSettle();
      expect(opened.single.filter, const StudentFilter());
    });
  });

  group('at a large text scale', () {
    for (final state in <String, FeesState>{
      'a loaded class': _loaded(hasMore: true, moreFailure: const ApiFailure.network()),
      'a failed read': const FeesFailed(ApiFailure.network()),
      'no class chosen': const FeesChooseClass(),
      'no structure': _loaded(structure: null, students: const []),
    }.entries) {
      testWidgets('${state.key} is not cut', (tester) async {
        await pump(tester, state.value, textScale: 2, size: const Size(360, 800));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 360 - 4 * 16), isEmpty);
      });
    }
  });

  testWidgets('opens the profile of a student whose row is tapped', (tester) async {
    when(() => bloc.state).thenReturn(_loaded());
    final opened = await pumpWithRoutes(tester, home: screen(), patterns: [AppRoutes.studentPattern]);
    expect(
      find.descendant(of: find.byKey(const ValueKey('fees.student.p2')), matching: find.byIcon(Icons.chevron_right)),
      findsOneWidget,
    );
    await tester.tap(find.text('Bala'));
    await tester.pumpAndSettle();
    expect(opened, [AppRoutes.student('p2')]);
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  group('with the app font', () {
    setUpAll(loadAppFont);

    for (final (width, scale) in [(320.0, 1.0), (320.0, 1.28), (360.0, 1.0), (360.0, 1.28)]) {
      testWidgets('the chip of a row is drawn at full size on $width px at $scale', (tester) async {
        await pump(
          tester,
          _loaded(students: const [ashaFees]),
          textScale: scale,
          size: Size(width, 1400),
        );
        expect(drawnScale(tester, find.text('Partially paid')), closeTo(1, 0.001));
      });
    }

    testWidgets('a row stays beside when its figure fits, though the whole phrase would not', (tester) async {
      const row = FeeStudentRow(
        studentId: 's1',
        firstName: 'Ravi',
        lastName: 'Ramanathan',
        rollNumber: '1',
        account: FeeAccountBrief(
          id: 'as1',
          totalPayableAmount: '137000.00',
          paidAmount: '0.00',
          balanceAmount: '137000.00',
          paymentStatus: FeePaymentStatus.notPaid,
        ),
      );
      await pump(tester, _loaded(students: const [row]), size: const Size(360, 1400));
      final amount = find.text('Pending ₹1,37,000.00');
      expect(tester.getRect(amount).left, greaterThan(tester.getRect(find.text('Ravi Ramanathan')).right));
      expect(tester.widget<Text>(amount).style?.fontFeatures, const [FontFeature.tabularFigures()]);
    });

    testWidgets('no word of a row breaks to make room for the chip', (tester) async {
      await pump(tester, _loaded(students: const [ashaFees]), size: const Size(320, 1400));
      expect(clippedParagraphs(tester, within: find.byType(PersonListTile)), isEmpty);
    });

    testWidgets('an amount wider than the chip is not split', (tester) async {
      const row = FeeStudentRow(
        studentId: 's1',
        firstName: 'Asha',
        lastName: 'Rao',
        rollNumber: '1',
        account: FeeAccountBrief(
          id: 'as1',
          totalPayableAmount: '1237000.00',
          paidAmount: '0.00',
          balanceAmount: '1237000.00',
          paymentStatus: FeePaymentStatus.notPaid,
        ),
      );
      await pump(tester, _loaded(students: const [row]), textScale: 1.2, size: const Size(320, 1400));
      expect(clippedParagraphs(tester, within: find.byType(PersonListTile)), isEmpty);
    });
  });
}
