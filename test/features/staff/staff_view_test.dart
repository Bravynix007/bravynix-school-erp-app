import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_member.dart';
import 'package:bravynix_school_erp/features/staff/presentation/bloc/staff_bloc.dart';
import 'package:bravynix_school_erp/features/staff/presentation/view/staff_form_page.dart';
import 'package:bravynix_school_erp/features/staff/presentation/view/staff_page.dart';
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
import '../../helpers/staff.dart';

class _MockStaffBloc extends MockBloc<PagedListEvent, PagedListState<StaffListEntry>> implements StaffBloc;

typedef _Loaded = PagedListLoaded<StaffListEntry>;

void main() {
  late _MockStaffBloc bloc;
  setUpAll(() {
    registerFallbackValue(const PagedListRequested());
    registerFallbackValue(const StaffDeactivated(kavyaEntry));
  });
  setUp(() {
    bloc = _MockStaffBloc();
    when(() => bloc.isClosed).thenReturn(false);
  });

  Future<void> pump(
    WidgetTester tester,
    PagedListState<StaffListEntry> state, {
    double textScale = 1,
    Size size = const Size(400, 1200),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      Scaffold(
        body: BlocProvider<StaffBloc>.value(value: bloc, child: const StaffView()),
      ),
      textScale: textScale,
      size: size,
    );
  }

  Finder button(String key) =>
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.byWidgetPredicate((w) => w is ButtonStyleButton));

  testWidgets('lists each staff member with the Employee ID, designation and category, and a Blocked badge', (
    tester,
  ) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    expect(find.text('Kavya Nair'), findsOneWidget);
    expect(find.text('T-014 · Mathematics Teacher · Lower Primary'), findsOneWidget);
    expect(find.text('Ravi'), findsOneWidget);
    expect(find.text('Lower Primary'), findsOneWidget);
    expect(find.text('Blocked'), findsOneWidget);
  });

  testWidgets('puts the staff in one glass card, a row each, with the Deactivate of each in its row', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    expect(find.byType(RowCard), findsOneWidget);
    for (final entry in [kavyaEntry, raviEntry]) {
      final row = find.descendant(
        of: find.byType(RowCard),
        matching: find.byKey(ValueKey('staff.${entry.summary.id}')),
      );
      expect(row, findsOneWidget);
      expect(
        find.descendant(of: row, matching: find.byKey(ValueKey('staff.deactivate.${entry.summary.id}'))),
        findsOneWidget,
      );
    }
    expect(find.byType(AppCard), findsNothing);
  });

  testWidgets('a pressed row inks the whole width of the card', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    final ink = find.descendant(of: find.byType(PersonListTile).first, matching: find.byType(RingInkWell));
    expect(tester.getSize(ink).width, tester.getSize(find.byType(RowCard)).width);
  });

  testWidgets('keeps the avatar and Deactivate the card padding inside it', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    final card = tester.getRect(find.byType(RowCard));
    expect(tester.getRect(find.byType(UserAvatar).first).left, card.left + AppSpacing.md);
    final deactivate = find.byKey(ValueKey('staff.deactivate.${kavyaEntry.summary.id}'));
    expect(tester.getRect(deactivate).right, card.right - AppSpacing.md);
  });

  testWidgets('a person can reach and read every control: tap targets, labels and text contrast', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('draws each staff member with their photo, or their initial when they have none', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    expect(avatarOf('Kavya Nair', photoFileId: 'p1'), findsOneWidget);
    expect(avatarOf('Ravi'), findsOneWidget);
  });

  testWidgets('opens the profile of the one tapped', (tester) async {
    when(() => bloc.state).thenReturn(const _Loaded([kavyaEntry, raviEntry]));
    final opened = <String>[];
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider<StaffBloc>.value(value: bloc, child: const StaffView()),
          ),
        ),
        GoRoute(
          path: AppRoutes.staffMemberPattern,
          builder: (_, state) {
            opened.add(state.pathParameters['id']!);
            return const Text('profile');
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
    await tester.tap(find.text('Ravi'));
    await tester.pumpAndSettle();
    expect(opened, ['f2']);
  });

  group('Add staff', () {
    /// The list on a router that has the form's location and the upload's, each closing with [result] (null: backed
    /// out).
    final uploads = <String>[];
    setUp(uploads.clear);

    Future<List<StaffFormArgs>> pumpWithForm(
      WidgetTester tester,
      PagedListState<StaffListEntry> state, {
      required bool? result,
    }) async {
      when(() => bloc.state).thenReturn(state);
      when(() => bloc.institutionId).thenReturn('i1');
      final opened = <StaffFormArgs>[];
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (_, _) => Scaffold(
              body: BlocProvider<StaffBloc>.value(value: bloc, child: const StaffView()),
            ),
          ),
          GoRoute(
            path: AppRoutes.staffForm,
            builder: (context, routeState) {
              opened.add(routeState.extra! as StaffFormArgs);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close form')),
              );
            },
          ),
          GoRoute(
            path: AppRoutes.staffImport,
            builder: (context, routeState) {
              uploads.add(routeState.extra! as String);
              return Scaffold(
                body: TextButton(onPressed: () => context.pop(result), child: const Text('close upload')),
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

    testWidgets('opens the form for this Institution, and reads the list again once something was saved', (
      tester,
    ) async {
      final opened = await pumpWithForm(tester, const _Loaded([kavyaEntry]), result: true);
      await tester.tap(find.byKey(const Key('staff.add')));
      await tester.pumpAndSettle();
      expect([opened.single.institutionId, opened.single.staffId], ['i1', null]);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const PagedListRequested())).called(1);
    });

    testWidgets('leaves the list alone when the form closed without saving', (tester) async {
      await pumpWithForm(tester, const _Loaded([kavyaEntry]), result: null);
      await tester.tap(find.byKey(const Key('staff.add')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const PagedListRequested()));
    });

    testWidgets('is offered on an empty list as well', (tester) async {
      final opened = await pumpWithForm(tester, const _Loaded([]), result: true);
      await tester.tap(find.text('Add staff'));
      await tester.pumpAndSettle();
      expect(opened.single.institutionId, 'i1');
    });

    testWidgets('waits while a deactivation goes', (tester) async {
      await pump(tester, const _Loaded([kavyaEntry], busyId: 'f1'));
      expect(tester.widget<ButtonStyleButton>(button('staff.add')).onPressed, isNull);
      expect(tester.widget<ButtonStyleButton>(button('staff.import')).onPressed, isNull);
    });

    Future<void> uploadAndClose(WidgetTester tester, {required bool result}) async {
      await pumpWithForm(tester, const _Loaded([kavyaEntry]), result: result);
      await tester.tap(find.byKey(const Key('staff.import')));
      await tester.pumpAndSettle();
      expect(uploads, ['i1']);
      await tester.tap(find.text('close upload'));
      await tester.pumpAndSettle();
    }

    testWidgets('opens the upload for this Institution, and reads the list again once one was started', (tester) async {
      await uploadAndClose(tester, result: true);
      verify(() => bloc.add(const PagedListRequested())).called(1);
    });

    testWidgets('leaves the list alone when the upload closed without starting', (tester) async {
      await uploadAndClose(tester, result: false);
      verifyNever(() => bloc.add(const PagedListRequested()));
    });
  });

  testWidgets('reads the list again when a profile closes, which may have changed the person', (tester) async {
    when(() => bloc.state).thenReturn(const _Loaded([kavyaEntry]));
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: BlocProvider<StaffBloc>.value(value: bloc, child: const StaffView()),
          ),
        ),
        GoRoute(
          path: AppRoutes.staffMemberPattern,
          builder: (context, _) => TextButton(onPressed: context.pop, child: const Text('back')),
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
    await tester.tap(find.text('Kavya Nair'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(const PagedListRequested()));
    await tester.tap(find.text('back'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const PagedListRequested())).called(1);
  });

  testWidgets('searches when the keyboard says search, and clears the search when the box is emptied', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry]));
    await tester.enterText(find.byKey(const Key('staff.search')), 'kav');
    verifyNever(() => bloc.add(any(that: isA<PagedListSearched>())));
    await tester.testTextInput.receiveAction(TextInputAction.search);
    verify(() => bloc.add(const PagedListSearched('kav'))).called(1);
    await tester.pump();
    await tester.tap(find.byType(AppIconButton));
    await tester.pump();
    verify(() => bloc.add(const PagedListSearched(''))).called(1);
  });

  testWidgets('Deactivate asks first, and does nothing when cancelled', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry]));
    await tester.tap(find.byKey(const ValueKey('staff.deactivate.f1')));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate Kavya Nair?'), findsOneWidget);
    expect(find.textContaining('Nothing is deleted.'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any(that: isA<StaffDeactivated>())));
  });

  testWidgets('Deactivate goes ahead once confirmed', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry]));
    await tester.tap(find.byKey(const ValueKey('staff.deactivate.f1')));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Deactivate')));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const StaffDeactivated(kavyaEntry))).called(1);
  });

  testWidgets('while a deactivation is on its way, no card starts another change or opens a profile', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry], busyId: 'f1'));
    expect(tester.widget<ButtonStyleButton>(button('staff.deactivate.f1')).onPressed, isNull);
    expect(tester.widget<ButtonStyleButton>(button('staff.deactivate.f2')).onPressed, isNull);
  });

  testWidgets('a card opens its profile', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry]));
    expect(
      tester.widgetList<PersonListTile>(find.byType(PersonListTile)).map((tile) => tile.onTap),
      everyElement(isNotNull),
    );
  });

  testWidgets('no card opens a profile while a change is going', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry, raviEntry], busyId: 'f1'));
    expect(
      tester.widgetList<PersonListTile>(find.byType(PersonListTile)).map((tile) => tile.onTap),
      everyElement(isNull),
    );
  });

  testWidgets('locks the search box while a deactivation goes', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry], busyId: 'f1'));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });

  testWidgets('leaves the search box open when no change is going', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry]));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
  });

  testWidgets('never sends more than 100 letters, which is all STF-01 takes', (tester) async {
    await pump(tester, const _Loaded([kavyaEntry]));
    await tester.enterText(find.byKey(const Key('staff.search')), 'k' * 101);
    await tester.testTextInput.receiveAction(TextInputAction.search);
    verify(() => bloc.add(PagedListSearched('k' * 100))).called(1);
    expect(find.text('101'), findsNothing);
    expect(find.textContaining('/100'), findsNothing);
  });

  testWidgets('says nothing when a list arrives that no change made', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable([
        const _Loaded([kavyaEntry], hasMore: true, loadingMore: true),
        const _Loaded([kavyaEntry, raviEntry]),
      ]),
      initialState: const _Loaded([kavyaEntry], hasMore: true),
    );
    await tester.pumpAppScaled(
      Scaffold(
        body: BlocProvider<StaffBloc>.value(value: bloc, child: const StaffView()),
      ),
      size: const Size(400, 1200),
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('leaves the category out of a card when the master no longer shows it', (tester) async {
    await pump(
      tester,
      const _Loaded([StaffListEntry(kavya, designationName: 'Mathematics Teacher')]),
    );
    expect(find.text('T-014 · Mathematics Teacher'), findsOneWidget);
  });

  testWidgets('says why a deactivation was refused, above the list', (tester) async {
    await pump(
      tester,
      const _Loaded(
        [kavyaEntry],
        actionFailure: ApiFailure(statusCode: 409, code: 'CANNOT_ACT_ON_SELF', message: 'x'),
      ),
    );
    expect(find.byKey(const Key('staff.actionFailed')), findsOneWidget);
    expect(find.text("You can't do this to your own record."), findsOneWidget);
  });

  testWidgets('says which staff member was deactivated', (tester) async {
    whenListen(
      bloc,
      Stream.value(const _Loaded([raviEntry], changed: kavyaEntry)),
      initialState: const _Loaded([kavyaEntry, raviEntry]),
    );
    await tester.pumpAppScaled(
      Scaffold(
        body: BlocProvider<StaffBloc>.value(value: bloc, child: const StaffView()),
      ),
      size: const Size(400, 1200),
    );
    await tester.pump();
    expect(find.text('Kavya Nair deactivated'), findsOneWidget);
  });

  group('Load more', () {
    testWidgets('is offered while there is another page, and asks for it', (tester) async {
      await pump(tester, const _Loaded([kavyaEntry], hasMore: true));
      await tester.tap(find.byKey(const Key('staff.more')));
      verify(() => bloc.add(const PagedListMoreRequested())).called(1);
    });

    testWidgets('is not offered on the last page', (tester) async {
      await pump(tester, const _Loaded([kavyaEntry]));
      expect(find.byKey(const Key('staff.more')), findsNothing);
    });

    testWidgets('waits while a change is on its way', (tester) async {
      await pump(tester, const _Loaded([kavyaEntry], hasMore: true, busyId: 'f1'));
      expect(tester.widget<ButtonStyleButton>(button('staff.more')).onPressed, isNull);
    });

    testWidgets('says why it failed, and offers Try again', (tester) async {
      await pump(
        tester,
        const _Loaded([kavyaEntry], hasMore: true, moreFailure: ApiFailure.network()),
      );
      expect(find.byKey(const Key('staff.moreFailed')), findsOneWidget);
      expect(find.text('Load more'), findsNothing);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const PagedListMoreRequested())).called(1);
    });
  });

  testWidgets('says there is no staff yet when the list is empty with no search', (tester) async {
    await pump(tester, const _Loaded([]));
    expect(find.text('No staff yet'), findsOneWidget);
  });

  testWidgets('says nothing matches a search that found no one', (tester) async {
    await pump(tester, const _Loaded([], query: 'zzz'));
    expect(find.byKey(const Key('staff.noMatch')), findsOneWidget);
    expect(find.text('No staff match "zzz"'), findsOneWidget);
    expect(find.text('No staff yet'), findsNothing);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const PagedListLoading<StaffListEntry>());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('says why it failed, and loads again on Try again', (tester) async {
    await pump(tester, const PagedListFailed<StaffListEntry>(ApiFailure.network()));
    expect(find.byKey(const Key('staff.failed')), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const PagedListRequested())).called(1);
  });

  testWidgets('says a role that may not see staff has no access', (tester) async {
    await pump(
      tester,
      const PagedListFailed<StaffListEntry>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')),
    );
    expect(find.byKey(const Key('staff.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(
      tester,
      const _Loaded([kavyaEntry, raviEntry], hasMore: true),
      textScale: 2,
      size: const Size(320, 2400),
    );
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  testWidgets('draws the Blocked chip at full size on a narrow phone', (tester) async {
    await loadAppFont();
    await pump(tester, const _Loaded([raviEntry]), size: const Size(320, 1200));
    expect(drawnScale(tester, find.text('Blocked')), closeTo(1, 0.001));
  });
}
