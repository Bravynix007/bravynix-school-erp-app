import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/paging/items_page.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiries_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_filters_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_form_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiries_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_form_page.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/academic_years.dart';
import '../../helpers/admissions.dart';
import '../../helpers/classes.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/staff.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

void main() {
  setUpAll(() {
    registerFallbackValue(const EnquiryFilter());
    registerFallbackValue(quickDraft);
    registerFallbackValue(enquiry());
    registerFallbackValue(Uri());
  });

  group('EnquiriesView', () {
    late MockAdmissionsRepository admissions;
    late MockAcademicYearsRepository years;
    late MockFileOpening opening;

    setUp(() {
      admissions = MockAdmissionsRepository();
      years = MockAcademicYearsRepository();
      opening = MockFileOpening();
      when(() => years.years('i1')).thenAnswer((_) async => [earlierYear, currentYear]);
      when(() => opening.open(any())).thenAnswer((_) async => true);
    });

    void list(List<Enquiry> rows) => when(
      () => admissions.enquiries(
        'i1',
        page: any(named: 'page'),
        query: any(named: 'query'),
        filter: any(named: 'filter'),
      ),
    ).thenAnswer((_) async => ItemsPage(rows, page: 1, totalPages: 1));

    /// The list on a router that has the form, and what each opening of it was given and closed with.
    Future<List<Object?>> pump(
      WidgetTester tester, {
      Object? formResult = true,
      bool canManage = true,
      double textScale = 1,
      Size size = const Size(400, 900),
    }) async {
      final opened = <Object?>[];
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) => EnquiriesBloc(admissions, 'i1')..add(const PagedListRequested()),
                ),
                BlocProvider(
                  create: (_) => EnquiryFiltersBloc(years, 'i1')..add(const EnquiryFiltersStarted()),
                ),
              ],
              child: Scaffold(
                body: EnquiriesView(institutionName: 'Sri Vidya High School', opening: opening, canManage: canManage),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.enquiryForm,
            builder: (context, state) {
              opened.add(state.extra);
              return TextButton(onPressed: () => context.pop(formResult), child: const Text('close form'));
            },
          ),
          GoRoute(
            path: AppRoutes.enquiryPattern,
            builder: (context, state) => TextButton(
              onPressed: () => context.pop(),
              child: Text('enquiry ${state.pathParameters['id']}'),
            ),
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
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
            child: child!,
          ),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('lists the enquiries with the class, the number, where each stands and who has it', (tester) async {
      list([
        enquiry(
          assignedStaff: const EnquiryStaff(id: 'f1', name: 'Kavya Nair'),
        ),
        enquiry(id: 'q2', firstName: 'Bala', lastName: null, status: EnquiryStatus.admitted, followUpDate: null),
      ]);
      await pump(tester);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Bala'), findsOneWidget);
      expect(find.text('Class 1 · ENQ/2026-27/0001'), findsNWidgets(2));
      expect(find.text('Interested'), findsOneWidget);
      expect(find.text('Admitted'), findsOneWidget);
      expect(find.text('Follow up on 20-12-2026'), findsOneWidget);
      expect(find.text('Assigned to Kavya Nair'), findsOneWidget);
    });

    testWidgets('puts the enquiries in one glass card, a row each', (tester) async {
      list([
        enquiry(),
        enquiry(id: 'q2', firstName: 'Bala', lastName: null),
      ]);
      await pump(tester);
      expect(find.byType(RowCard), findsOneWidget);
      for (final id in ['q1', 'q2']) {
        expect(
          find.descendant(of: find.byType(RowCard), matching: find.byKey(ValueKey('admissions.$id'))),
          findsOneWidget,
          reason: id,
        );
      }
      expect(find.byType(AppCard), findsNothing);
    });

    testWidgets('a person can reach and read every control: tap targets, labels and text contrast', (tester) async {
      final handle = tester.ensureSemantics();
      list([
        enquiry(
          assignedStaff: const EnquiryStaff(id: 'f1', name: 'Kavya Nair'),
        ),
        enquiry(id: 'q2', firstName: 'Bala', lastName: null, status: EnquiryStatus.admitted, followUpDate: null),
      ]);
      await pump(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('shows no follow-up day on an Admitted or ended enquiry, though the server keeps it', (tester) async {
      list([enquiry(status: EnquiryStatus.admitted), enquiry(id: 'q2', status: EnquiryStatus.closed)]);
      await pump(tester);
      expect(find.textContaining('Follow up on'), findsNothing);
    });

    testWidgets('a status group reads the list again for those statuses', (tester) async {
      list([enquiry()]);
      await pump(tester);
      await tester.tap(find.text('Pending'));
      await tester.pumpAndSettle();
      verify(
        () => admissions.enquiries(
          'i1',
          query: any(named: 'query'),
          filter: const EnquiryFilter(group: EnquiryGroup.pending),
        ),
      ).called(1);
    });

    testWidgets('a year chosen narrows the list, and Clear lets it go', (tester) async {
      list([enquiry()]);
      await pump(tester);
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('admissions.year.option.y0')));
      await tester.pumpAndSettle();
      verify(
        () => admissions.enquiries(
          'i1',
          query: any(named: 'query'),
          filter: const EnquiryFilter(academicYearId: 'y0'),
        ),
      ).called(1);
      expect(find.text('Year: 2025-2026'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      await tester.pumpAndSettle();
      expect(find.text('Year: 2025-2026'), findsNothing);
    });

    testWidgets('Call hands the number to the phone', (tester) async {
      list([enquiry()]);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('admissions.call.q1')));
      await tester.pumpAndSettle();
      verify(() => opening.open(Uri(scheme: 'tel', path: '+919876543210'))).called(1);
    });

    testWidgets('WhatsApp opens the number with the ready message of the PRD', (tester) async {
      list([enquiry()]);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('admissions.whatsapp.q1')));
      await tester.pumpAndSettle();
      final url = verify(() => opening.open(captureAny())).captured.single as Uri;
      expect([url.host, url.path], ['wa.me', '/919876543210']);
      expect(
        url.queryParameters['text'],
        'Hello, we are from Sri Vidya High School. This is a follow up for Asha Rao in Class 1 class.',
      );
    });

    testWidgets('says the number when the phone has nothing that opens it', (tester) async {
      list([enquiry()]);
      when(() => opening.open(any())).thenAnswer((_) async => false);
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('admissions.call.q1')));
      await tester.pump();
      await tester.pump();
      expect(find.text('This phone could not open that. The number is +91 9876543210.'), findsOneWidget);
    });

    testWidgets('Add enquiry opens the form with no enquiry, and reads the list again once one was saved', (
      tester,
    ) async {
      list([enquiry()]);
      final opened = await pump(tester);
      clearInteractions(admissions);
      await tester.tap(find.byKey(const Key('admissions.add')));
      await tester.pumpAndSettle();
      final args = opened.single! as EnquiryFormArgs;
      expect([args.institutionId, args.enquiry], ['i1', null]);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(
        () => admissions.enquiries(
          'i1',
          page: any(named: 'page'),
          query: any(named: 'query'),
          filter: any(named: 'filter'),
        ),
      ).called(1);
    });

    testWidgets('a tap on an enquiry opens it, and the list is read again when it closes', (tester) async {
      list([enquiry()]);
      await pump(tester);
      clearInteractions(admissions);
      await tester.tap(find.text('Asha Rao'));
      await tester.pumpAndSettle();
      expect(find.text('enquiry q1'), findsOneWidget);
      await tester.tap(find.text('enquiry q1'));
      await tester.pumpAndSettle();
      verify(
        () => admissions.enquiries(
          'i1',
          page: any(named: 'page'),
          query: any(named: 'query'),
          filter: any(named: 'filter'),
        ),
      ).called(1);
    });

    testWidgets('while a deletion goes no row is a button, and a tap opens nothing', (tester) async {
      final handle = tester.ensureSemantics();
      list([enquiry()]);
      final removing = Completer<void>();
      when(() => admissions.remove('q1')).thenAnswer((_) => removing.future);
      await pump(tester);
      expect(tester.getSemantics(find.byKey(const ValueKey('admissions.q1'))).flagsCollection.isButton, isTrue);
      await tester.tap(find.byKey(const ValueKey('admissions.delete.q1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pump();
      final node = tester.getSemantics(find.text('Asha Rao'));
      expect(node.flagsCollection.isButton, isFalse);
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      await tester.tap(find.text('Asha Rao'));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('enquiry q1'), findsNothing);
      removing.complete();
      await tester.pumpAndSettle();
      handle.dispose();
    });

    testWidgets('Edit opens the form on that enquiry; a form backed out of leaves the list as it is', (tester) async {
      list([enquiry()]);
      final opened = await pump(tester, formResult: null);
      clearInteractions(admissions);
      await tester.tap(find.byKey(const ValueKey('admissions.edit.q1')));
      await tester.pumpAndSettle();
      expect((opened.single! as EnquiryFormArgs).enquiry, enquiry());
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(
        () => admissions.enquiries(
          any(),
          page: any(named: 'page'),
          query: any(named: 'query'),
          filter: any(named: 'filter'),
        ),
      );
    });

    testWidgets('Delete asks first, and removes only once confirmed, saying whose it was', (tester) async {
      list([enquiry()]);
      when(() => admissions.remove('q1')).thenAnswer((_) async {});
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('admissions.delete.q1')));
      await tester.pumpAndSettle();
      expect(find.text('Asha Rao will no longer be on the list.'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => admissions.remove(any()));
      await tester.tap(find.byKey(const ValueKey('admissions.delete.q1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      verify(() => admissions.remove('q1')).called(1);
      expect(find.text('Enquiry for Asha Rao deleted'), findsOneWidget);
    });

    testWidgets('an enquiry that became a student can be called but not changed or deleted', (tester) async {
      list([enquiry(status: EnquiryStatus.admitted, convertedStudentId: 's1')]);
      await pump(tester);
      expect(find.byKey(const ValueKey('admissions.call.q1')), findsOneWidget);
      expect(find.byKey(const ValueKey('admissions.edit.q1')), findsNothing);
      expect(find.byKey(const ValueKey('admissions.delete.q1')), findsNothing);
    });

    testWidgets('a teacher may call, message and open an enquiry, and add, edit and delete none', (tester) async {
      list([enquiry()]);
      await pump(tester, canManage: false);
      expect(find.byKey(const ValueKey('admissions.call.q1')), findsOneWidget);
      expect(find.byKey(const ValueKey('admissions.whatsapp.q1')), findsOneWidget);
      expect(find.byKey(const Key('admissions.add')), findsNothing);
      expect(find.byKey(const ValueKey('admissions.edit.q1')), findsNothing);
      expect(find.byKey(const ValueKey('admissions.delete.q1')), findsNothing);
      await tester.tap(find.byKey(const ValueKey('admissions.q1')));
      await tester.pumpAndSettle();
      expect(find.text('enquiry q1'), findsOneWidget);
    });

    testWidgets('a teacher with no enquiry given is told so, with nothing to add', (tester) async {
      list([]);
      await pump(tester, canManage: false);
      expect(find.text('No enquiry has been given to you yet.'), findsOneWidget);
      expect(find.byKey(const Key('admissions.add')), findsNothing);
      expect(find.text('Add enquiry'), findsNothing);
    });

    testWidgets('says why a deletion was refused', (tester) async {
      list([enquiry()]);
      when(
        () => admissions.remove('q1'),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'ENQUIRY_ALREADY_CONVERTED', message: 'x'));
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('admissions.delete.q1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      expect(find.text('This enquiry already became a student, so it cannot be changed.'), findsOneWidget);
    });

    testWidgets('says that there are none, and offers to add the first', (tester) async {
      list([]);
      await pump(tester);
      expect(find.byKey(const Key('admissions.empty')), findsOneWidget);
      expect(find.text('No enquiries yet'), findsOneWidget);
    });

    testWidgets('says that none is in the selection once a group is chosen', (tester) async {
      list([]);
      await pump(tester);
      await tester.tap(find.text('Joined'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('admissions.noFilterMatch')), findsOneWidget);
    });

    testWidgets('says why the list could not be read, and offers Try again', (tester) async {
      when(
        () => admissions.enquiries(
          'i1',
          page: any(named: 'page'),
          query: any(named: 'query'),
          filter: any(named: 'filter'),
        ),
      ).thenThrow(const ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x'));
      await pump(tester);
      expect(find.byKey(const Key('admissions.forbidden')), findsOneWidget);
    });

    testWidgets('keeps the places of the group chips and the year while the years are read', (tester) async {
      // The placeholders would shimmer on for as long as the years do not answer.
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final read = Completer<List<AcademicYear>>();
      when(() => years.years('i1')).thenAnswer((_) => read.future);
      list([enquiry()]);
      await pump(tester);
      expect(tester.widgetList<AppFilterBarSkeleton>(find.byType(AppFilterBarSkeleton)).map((row) => row.pills), [
        3,
        1,
      ]);

      read.complete([earlierYear, currentYear]);
      await tester.pumpAndSettle();
      expect(find.byType(AppFilterBarSkeleton), findsNothing);
      expect(find.byKey(const Key('admissions.groups')), findsOneWidget);
    });

    testWidgets('after the years failed to load, Try again reads them again and the year filter appears', (
      tester,
    ) async {
      var yearCalls = 0;
      when(() => years.years('i1')).thenAnswer((_) async {
        if (yearCalls++ == 0) throw const ApiFailure.network();
        return [earlierYear, currentYear];
      });
      var listCalls = 0;
      when(
        () => admissions.enquiries(
          'i1',
          page: any(named: 'page'),
          query: any(named: 'query'),
          filter: any(named: 'filter'),
        ),
      ).thenAnswer((_) async {
        if (listCalls++ == 0) throw const ApiFailure.network();
        return ItemsPage([enquiry()], page: 1, totalPages: 1);
      });
      await pump(tester);
      expect(find.text('Try again'), findsOneWidget);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(yearCalls, 2);
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Year'), findsOneWidget);
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      list([
        enquiry(
          assignedStaff: const EnquiryStaff(id: 'f1', name: 'Kavya Nair'),
        ),
      ]);
      await pump(tester, textScale: 2, size: const Size(320, 900));
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });

    testWidgets('keeps the words of each row button whole at four times the text size', (tester) async {
      list([enquiry()]);
      await pump(tester, textScale: 4, size: const Size(320, 6000));
      for (final button in ['call', 'whatsapp', 'edit', 'delete']) {
        final finder = find.byKey(ValueKey('admissions.$button.q1'));
        expect(clippedParagraphs(tester, within: finder), isEmpty, reason: button);
      }
    });

    testWidgets('keeps the words of its add button whole at three times the text size', (tester) async {
      list([enquiry()]);
      await pump(tester, textScale: 3, size: const Size(320, 900));
      expect(clippedParagraphs(tester, within: find.byKey(const Key('admissions.add'))), isEmpty);
    });
  });

  group('EnquiryFormView', () {
    late MockAdmissionsRepository admissions;
    late MockClassesRepository classes;
    late MockStaffRepository staff;
    final today = DateTime(2026, 12, 8);

    setUp(() {
      admissions = MockAdmissionsRepository();
      classes = MockClassesRepository();
      staff = MockStaffRepository();
      when(() => classes.classes('i1')).thenAnswer((_) async => [class1, pucClass]);
      when(
        () => staff.staff('i1', page: any(named: 'page')),
      ).thenAnswer((_) async => const ItemsPage([kavya], page: 1, totalPages: 1));
      when(() => admissions.create('i1', any())).thenAnswer((_) async => enquiry());
      when(() => admissions.update(any(), any())).thenAnswer((_) async => enquiry());
    });
    tearDown(getIt.reset);

    /// Opens the form inside a router, so that what it closes with can be seen.
    Future<List<bool?>> pump(
      WidgetTester tester, {
      Enquiry? existing,
      double textScale = 1,
      Size size = const Size(400, 3000),
    }) async {
      final closed = <bool?>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: Center(
                child: TextButton(
                  onPressed: () async => closed.add(await context.push<bool>('/form')),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/form',
            builder: (_, _) => BlocProvider(
              create: (_) =>
                  EnquiryFormBloc(admissions, classes, staff, institutionId: 'i1', existing: existing)
                    ..add(const EnquiryFormStarted()),
              child: EnquiryFormView(enquiry: existing, today: today),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpAppScaled(
        Router(
          routerDelegate: router.routerDelegate,
          routeInformationParser: router.routeInformationParser,
          routeInformationProvider: router.routeInformationProvider,
        ),
        textScale: textScale,
        size: size,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      return closed;
    }

    Future<void> type(WidgetTester tester, String key, String text) => tester.enterText(find.byKey(Key(key)), text);

    Future<void> choose(WidgetTester tester, String key, String label) async {
      await tester.ensureVisible(find.byKey(Key(key)));
      await tester.tap(find.byKey(Key(key)));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    Future<void> fillQuick(WidgetTester tester) async {
      await type(tester, 'enquiryForm.firstName', 'Asha');
      await choose(tester, 'enquiryForm.class', 'Class 1');
      await type(tester, 'enquiryForm.email', 'parent@example.com');
      await type(tester, 'enquiryForm.mobileNumber', '9876543210');
    }

    testWidgets('the quick add sends the four fields and closes with true, saying whose it was', (tester) async {
      final closed = await pump(tester);
      await fillQuick(tester);
      await save(tester);
      verify(() => admissions.create('i1', quickDraft)).called(1);
      expect(closed, [true]);
    });

    testWidgets('an enquiry whose class is no longer offered makes Save ask for a class, and sends nothing', (
      tester,
    ) async {
      when(() => classes.classes('i1')).thenAnswer((_) async => [pucClass]);
      await pump(tester, existing: enquiry());
      await save(tester);
      verifyNever(() => admissions.update(any(), any()));
      expect(find.text('This field is required.'), findsOneWidget);
    });

    testWidgets('names what the quick add lacks and sends nothing', (tester) async {
      await pump(tester);
      await save(tester);
      verifyNever(() => admissions.create(any(), any()));
      expect(find.text('This field is required.'), findsNWidgets(4));
    });

    testWidgets('the full enquiry sends the parents, the source, the follow-up and the staff member', (tester) async {
      await pump(tester);
      await fillQuick(tester);
      await type(tester, 'enquiryForm.fatherName', 'Kumar S');
      await type(tester, 'enquiryForm.fatherPhone', '90000 00002');
      await type(tester, 'enquiryForm.motherName', 'Lata K');
      await type(tester, 'enquiryForm.address', '12 Park Road');
      await type(tester, 'enquiryForm.remarks', 'Morning bus');
      await choose(tester, 'enquiryForm.source', 'Website');
      await choose(tester, 'enquiryForm.staff', 'Kavya Nair');
      await choose(tester, 'enquiryForm.gender', 'Female');
      await save(tester);
      final draft = verify(() => admissions.create('i1', captureAny())).captured.single as EnquiryDraft;
      expect(
        [
          draft.fatherName,
          draft.fatherPhone,
          draft.motherName,
          draft.address,
          draft.remarks,
          draft.source,
          draft.assignedStaffId,
        ],
        ['Kumar S', '9000000002', 'Lata K', '12 Park Road', 'Morning bus', EnquirySource.website, 'f1'],
      );
    });

    testWidgets('an enquiry being changed shows what it holds and sends only what changed', (tester) async {
      await pump(tester, existing: fullEnquiry);
      expect(find.text('Edit enquiry'), findsOneWidget);
      expect(find.text('Bala'), findsOneWidget);
      expect(find.text('Kumar S'), findsOneWidget);
      expect(find.text('12 Park Road'), findsOneWidget);
      await type(tester, 'enquiryForm.remarks', 'Wants the afternoon bus');
      await save(tester);
      final draft = verify(() => admissions.update(fullEnquiry, captureAny())).captured.single as EnquiryDraft;
      expect([draft.remarks, draft.firstName, draft.assignedStaffId], ['Wants the afternoon bus', 'Bala', 'f1']);
    });

    testWidgets('keeps the person the enquiry is with, though they are no longer offered', (tester) async {
      when(
        () => staff.staff('i1', page: any(named: 'page')),
      ).thenAnswer((_) async => const ItemsPage([], page: 1, totalPages: 1));
      await pump(tester, existing: fullEnquiry);
      await save(tester);
      final draft = verify(() => admissions.update(fullEnquiry, captureAny())).captured.single as EnquiryDraft;
      expect(draft.assignedStaffId, 'f1');
    });

    testWidgets('a follow-up date in the past is said under its field', (tester) async {
      when(() => admissions.create('i1', any())).thenThrow(
        const ApiFailure(
          statusCode: 400,
          code: 'VALIDATION_FAILED',
          message: 'x',
          fieldErrors: [FieldError(field: 'followUpDate', code: 'OUT_OF_RANGE', message: 'x')],
        ),
      );
      await pump(tester);
      await fillQuick(tester);
      await save(tester);
      expect(find.text('The follow-up date cannot be in the past.'), findsOneWidget);
      expect(find.byKey(const Key('enquiryForm.error')), findsNothing);
    });

    testWidgets('an enquiry that became a student meanwhile offers to go back to the list', (tester) async {
      when(
        () => admissions.update(any(), any()),
      ).thenThrow(const ApiFailure(statusCode: 409, code: 'ENQUIRY_ALREADY_CONVERTED', message: 'x'));
      final closed = await pump(tester, existing: enquiry());
      await save(tester);
      expect(find.text('This enquiry already became a student, so it cannot be changed.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('enquiryForm.backToList')));
      await tester.pumpAndSettle();
      expect(closed, [true]);
    });

    testWidgets('a school with no current year says so above the form', (tester) async {
      when(
        () => admissions.create('i1', any()),
      ).thenThrow(const ApiFailure(statusCode: 422, code: 'YEAR_NOT_ACTIVE', message: 'x'));
      await pump(tester);
      await fillQuick(tester);
      await save(tester);
      expect(find.textContaining('has no current academic year'), findsOneWidget);
    });

    testWidgets('says that the school has no class to add an enquiry for', (tester) async {
      when(() => classes.classes('i1')).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.byKey(const Key('enquiryForm.noClasses')), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgets('offers Try again when the classes could not be read', (tester) async {
      when(() => classes.classes('i1')).thenThrow(const ApiFailure.network());
      await pump(tester);
      expect(find.byKey(const Key('enquiryForm.failed')), findsOneWidget);
      when(() => classes.classes('i1')).thenAnswer((_) async => [class1]);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('enquiryForm.firstName')), findsOneWidget);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pump(tester, existing: fullEnquiry, textScale: 2, size: const Size(320, 640));
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  });

  group('EnquiriesPage', () {
    tearDown(getIt.reset);

    for (final (role, manages) in [
      (RoleCode.societyOwner, true),
      (RoleCode.institutionAdmin, true),
      (RoleCode.teacherStaff, false),
    ]) {
      testWidgets('${manages ? 'lets' : 'does not let'} ${role.name} add, edit and delete enquiries', (tester) async {
        final admissions = MockAdmissionsRepository();
        final years = MockAcademicYearsRepository();
        final institutions = MockInstitutionsRepository();
        when(() => years.years('i1')).thenAnswer((_) async => [currentYear]);
        when(institutions.institutions).thenAnswer((_) async => [summary()]);
        when(
          () => admissions.enquiries(
            'i1',
            page: any(named: 'page'),
            query: any(named: 'query'),
            filter: any(named: 'filter'),
          ),
        ).thenAnswer((_) async => ItemsPage([enquiry()], page: 1, totalPages: 1));
        getIt
          ..registerSingleton<AdmissionsRepository>(admissions)
          ..registerSingleton<AcademicYearsRepository>(years)
          ..registerSingleton<InstitutionsRepository>(institutions)
          ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore())
          ..registerSingleton<FileOpening>(MockFileOpening());
        tester.view
          ..physicalSize = const Size(400, 1400)
          ..devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final session = _MockSessionBloc();
        final active = AuthContext(role: role, societyId: 's1', societyName: 'Sunrise Education Trust');
        when(() => session.state).thenReturn(
          SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
        );
        await tester.pumpApp(BlocProvider<SessionBloc>.value(value: session, child: const EnquiriesPage()));
        await tester.pumpAndSettle();
        expect(find.byKey(const ValueKey('admissions.call.q1')), findsOneWidget);
        expect(find.byKey(const Key('admissions.add')), manages ? findsOneWidget : findsNothing);
        expect(find.byKey(const ValueKey('admissions.edit.q1')), manages ? findsOneWidget : findsNothing);
        expect(find.byKey(const ValueKey('admissions.delete.q1')), manages ? findsOneWidget : findsNothing);
      });
    }
  });
}
