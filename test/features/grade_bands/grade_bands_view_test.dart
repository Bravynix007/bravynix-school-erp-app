import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/bloc/grade_bands_bloc.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_form_page.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_bands_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/grade_bands.dart';
import '../../helpers/pump_app.dart';

class _MockBandsBloc extends MockBloc<ListEvent, ListState<GradeBand>> implements GradeBandsBloc;

void main() {
  late _MockBandsBloc bloc;
  setUpAll(() {
    registerFallbackValue(const ListRequested());
    registerFallbackValue(const GradeBandDeactivated(topBand));
  });
  setUp(() {
    bloc = _MockBandsBloc();
    when(() => bloc.institutionId).thenReturn('i1');
  });

  Widget view() => Scaffold(
    body: BlocProvider<GradeBandsBloc>.value(value: bloc, child: const GradeBandsView()),
  );

  Future<void> pump(WidgetTester tester, ListState<GradeBand> state, {double textScale = 1}) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(view(), textScale: textScale, size: const Size(400, 1200));
  }

  /// The list on a router, with the form route answering [saved] when it closes, and recording what it was given.
  Future<List<Object?>> pumpWithForm(WidgetTester tester, ListState<GradeBand> state, {required bool saved}) async {
    when(() => bloc.state).thenReturn(state);
    final opened = <Object?>[];
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => view()),
        GoRoute(
          path: AppRoutes.gradeBandForm,
          builder: (context, routeState) {
            opened.add(routeState.extra);
            return TextButton(onPressed: () => context.pop(saved), child: const Text('form'));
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
    return opened;
  }

  testWidgets('lists each band with its range, and the grade point and description when it has them', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand]));
    expect(find.text('A1'), findsOneWidget);
    expect(find.text('91% to 100%'), findsOneWidget);
    expect(find.text('Outstanding'), findsOneWidget);
    expect(find.text('B2'), findsOneWidget);
    expect(find.text('60.5% to 70.99%'), findsOneWidget);
  });

  testWidgets('says the rule of the ranges above the list, and the grade point of a band that has one', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand]));
    expect(find.byKey(const Key('gradeBands.rule')), findsOneWidget);
    expect(find.textContaining('no two bands may share a value'), findsOneWidget);
    expect(find.text('Grade point 10'), findsOneWidget);
    expect(find.textContaining('Grade point'), findsOneWidget);
  });

  testWidgets('shows the band being deactivated at work, and no other', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand], busyId: 'g2'));
    Finder spinnerIn(String key) =>
        find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(CircularProgressIndicator));
    expect(spinnerIn('gradeBand.deactivate.g2'), findsOneWidget);
    expect(spinnerIn('gradeBand.deactivate.g1'), findsNothing);
  });

  testWidgets('Deactivate asks first, and does nothing when cancelled', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand]));
    await tester.tap(find.byKey(const ValueKey('gradeBand.deactivate.g2')));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate B2?'), findsOneWidget);
    expect(
      find.text(
        'It leaves the list and its name and range are free again. Results already published keep their grade.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(any(that: isA<GradeBandDeactivated>())));
  });

  testWidgets('Deactivate goes ahead once confirmed', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand]));
    await tester.tap(find.byKey(const ValueKey('gradeBand.deactivate.g1')));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate A1?'), findsOneWidget);
    await tester.tap(find.descendant(of: find.byType(Dialog), matching: find.text('Deactivate')));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const GradeBandDeactivated(topBand))).called(1);
  });

  testWidgets('while a change is on its way, no band can be changed again', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand], busyId: 'g2'));
    OutlinedButton buttonOf(String key) => tester.widget<OutlinedButton>(
      find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(OutlinedButton)),
    );
    expect(buttonOf('gradeBand.edit.g2').onPressed, isNull);
    expect(buttonOf('gradeBand.edit.g1').onPressed, isNull);
  });

  testWidgets('says why a change was refused, above the list', (tester) async {
    await pump(
      tester,
      const ListLoaded<GradeBand>(
        [topBand, lowBand],
        actionFailure: ApiFailure(statusCode: 409, code: 'NOT_FOUND', message: 'x'),
      ),
    );
    expect(find.byKey(const Key('gradeBands.actionFailed')), findsOneWidget);
    expect(find.text('This grade band could not be found. It may have been deactivated.'), findsOneWidget);
  });

  testWidgets('says a band was deactivated', (tester) async {
    whenListen(
      bloc,
      Stream.fromIterable([
        const ListLoaded<GradeBand>([topBand], changed: lowBand),
      ]),
      initialState: const ListLoaded<GradeBand>([topBand, lowBand]),
    );
    await tester.pumpAppScaled(view(), size: const Size(400, 1200));
    await tester.pump();
    expect(find.text('Grade band deactivated'), findsOneWidget);
  });

  testWidgets('invites the first band when there is none', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([]));
    expect(find.text('No grade bands yet'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Add grade band'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const ListLoading<GradeBand>());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('says why it failed, and loads again on Try again', (tester) async {
    await pump(tester, const ListFailed<GradeBand>(ApiFailure.network()));
    expect(find.byKey(const Key('gradeBands.failed')), findsOneWidget);
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const ListRequested())).called(1);
  });

  testWidgets('says a role that may not see grade bands has no access', (tester) async {
    await pump(tester, const ListFailed<GradeBand>(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
    expect(find.byKey(const Key('gradeBands.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  group('the form', () {
    testWidgets('Add opens it for this Institution with no band, and reads the list again once saved', (
      tester,
    ) async {
      final opened = await pumpWithForm(tester, const ListLoaded<GradeBand>([topBand]), saved: true);
      await tester.tap(find.byKey(const Key('gradeBands.add')));
      await tester.pumpAndSettle();
      final args = opened.single! as GradeBandFormArgs;
      expect(args.institutionId, 'i1');
      expect(args.band, isNull);
      verifyNever(() => bloc.add(const ListRequested()));
      await tester.tap(find.text('form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const ListRequested())).called(1);
    });

    testWidgets('the empty list opens it too', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<GradeBand>([]), saved: false);
      await tester.tap(find.widgetWithText(FilledButton, 'Add grade band'));
      await tester.pumpAndSettle();
      expect((opened.single! as GradeBandFormArgs).band, isNull);
    });

    testWidgets('Edit hands the band over, and leaves the list alone when the form was cancelled', (tester) async {
      final opened = await pumpWithForm(tester, const ListLoaded<GradeBand>([topBand, lowBand]), saved: false);
      await tester.tap(find.byKey(const ValueKey('gradeBand.edit.g2')));
      await tester.pumpAndSettle();
      expect((opened.single! as GradeBandFormArgs).band, lowBand);
      await tester.tap(find.text('form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const ListRequested()));
    });
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    await pump(tester, const ListLoaded<GradeBand>([topBand, lowBand]), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 400 - 4 * 16), isEmpty);
  });
}
