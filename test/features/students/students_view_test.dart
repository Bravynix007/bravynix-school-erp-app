import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_fab.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_filters_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/students_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_promote_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/students_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/photo_links.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/students.dart';

class _MockStudentsBloc extends MockBloc<PagedListEvent, PagedListState<StudentListEntry>> implements StudentsBloc;

class _MockFiltersBloc extends MockBloc<StudentFiltersEvent, StudentFiltersState> implements StudentFiltersBloc;

typedef _Loaded = PagedListLoaded<StudentListEntry>;

void main() {
  late _MockStudentsBloc bloc;
  late _MockFiltersBloc filters;
  setUpAll(() {
    registerFallbackValue(const PagedListRequested());
    registerFallbackValue(const StudentFiltersStarted());
  });
  setUp(() {
    bloc = _MockStudentsBloc();
    filters = _MockFiltersBloc();
    when(() => filters.state).thenReturn(const StudentFiltersReady(studentOptions));
  });

  Future<void> pump(
    WidgetTester tester,
    PagedListState<StudentListEntry> state, {
    double textScale = 1,
    Size size = const Size(400, 1200),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      Scaffold(
        body: MultiBlocProvider(
          providers: [
            BlocProvider<StudentsBloc>.value(value: bloc),
            BlocProvider<StudentFiltersBloc>.value(value: filters),
          ],
          child: const StudentsView(),
        ),
      ),
      textScale: textScale,
      size: size,
    );
  }

  Future<void> openMenu(WidgetTester tester) async {
    await tester.tap(find.byKey(const Key('students.menu')));
    await tester.pumpAndSettle();
  }

  testWidgets('lists each student with the class and section, roll number and Admission ID, and a Blocked badge', (
    tester,
  ) async {
    await pump(tester, const _Loaded([ashaEntry, balaEntry]));
    expect(find.text('Asha Rao'), findsOneWidget);
    expect(find.text('Class 1 · Section A · Roll 14 · ID A-2026-014'), findsOneWidget);
    expect(find.text('Bala'), findsOneWidget);
    expect(find.text('Roll 2'), findsOneWidget);
    expect(find.text('Blocked'), findsOneWidget);
  });

  testWidgets('a person can reach and read every control: tap targets, labels and text contrast', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const _Loaded([ashaEntry, balaEntry]));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('the students are the rows of one glass card, with no button on a row but the tap to open them', (
    tester,
  ) async {
    await pump(tester, const _Loaded([ashaEntry, balaEntry]));
    expect(find.byType(RowCard), findsOneWidget);
    for (final id in ['p1', 'p2']) {
      expect(find.descendant(of: find.byType(RowCard), matching: find.byKey(ValueKey('students.$id'))), findsOneWidget);
    }
    expect(find.descendant(of: find.byType(RowCard), matching: find.byType(Divider)), findsOneWidget);
    for (final gone in ['Move', 'Promote', 'Deactivate']) {
      expect(find.text(gone), findsNothing, reason: gone);
    }
  });

  testWidgets('a pressed row inks the whole width of the card', (tester) async {
    await pump(tester, const _Loaded([ashaEntry, balaEntry]));
    final ink = find.descendant(of: find.byType(PersonListTile).first, matching: find.byType(RingInkWell));
    expect(tester.getSize(ink).width, tester.getSize(find.byType(RowCard)).width);
  });

  testWidgets('keeps the avatar the card padding inside it', (tester) async {
    await pump(tester, const _Loaded([ashaEntry, balaEntry]));
    expect(
      tester.getRect(find.byType(UserAvatar).first).left,
      tester.getRect(find.byType(RowCard)).left + AppSpacing.md,
    );
  });

  group('Add student floats over the list', () {
    testWidgets('as the one extended button, once the list is read', (tester) async {
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.byType(AppFab), findsOneWidget);
      expect(find.text('Add student'), findsOneWidget);
    });

    testWidgets('and not as a second button on an empty list', (tester) async {
      await pump(tester, const _Loaded([]));
      expect(find.byType(AppFab), findsOneWidget);
      expect(find.text('Add student'), findsOneWidget);
    });

    testWidgets('is not offered, nor is the menu, while the list loads or when it failed or may not be seen', (
      tester,
    ) async {
      for (final state in <PagedListState<StudentListEntry>>[
        const PagedListLoading<StudentListEntry>(),
        const PagedListFailed<StudentListEntry>(ApiFailure.network()),
        const PagedListFailed<StudentListEntry>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
      ]) {
        await pump(tester, state);
        expect(find.byType(AppFab), findsNothing, reason: '$state');
        expect(find.byTooltip('More actions'), findsNothing, reason: 'the menu waits for the list too: $state');
      }
    });

    testWidgets('leaves the last row room to scroll clear of it', (tester) async {
      final many = [for (var i = 0; i < 12; i++) ashaEntry];
      await pump(tester, _Loaded(many), size: const Size(400, 600));
      await tester.drag(find.byType(ListView), const Offset(0, -5000));
      await tester.pumpAndSettle();
      final lastRow = tester.getBottomLeft(find.byType(RowCard)).dy;
      expect(lastRow, lessThan(tester.getTopLeft(find.byType(AppFab)).dy));
    });
  });

  group('the menu', () {
    testWidgets('is named, sits beside the filters, and offers a class promotion and an import', (tester) async {
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.byTooltip('More actions'), findsOneWidget);
      expect(
        tester.getTopLeft(find.byTooltip('More actions')).dx,
        greaterThan(tester.getTopRight(find.text('Year')).dx),
      );
      await openMenu(tester);
      expect(find.byKey(const Key('students.promoteClass')), findsOneWidget);
      expect(find.byKey(const Key('students.import')), findsOneWidget);
      expect(find.text('Promote a class'), findsOneWidget);
      expect(find.text('Upload from a file'), findsOneWidget);
    });

    testWidgets('is there on an empty list, so a new school can import its students', (tester) async {
      await pump(tester, const _Loaded([]));
      expect(find.byTooltip('More actions'), findsOneWidget);
    });

    testWidgets('is there while the filters are still being read', (tester) async {
      when(() => filters.state).thenReturn(const StudentFiltersLoading());
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.byTooltip('More actions'), findsOneWidget);
    });
  });

  testWidgets('draws each student with her photo, or her initial when she has none', (tester) async {
    await pump(tester, const _Loaded([ashaEntry, balaEntry]));
    expect(avatarOf('Asha Rao', photoFileId: 'f1'), findsOneWidget);
    expect(avatarOf('Bala'), findsOneWidget);
  });

  group('filters', () {
    testWidgets('are the year, the class and the section, none applied at first', (tester) async {
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.text('Year'), findsOneWidget);
      expect(find.text('Class'), findsOneWidget);
      expect(find.text('Section'), findsOneWidget);
      expect(find.text('Clear filters'), findsNothing);
    });

    testWidgets('show what is chosen, and Clear filters clears them', (tester) async {
      when(() => filters.state).thenReturn(
        const StudentFiltersReady(
          studentOptions,
          filter: StudentFilter(academicYearId: 'y1', classId: 'c1', sectionId: 'e2'),
        ),
      );
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.text('Year: 2026-2027'), findsOneWidget);
      expect(find.text('Class: Class 1'), findsOneWidget);
      expect(find.text('Section: Class 1 · Blue'), findsOneWidget);
      await tester.tap(find.text('Clear filters'));
      verify(() => filters.add(const StudentFiltersCleared())).called(1);
    });

    testWidgets('open a sheet of choices, and send the one picked', (tester) async {
      await pump(tester, const _Loaded([ashaEntry]));
      await tester.tap(find.text('Year'));
      await tester.pumpAndSettle();
      expect(find.text('Any'), findsOneWidget);
      expect(find.text('2025-2026'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('studentFilter.option.y0')));
      await tester.pumpAndSettle();
      verify(() => filters.add(const StudentFiltersYearChosen('y0'))).called(1);
    });

    testWidgets('offer only the sections of the class chosen', (tester) async {
      when(() => filters.state).thenReturn(
        const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c2')),
      );
      await pump(tester, const _Loaded([ashaEntry]));
      await tester.tap(find.text('Section'));
      await tester.pumpAndSettle();
      expect(find.text('Class 2 · Section A'), findsOneWidget);
      expect(find.text('Class 1 · Blue'), findsNothing);
    });

    testWidgets('send null for Any', (tester) async {
      when(() => filters.state).thenReturn(
        const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c1')),
      );
      await pump(tester, const _Loaded([ashaEntry]));
      await tester.tap(find.text('Class: Class 1'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('studentFilter.any')));
      await tester.pumpAndSettle();
      verify(() => filters.add(const StudentFiltersClassChosen(null))).called(1);
    });

    testWidgets('send nothing when the sheet is dismissed', (tester) async {
      await pump(tester, const _Loaded([ashaEntry]));
      await tester.tap(find.text('Class'));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      verifyNever(() => filters.add(any()));
    });

    testWidgets('can be cleared', (tester) async {
      when(() => filters.state).thenReturn(
        const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c1')),
      );
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.text('Clear filters'), findsOneWidget);
    });

    testWidgets('keep their places until the options are read, and give them up when they cannot be', (tester) async {
      final read = StreamController<StudentFiltersState>();
      addTearDown(read.close);
      whenListen(filters, read.stream, initialState: const StudentFiltersLoading());
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.text('Year'), findsNothing);
      expect(tester.widget<AppFilterBarSkeleton>(find.byType(AppFilterBarSkeleton)).pills, 3);

      read.add(const StudentFiltersFailed(ApiFailure.network()));
      await tester.pump();
      await tester.pump();
      expect(find.byType(AppFilterBarSkeleton), findsNothing);
    });

    testWidgets('pass the chosen filter on to the list', (tester) async {
      whenListen(
        filters,
        Stream.value(const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c1'))),
        initialState: const StudentFiltersReady(studentOptions),
      );
      await pump(tester, const _Loaded([ashaEntry]));
      await tester.pump();
      verify(() => bloc.add(const StudentsFiltered(StudentFilter(classId: 'c1')))).called(1);
    });
  });

  testWidgets('searches when the keyboard says search, and clears the search when the box is emptied', (tester) async {
    await pump(tester, const _Loaded([ashaEntry]));
    await tester.enterText(find.byKey(const Key('students.search')), 'ash');
    verifyNever(() => bloc.add(any(that: isA<PagedListSearched>())));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    verify(() => bloc.add(const PagedListSearched('ash'))).called(1);
    await tester.pump();
    await tester.tap(find.byType(AppIconButton));
    await tester.pump();
    verify(() => bloc.add(const PagedListSearched(''))).called(1);
  });

  testWidgets('never sends more than 100 letters, which is all STU-01 takes', (tester) async {
    await pump(tester, const _Loaded([ashaEntry]));
    await tester.enterText(find.byKey(const Key('students.search')), 'k' * 101);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    verify(() => bloc.add(PagedListSearched('k' * 100))).called(1);
  });

  group('Load more', () {
    testWidgets('is offered while there is another page, and asks for it', (tester) async {
      await pump(tester, const _Loaded([ashaEntry], hasMore: true));
      await tester.tap(find.byKey(const Key('students.more')));
      verify(() => bloc.add(const PagedListMoreRequested())).called(1);
    });

    testWidgets('is not offered on the last page', (tester) async {
      await pump(tester, const _Loaded([ashaEntry]));
      expect(find.byKey(const Key('students.more')), findsNothing);
    });

    testWidgets('says why it failed, and offers Try again', (tester) async {
      await pump(tester, const _Loaded([ashaEntry], hasMore: true, moreFailure: ApiFailure.network()));
      expect(find.byKey(const Key('students.moreFailed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const PagedListMoreRequested())).called(1);
    });
  });

  group('Add student', () {
    /// The list on a router that has the form's location, which closes with [result] (null: backed out).
    Future<List<StudentFormArgs>> pumpWithForm(
      WidgetTester tester,
      PagedListState<StudentListEntry> state, {
      required bool? result,
    }) async {
      when(() => bloc.state).thenReturn(state);
      when(() => bloc.institutionId).thenReturn('i1');
      final opened = <StudentFormArgs>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<StudentsBloc>.value(value: bloc),
                  BlocProvider<StudentFiltersBloc>.value(value: filters),
                ],
                child: const StudentsView(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.studentForm,
            builder: (context, routeState) {
              opened.add(routeState.extra! as StudentFormArgs);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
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

    testWidgets('opens the form for this Institution, and reads the list again once a student was saved', (
      tester,
    ) async {
      final opened = await pumpWithForm(tester, const _Loaded([ashaEntry]), result: true);
      await tester.tap(find.byKey(const Key('students.add')));
      await tester.pumpAndSettle();
      expect(opened.single.institutionId, 'i1');
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const PagedListRequested())).called(1);
    });

    testWidgets('leaves the list alone when the form closed without saving', (tester) async {
      await pumpWithForm(tester, const _Loaded([ashaEntry]), result: null);
      await tester.tap(find.byKey(const Key('students.add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const PagedListRequested()));
    });

    testWidgets('is offered on an empty list as well', (tester) async {
      final opened = await pumpWithForm(tester, const _Loaded([]), result: true);
      await tester.tap(find.text('Add student'));
      await tester.pumpAndSettle();
      expect(opened.single.institutionId, 'i1');
    });
  });

  group('opening a student', () {
    Future<List<String>> pumpWithProfile(WidgetTester tester, PagedListState<StudentListEntry> state) async {
      when(() => bloc.state).thenReturn(state);
      final opened = <String>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<StudentsBloc>.value(value: bloc),
                  BlocProvider<StudentFiltersBloc>.value(value: filters),
                ],
                child: const StudentsView(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.studentPattern,
            builder: (_, routeState) {
              opened.add(routeState.pathParameters['id']!);
              return const Scaffold(body: Text('profile'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);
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

    testWidgets('opens the profile of the student whose name is tapped', (tester) async {
      final opened = await pumpWithProfile(tester, const _Loaded([ashaEntry, balaEntry]));
      await tester.tap(find.text('Bala'));
      await tester.pumpAndSettle();
      expect(opened, ['p2']);
      expect(find.text('profile'), findsOneWidget);
    });

    testWidgets('reads the list again when the profile is closed, as Edit there may have changed the student', (
      tester,
    ) async {
      when(() => bloc.isClosed).thenReturn(false);
      await pumpWithProfile(tester, const _Loaded([ashaEntry, balaEntry]));
      await tester.tap(find.text('Bala'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const PagedListRequested()));
      tester.state<NavigatorState>(find.byType(Navigator)).pop();
      await tester.pumpAndSettle();
      verify(() => bloc.add(const PagedListRequested())).called(1);
    });

    test('builds the location of a student, the ID encoded', () {
      expect(AppRoutes.student('a/b'), '/school-setup/students/a%2Fb');
    });
  });

  group('Promote', () {
    /// The list on a router that has the promotion form's location, which closes with [result] (null: backed out).
    Future<List<StudentPromoteArgs>> pumpWithForm(WidgetTester tester, {required bool? result}) async {
      when(() => bloc.state).thenReturn(const _Loaded([ashaEntry, balaEntry]));
      when(() => bloc.institutionId).thenReturn('i1');
      final opened = <StudentPromoteArgs>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<StudentsBloc>.value(value: bloc),
                  BlocProvider<StudentFiltersBloc>.value(value: filters),
                ],
                child: const StudentsView(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.studentPromote,
            builder: (context, routeState) {
              opened.add(routeState.extra! as StudentPromoteArgs);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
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

    testWidgets('a class is promoted from the menu, for this Institution, and the list is read again', (tester) async {
      final opened = await pumpWithForm(tester, result: true);
      await openMenu(tester);
      await tester.tap(find.byKey(const Key('students.promoteClass')));
      await tester.pumpAndSettle();
      expect(opened.single.entry, isNull);
      expect(opened.single.institutionId, 'i1');
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const PagedListRequested())).called(1);
    });

    testWidgets('leaves the list alone when the form closed without promoting', (tester) async {
      for (final closed in [null, false]) {
        await pumpWithForm(tester, result: closed);
        await openMenu(tester);
        await tester.tap(find.byKey(const Key('students.promoteClass')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('close form'));
        await tester.pumpAndSettle();
        verifyNever(() => bloc.add(const PagedListRequested()));
      }
    });
  });

  group('Import', () {
    /// The list on a router that has the import's location, which closes with [result] (null: backed out).
    Future<List<String>> pumpWithImport(WidgetTester tester, {required bool? result}) async {
      when(() => bloc.state).thenReturn(const _Loaded([ashaEntry]));
      when(() => bloc.institutionId).thenReturn('i1');
      final opened = <String>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: MultiBlocProvider(
                providers: [
                  BlocProvider<StudentsBloc>.value(value: bloc),
                  BlocProvider<StudentFiltersBloc>.value(value: filters),
                ],
                child: const StudentsView(),
              ),
            ),
          ),
          GoRoute(
            path: AppRoutes.studentImport,
            builder: (context, routeState) {
              opened.add(routeState.extra! as String);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close import')),
              );
            },
          ),
        ],
      );
      addTearDown(router.dispose);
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

    testWidgets('opens the import for this Institution, and reads the list again once one was started', (tester) async {
      final opened = await pumpWithImport(tester, result: true);
      await openMenu(tester);
      await tester.tap(find.byKey(const Key('students.import')));
      await tester.pumpAndSettle();
      expect(opened, ['i1']);
      await tester.tap(find.text('close import'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const PagedListRequested())).called(1);
    });

    testWidgets('leaves the list alone when the import closed without starting', (tester) async {
      await pumpWithImport(tester, result: false);
      await openMenu(tester);
      await tester.tap(find.byKey(const Key('students.import')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close import'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const PagedListRequested()));
    });
  });

  group('an empty list', () {
    testWidgets('says there are no students yet when nothing is searched or filtered', (tester) async {
      await pump(tester, const _Loaded([]));
      expect(find.text('No students yet'), findsOneWidget);
    });

    testWidgets('says nothing matches a search that found no one', (tester) async {
      await pump(tester, const _Loaded([], query: 'zzz'));
      expect(find.byKey(const Key('students.noMatch')), findsOneWidget);
      expect(find.text('No students match "zzz"'), findsOneWidget);
    });

    testWidgets('says nothing is in the selection when filters are applied', (tester) async {
      when(() => filters.state).thenReturn(
        const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c2')),
      );
      await pump(tester, const _Loaded([]));
      expect(find.byKey(const Key('students.noFilterMatch')), findsOneWidget);
      expect(find.text('No students yet'), findsNothing);
    });
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const PagedListLoading<StudentListEntry>());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  group('Try again', () {
    testWidgets('says why it failed, and loads the list again, leaving the filters that are chosen as they are', (
      tester,
    ) async {
      when(() => filters.state).thenReturn(
        const StudentFiltersReady(studentOptions, filter: StudentFilter(classId: 'c2')),
      );
      await pump(tester, const PagedListFailed<StudentListEntry>(ApiFailure.network()));
      expect(find.byKey(const Key('students.failed')), findsOneWidget);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const PagedListRequested())).called(1);
      verifyNever(() => filters.add(any()));
    });

    testWidgets('also reads the filters again when they failed', (tester) async {
      when(() => filters.state).thenReturn(const StudentFiltersFailed(ApiFailure.network()));
      await pump(tester, const PagedListFailed<StudentListEntry>(ApiFailure.network()));
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const PagedListRequested())).called(1);
      verify(() => filters.add(const StudentFiltersStarted())).called(1);
    });
  });

  testWidgets('says a role that may not see students has no access', (tester) async {
    await pump(
      tester,
      const PagedListFailed<StudentListEntry>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
    );
    expect(find.byKey(const Key('students.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, const _Loaded([ashaEntry, balaEntry], hasMore: true), textScale: 2, size: const Size(320, 2400));
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  testWidgets('draws the Blocked chip at full size on a narrow phone', (tester) async {
    await loadAppFont();
    await pump(tester, const _Loaded([balaEntry]), size: const Size(320, 1200));
    expect(drawnScale(tester, find.text('Blocked')), closeTo(1, 0.001));
  });
}
