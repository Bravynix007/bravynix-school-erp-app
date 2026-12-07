import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_structure_form_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_structure_form_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/fees.dart';
import '../../helpers/students.dart';

class _MockFormBloc extends MockBloc<FeeStructureFormEvent, FeeStructureFormState> implements FeeStructureFormBloc;

const _editing = FeeStructureFormEditing(studentOptions);
const _classFilter = StudentFilter(academicYearId: 'y1', classId: 'c1');
const _sectionFilter = StudentFilter(academicYearId: 'y1', classId: 'c1', sectionId: 'e2');

void main() {
  late _MockFormBloc bloc;
  late List<Object?> closed;
  setUpAll(() => registerFallbackValue(const FeeStructureFormStarted()));
  setUp(() {
    bloc = _MockFormBloc();
    closed = [];
    when(() => bloc.state).thenReturn(_editing);
    when(() => bloc.isClosed).thenReturn(false);
  });

  /// The form pushed over a page that records what it closed with.
  Future<void> pump(
    WidgetTester tester, {
    FeeFormArgs args = const FeeFormArgs(institutionId: 'i1', filter: _classFilter),
    double textScale = 1,
    Size size = const Size(400, 1600),
    bool settle = true,
  }) async {
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => closed.add(await context.push<bool>('/form')),
              child: const Text('open form'),
            ),
          ),
        ),
        GoRoute(
          path: '/form',
          builder: (_, _) => BlocProvider<FeeStructureFormBloc>.value(
            value: bloc,
            child: FeeStructureFormView(args: args),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: router,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    );
    await tester.tap(find.text('open form'));
    // A skeleton and a spinner never settle.
    await (settle ? tester.pumpAndSettle() : tester.pump(const Duration(milliseconds: 500)));
  }

  Future<void> type(WidgetTester tester, String key, String text) async {
    await tester.ensureVisible(find.byKey(ValueKey(key)));
    await tester.enterText(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(TextField)), text);
    await tester.pump();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> save(WidgetTester tester) async {
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
  }

  Future<void> fillValid(WidgetTester tester) async {
    await type(tester, 'feeForm.category.0.name', 'Tuition');
    await type(tester, 'feeForm.category.0.amount', '30000');
    await type(tester, 'feeForm.category.0.discount', '2000.50');
    await tapKey(tester, 'feeForm.date.0');
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
  }

  FeeStructureFormSubmitted submitted() =>
      verify(() => bloc.add(captureAny(that: isA<FeeStructureFormSubmitted>()))).captured.single
          as FeeStructureFormSubmitted;

  group('before the options are read', () {
    testWidgets('shows a skeleton and no Save', (tester) async {
      when(() => bloc.state).thenReturn(const FeeStructureFormLoading());
      await pump(tester, settle: false);
      expect(find.text('Add Fees'), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('says what went wrong, and tries again', (tester) async {
      when(() => bloc.state).thenReturn(const FeeStructureFormFailed(ApiFailure.network()));
      await pump(tester);
      expect(find.byKey(const Key('feeForm.failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const FeeStructureFormStarted())).called(1);
    });

    testWidgets('offers no Try again to a role that is refused', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(const FeeStructureFormFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
      await pump(tester);
      expect(find.text("You don't have access to this."), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });

    testWidgets('offers the current year when the filter chose none, once the options arrive', (tester) async {
      whenListen(
        bloc,
        Stream.fromIterable(const [_editing]),
        initialState: const FeeStructureFormLoading(),
      );
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: StudentFilter()),
      );
      expect(find.text('2026-2027'), findsOneWidget);
    });
  });

  testWidgets('offers the current year, not the first or the last, when the filter chose none', (tester) async {
    const nextYear = AcademicYear(
      id: 'y2',
      institutionId: 'i1',
      name: '2027-2028',
      startDate: '2027-06-01',
      endDate: '2028-03-31',
      isCurrent: false,
      version: 1,
    );
    const options = SectionOptions(
      years: [earlierYear, currentYear, nextYear],
      classes: [ClassChoice(id: 'c1', name: 'Class 1')],
      sections: [],
    );
    whenListen(
      bloc,
      Stream.fromIterable(const [FeeStructureFormEditing(options)]),
      initialState: const FeeStructureFormLoading(),
    );
    await pump(
      tester,
      args: const FeeFormArgs(institutionId: 'i1', filter: StudentFilter()),
    );
    expect(find.text('2026-2027'), findsOneWidget);
    expect(find.text('2025-2026'), findsNothing);
    expect(find.text('2027-2028'), findsNothing);
  });

  group('Add', () {
    testWidgets('starts on the class and year the list was narrowed to, with one category and one instalment', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('Add Fees'), findsOneWidget);
      expect(find.text('2026-2027'), findsOneWidget);
      expect(find.text('Class 1'), findsOneWidget);
      expect(find.byKey(const Key('feeForm.section')), findsNothing);
      expect(find.byKey(const Key('feeForm.category.0')), findsOneWidget);
      expect(find.byKey(const Key('feeForm.category.1')), findsNothing);
      expect(find.byKey(const Key('feeForm.category.0.remove')), findsNothing);
      expect(tester.widget<Text>(find.byKey(const Key('feeForm.count'))).data, '1');
    });

    testWidgets('starts on the section when the list was narrowed to one', (tester) async {
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: _sectionFilter),
      );
      expect(find.byKey(const Key('feeForm.section')), findsOneWidget);
      expect(find.text('Class 1 · Blue'), findsOneWidget);
    });

    testWidgets('asks for a section once Whole section is chosen, and forgets it for Whole class', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Whole section'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('feeForm.section')), findsOneWidget);
      await tester.tap(find.byKey(const Key('feeForm.section')));
      await tester.pumpAndSettle();
      expect(find.text('Class 1 · Section A'), findsOneWidget);
      expect(find.text('Class 2 · Section A'), findsNothing);
      await tester.tap(find.text('Class 1 · Section A'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Whole class'));
      await tester.pumpAndSettle();
      await fillValid(tester);
      await save(tester);
      expect(submitted().fields.sectionId, isNull);
    });

    testWidgets('clears the section when another class is chosen', (tester) async {
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: _sectionFilter),
      );
      await tester.tap(find.byKey(const Key('feeForm.class')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Class 2').last);
      await tester.pumpAndSettle();
      expect(find.text('Class 1 · Blue'), findsNothing);
      await save(tester);
      expect(find.text('Please select a section'), findsOneWidget);
    });

    testWidgets('adds and removes categories, and keeps the total of what is typed', (tester) async {
      await pump(tester);
      await type(tester, 'feeForm.category.0.amount', '30000');
      await tapKey(tester, 'feeForm.addCategory');
      await type(tester, 'feeForm.category.1.amount', '10000.50');
      expect(find.text('₹40,000.50'), findsOneWidget);
      expect(find.byKey(const Key('feeForm.category.1.remove')), findsOneWidget);
      await tapKey(tester, 'feeForm.category.1.remove');
      expect(find.byKey(const Key('feeForm.category.1')), findsNothing);
      expect(find.text('₹30,000.00'), findsOneWidget);
    });

    testWidgets('stops at the most categories a structure holds', (tester) async {
      await pump(tester, size: const Size(400, 20000));
      for (var i = 1; i < maxFeeCategories; i++) {
        await tapKey(tester, 'feeForm.addCategory');
      }
      expect(find.byKey(const Key('feeForm.category.19')), findsOneWidget);
      final add = find.descendant(
        of: find.byKey(const Key('feeForm.addCategory')),
        matching: find.byWidgetPredicate((widget) => widget is ButtonStyleButton),
      );
      expect(tester.widget<ButtonStyleButton>(add).onPressed, isNull);
    });

    testWidgets('changes the number of instalments within one and the most', (tester) async {
      await pump(tester);
      final fewer = find.byKey(const Key('feeForm.fewer'));
      expect(tester.widget<IconButton>(fewer).onPressed, isNull);
      await tapKey(tester, 'feeForm.more');
      await tapKey(tester, 'feeForm.more');
      expect(tester.widget<Text>(find.byKey(const Key('feeForm.count'))).data, '3');
      expect(find.byKey(const Key('feeForm.date.2')), findsOneWidget);
      await tapKey(tester, 'feeForm.fewer');
      expect(find.byKey(const Key('feeForm.date.2')), findsNothing);
      for (var i = 1; i < maxFeeInstalments; i++) {
        await tapKey(tester, 'feeForm.more');
      }
      expect(tester.widget<Text>(find.byKey(const Key('feeForm.count'))).data, '$maxFeeInstalments');
      expect(tester.widget<IconButton>(find.byKey(const Key('feeForm.more'))).onPressed, isNull);
    });

    testWidgets('says what is missing and sends nothing', (tester) async {
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: StudentFilter()),
      );
      await save(tester);
      expect(find.text('Please select academic year'), findsOneWidget);
      expect(find.text('Please select a class'), findsOneWidget);
      expect(find.text('Please enter category name'), findsOneWidget);
      expect(find.text('Please enter a valid amount'), findsOneWidget);
      expect(find.text('Please choose a due date'), findsOneWidget);
      verifyNever(() => bloc.add(any(that: isA<FeeStructureFormSubmitted>())));
    });

    testWidgets('says a discount above the amount is wrong, and a duplicate name', (tester) async {
      await pump(tester);
      await type(tester, 'feeForm.category.0.name', 'Tuition');
      await type(tester, 'feeForm.category.0.amount', '100');
      await type(tester, 'feeForm.category.0.discount', '150');
      await tapKey(tester, 'feeForm.addCategory');
      await type(tester, 'feeForm.category.1.name', 'tuition');
      await type(tester, 'feeForm.category.1.amount', '10');
      await save(tester);
      expect(find.text("Enter an amount, no more than the category's amount"), findsOneWidget);
      expect(find.text('Another category has this name'), findsOneWidget);
      verifyNever(() => bloc.add(any(that: isA<FeeStructureFormSubmitted>())));
    });

    testWidgets('sends the form as it was typed', (tester) async {
      await pump(tester);
      await fillValid(tester);
      await save(tester);
      final fields = submitted().fields;
      expect(fields.academicYearId, 'y1');
      expect(fields.classId, 'c1');
      expect(fields.applyTo, FeeApplyTo.wholeClass);
      expect(fields.categories, const [FeeCategoryFields(name: 'Tuition', amount: '30000', discount: '2000.50')]);
      expect(fields.instalmentDates.single, isNotNull);
    });

    testWidgets('puts the date picker inside the academic year', (tester) async {
      await pump(tester);
      await tapKey(tester, 'feeForm.date.0');
      final picker = tester.widget<CalendarDatePicker>(find.byType(CalendarDatePicker));
      expect(picker.firstDate, DateTime(2026, 6));
      expect(picker.lastDate, DateTime(2027, 3, 31));
      await tester.tap(find.descendant(of: find.byType(DatePickerDialog), matching: find.text('Cancel')));
      await tester.pumpAndSettle();
      expect(find.byType(DatePickerDialog), findsNothing);
    });

    testWidgets('waits while saving', (tester) async {
      when(() => bloc.state).thenReturn(const FeeStructureFormEditing(studentOptions, saving: true));
      await pump(tester, settle: false);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });
  });

  group('Edit', () {
    const args = FeeFormArgs(institutionId: 'i1', filter: _classFilter, structure: feeStructure);

    testWidgets('shows the scope and cannot change it, with the categories and dates filled in', (tester) async {
      await pump(tester, args: args);
      expect(find.text('Edit Fees'), findsOneWidget);
      expect(find.byKey(const Key('feeForm.scopeNote')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('feeForm.scope'))).data, '2026-2027 · Class 1');
      expect(find.byKey(const Key('feeForm.year')), findsNothing);
      expect(find.byKey(const Key('feeForm.applyTo')), findsNothing);
      expect(find.text('Tuition'), findsOneWidget);
      expect(find.text('Transport'), findsOneWidget);
      expect(find.text('30000.00'), findsOneWidget);
      expect(find.text('2000.00'), findsOneWidget);
      expect(find.text('₹38,000.00'), findsOneWidget);
      expect(find.text('15-06-2026'), findsOneWidget);
      expect(find.text('15-11-2026'), findsOneWidget);
    });

    testWidgets('names the section of a section structure', (tester) async {
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: _classFilter, structure: sectionFeeStructure),
      );
      expect(tester.widget<Text>(find.byKey(const Key('feeForm.scope'))).data, '2026-2027 · Class 1 · Section A');
    });

    testWidgets('sends the categories with the IDs they had', (tester) async {
      await pump(tester, args: args);
      await type(tester, 'feeForm.category.1.amount', '11000');
      await save(tester);
      final fields = submitted().fields;
      expect(fields.categories.map((category) => category.id), ['k1', 'k2']);
      expect(fields.categories[1].amount, '11000');
      expect(fields.instalmentDates, ['2026-06-15', '2026-11-15']);
    });
  });

  group('after a save was refused', () {
    FeeStructureFormEditing refused(ApiFailure failure) => FeeStructureFormEditing(studentOptions, failure: failure);

    testWidgets('says why above the form', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(refused(const ApiFailure(statusCode: 409, code: 'FEE_STRUCTURE_EXISTS', message: 'x')));
      await pump(tester);
      expect(find.byKey(const Key('feeForm.error')), findsOneWidget);
      expect(
        find.text('There is already a fees structure for this class or section in this year. Edit that one instead.'),
        findsOneWidget,
      );
    });

    testWidgets('shows the fields the server named under their own field', (tester) async {
      when(() => bloc.state).thenReturn(
        refused(
          const ApiFailure.invalid([
            FieldError(field: 'categories[0].amount', code: 'INVALID', message: 'x'),
            FieldError(field: 'instalments[0].dueDate', code: 'INVALID', message: 'x'),
          ]),
        ),
      );
      await pump(tester);
      expect(find.byKey(const Key('feeForm.error')), findsNothing);
      expect(find.text('Please enter a valid amount'), findsOneWidget);
      expect(find.text('Please choose a due date'), findsOneWidget);
    });

    testWidgets('says a structure changed meanwhile, and goes back to the list that reads it again', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(refused(const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x')));
      await pump(tester);
      expect(find.text('Someone else changed this. Your changes were not saved.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('feeForm.backToList')));
      await tester.pumpAndSettle();
      expect(closed, [true]);
    });

    testWidgets('asks before saving over students who have paid, and saves again with the confirmation', (
      tester,
    ) async {
      const confirm = ApiFailure(
        statusCode: 409,
        code: 'CONFIRMATION_REQUIRED',
        message: 'x',
        details: {'paidAccountCount': 3},
      );
      whenListen(bloc, Stream.fromIterable([refused(confirm)]), initialState: _editing);
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: _classFilter, structure: feeStructure),
      );
      expect(find.text('Students have paid under this structure'), findsOneWidget);
      expect(find.textContaining('3 students have paid'), findsOneWidget);
      expect(find.byKey(const Key('feeForm.error')), findsNothing);
      await tester.tap(find.text('Save anyway'));
      await tester.pumpAndSettle();
      final event = submitted();
      expect(event.confirmAffectsPaidAccounts, isTrue);
      expect(event.fields.categories.map((category) => category.name), ['Tuition', 'Transport']);
    });

    testWidgets('saves nothing when the question is cancelled', (tester) async {
      const confirm = ApiFailure(
        statusCode: 409,
        code: 'CONFIRMATION_REQUIRED',
        message: 'x',
        details: {'paidAccountCount': 1},
      );
      whenListen(bloc, Stream.fromIterable([refused(confirm)]), initialState: _editing);
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: _classFilter, structure: feeStructure),
      );
      expect(find.textContaining('1 student has paid'), findsOneWidget);
      await tester.tap(find.text('Cancel').last);
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any(that: isA<FeeStructureFormSubmitted>())));
    });
  });

  group('once saved', () {
    testWidgets('says Added for a new structure, and closes with true', (tester) async {
      whenListen(bloc, Stream.fromIterable([const FeeStructureFormSaved(feeStructure)]), initialState: _editing);
      await pump(tester);
      expect(find.text('Fees structure added successfully'), findsOneWidget);
      expect(closed, [true]);
    });

    testWidgets('says Updated for an edit', (tester) async {
      whenListen(bloc, Stream.fromIterable([const FeeStructureFormSaved(feeStructure)]), initialState: _editing);
      await pump(
        tester,
        args: const FeeFormArgs(institutionId: 'i1', filter: _classFilter, structure: feeStructure),
      );
      expect(find.text('Fees structure updated successfully'), findsOneWidget);
    });

    testWidgets('Cancel closes without saving', (tester) async {
      await pump(tester);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(closed, [null]);
    });
  });

  group('at a large text scale', () {
    for (final entry in <String, FeeFormArgs>{
      'an Add form': const FeeFormArgs(institutionId: 'i1', filter: _sectionFilter),
      'an Edit form': const FeeFormArgs(institutionId: 'i1', filter: _classFilter, structure: feeStructure),
    }.entries) {
      testWidgets('${entry.key} is not cut', (tester) async {
        await pump(tester, args: entry.value, textScale: 2, size: const Size(360, 3200));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 360 - 6 * 16), isEmpty);
      });
    }
  });
}
