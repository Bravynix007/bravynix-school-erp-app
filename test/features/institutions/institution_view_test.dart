import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/bloc/institution_bloc.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/files.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockInstitutionBloc extends MockBloc<InstitutionEvent, InstitutionState> implements InstitutionBloc;

void main() {
  late _MockInstitutionBloc bloc;
  setUpAll(() => registerFallbackValue(const InstitutionRequested()));
  setUp(() => bloc = _MockInstitutionBloc());

  /// Scrolls the button keyed [key] wholly into view, so a tap lands on it.
  Future<void> reveal(WidgetTester tester, String key) async {
    await tester.scrollUntilVisible(find.byKey(Key(key)), 100);
    await tester.ensureVisible(find.byKey(Key(key)));
    // A spinner on the button never settles.
    await tester.pump(const Duration(milliseconds: 300));
  }

  Future<void> pump(
    WidgetTester tester,
    InstitutionState state, {
    bool isOwner = true,
    bool canSetLogo = false,
    double textScale = 1,
    Size size = const Size(320, 640),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<InstitutionBloc>.value(
        value: bloc,
        child: InstitutionView(isOwner: isOwner, canSetLogo: canSetLogo),
      ),
      textScale: textScale,
      size: size,
    );
  }

  testWidgets('shows the Institution, its contact, address and the categories it offers', (tester) async {
    await pump(tester, const InstitutionLoaded(institution), size: const Size(400, 1400));
    expect(find.text('Sri Vidya High School'), findsOneWidget);
    expect(find.text('SVHS'), findsOneWidget);
    expect(find.text('Whitefield'), findsOneWidget);
    expect(find.text('CBSE'), findsOneWidget);
    expect(find.text('830123'), findsOneWidget);
    expect(find.text('29ABCDE1234F1Z5'), findsOneWidget);
    expect(find.text('12 Lake Road\nNear the park\n560066'), findsOneWidget);
    expect(find.text('office@svhs.example.org'), findsOneWidget);
    expect(find.text('+91 9876543210'), findsOneWidget);
    expect(find.text('080 2345 6789'), findsOneWidget);
    expect(find.text('Lower Primary'), findsOneWidget);
    expect(find.text('Higher Primary'), findsOneWidget);
  });

  testWidgets('leaves out what is not set, and says when no category is offered', (tester) async {
    await pump(tester, const InstitutionLoaded(bareInstitution));
    expect(find.text('Place'), findsNothing);
    expect(find.text('Board'), findsNothing);
    expect(find.text('Affiliation number'), findsNothing);
    expect(find.text('GSTIN'), findsNothing);
    expect(find.text('Phone'), findsNothing);
    expect(find.text('3 Hill Street'), findsOneWidget);
    expect(find.text('No class categories are offered yet.'), findsOneWidget);
  });

  testWidgets('offers Deactivate to an Owner only', (tester) async {
    await pump(tester, const InstitutionLoaded(institution));
    await reveal(tester, 'institution.deactivate');
    expect(find.byKey(const Key('institution.deactivate')), findsOneWidget);
    await pump(tester, const InstitutionLoaded(institution), isOwner: false);
    expect(find.byKey(const Key('institution.deactivate')), findsNothing);
  });

  testWidgets('asks before deactivating, and does nothing on Cancel', (tester) async {
    await pump(tester, const InstitutionLoaded(institution));
    await reveal(tester, 'institution.deactivate');
    await tester.tap(find.byKey(const Key('institution.deactivate')));
    await tester.pumpAndSettle();
    expect(find.text('Deactivate Sri Vidya High School?'), findsOneWidget);
    expect(find.textContaining('Nothing is deleted'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    verifyNever(() => bloc.add(const InstitutionDeactivateRequested()));
  });

  testWidgets('deactivates once confirmed', (tester) async {
    await pump(tester, const InstitutionLoaded(institution));
    await reveal(tester, 'institution.deactivate');
    await tester.tap(find.byKey(const Key('institution.deactivate')));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Deactivate Institution'));
    await tester.pumpAndSettle();
    verify(() => bloc.add(const InstitutionDeactivateRequested())).called(1);
  });

  testWidgets('shows progress on the button while it deactivates', (tester) async {
    await pump(tester, const InstitutionLoaded(institution, deactivating: true));
    await reveal(tester, 'institution.deactivate');
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('says why a deactivation failed, in words beside the button', (tester) async {
    await pump(tester, const InstitutionLoaded(institution, deactivateFailure: ApiFailure.network()));
    await reveal(tester, 'institution.deactivate');
    expect(find.byKey(const Key('institution.deactivateFailed')), findsOneWidget);
    expect(find.text("Can't reach the server. Check your connection and try again."), findsOneWidget);
  });

  testWidgets('closes with a message and tells the list when it was deactivated', (tester) async {
    whenListen(
      bloc,
      Stream.value(const InstitutionDeactivated()),
      initialState: const InstitutionLoaded(institution),
    );
    bool? result;
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (context, _) => Scaffold(
            body: TextButton(
              onPressed: () async => result = await context.push<bool>('/institution'),
              child: const Text('open'),
            ),
          ),
        ),
        GoRoute(
          path: '/institution',
          builder: (_, _) => BlocProvider<InstitutionBloc>.value(
            value: bloc,
            child: const InstitutionView(isOwner: true, canSetLogo: false),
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
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(result, isTrue);
    expect(find.text('Institution deactivated'), findsOneWidget);
  });

  group('editing', () {
    // What the screen behind answered when the Institution closed.
    bool? closed;
    setUp(() => closed = null);

    Future<void> open(WidgetTester tester, {required bool saved, bool canSetLogo = false}) async {
      when(() => bloc.state).thenReturn(const InstitutionLoaded(institution));
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(
                onPressed: () async => closed = await context.push<bool>('/institution'),
                child: const Text('open'),
              ),
            ),
          ),
          GoRoute(
            path: '/institution',
            builder: (_, _) => BlocProvider<InstitutionBloc>.value(
              value: bloc,
              child: InstitutionView(isOwner: true, canSetLogo: canSetLogo),
            ),
          ),
          GoRoute(
            path: AppRoutes.institutionEditPattern,
            builder: (context, state) =>
                TextButton(onPressed: () => context.pop(saved), child: Text('form ${state.pathParameters['id']}')),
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
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
    }

    Future<void> pumpWithForm(WidgetTester tester, {required bool saved}) async {
      await open(tester, saved: saved);
      await reveal(tester, 'institution.edit');
      await tester.tap(find.byKey(const Key('institution.edit')));
      await tester.pumpAndSettle();
    }

    testWidgets('offers Edit to an Owner only', (tester) async {
      await pump(tester, const InstitutionLoaded(institution));
      await reveal(tester, 'institution.edit');
      expect(find.byKey(const Key('institution.edit')), findsOneWidget);
      await pump(tester, const InstitutionLoaded(institution), isOwner: false);
      expect(find.byKey(const Key('institution.edit')), findsNothing);
    });

    testWidgets('reads the Institution again, and tells the list when it closes, after a saved edit', (tester) async {
      await pumpWithForm(tester, saved: true);
      expect(find.text('form i1'), findsOneWidget);
      await tester.tap(find.text('form i1'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const InstitutionRequested())).called(1);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('shows the logo the Institution holds, and nothing to change it with, to someone who may not', (
      tester,
    ) async {
      await pump(tester, const InstitutionLoaded(institution));
      await tester.pump();
      expect(
        tester.widget<LogoAvatar>(find.byType(LogoAvatar)).image,
        isA<NetworkImage>().having((image) => image.url, 'url', logoUrl),
      );
      expect(find.byKey(const Key('profilePhoto.choose')), findsNothing);
      expect(find.textContaining('A square picture looks best.'), findsNothing);
    });

    testWidgets('takes the logo off, shows the Institution as answered, and tells the list when it closes', (
      tester,
    ) async {
      final repository = MockInstitutionsRepository();
      const withoutLogo = Institution(
        id: 'i1',
        code: 'SVHS',
        name: 'Sri Vidya High School',
        addressLine1: '12 Lake Road',
      );
      when(() => repository.setLogo('i1', null)).thenAnswer((_) async => withoutLogo);
      getIt
        ..registerSingleton<InstitutionsRepository>(repository)
        ..registerSingleton<FilesRepository>(MockFilesRepository())
        ..registerSingleton<FilePicking>(FakeFilePicking());
      addTearDown(getIt.reset);

      await open(tester, saved: false, canSetLogo: true);
      expect(find.textContaining('A square picture looks best.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('profilePhoto.remove')));
      await tester.pumpAndSettle();
      verify(() => repository.setLogo('i1', null)).called(1);
      verify(() => bloc.add(const InstitutionChanged(withoutLogo))).called(1);
      expect(find.text('Add logo'), findsOneWidget);

      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(closed, isTrue);
    });

    testWidgets('changes nothing when the form was cancelled, and closes with false', (tester) async {
      await pumpWithForm(tester, saved: false);
      await tester.tap(find.text('form i1'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(const InstitutionRequested()));
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(closed, isFalse);
    });
  });

  testWidgets('says the Institution could not be found, with no retry', (tester) async {
    await pump(tester, const InstitutionFailed(ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x')));
    expect(find.text('This Institution could not be found. It may have been deactivated.'), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('says there is no access', (tester) async {
    await pump(tester, const InstitutionFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
    expect(find.text("You don't have access to this."), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('tells a staff role whose Institution is blocked why', (tester) async {
    await pump(
      tester,
      const InstitutionFailed(
        ApiFailure(statusCode: 423, code: 'SECTION_BLOCKED', message: 'x', details: {'section': 'staff'}),
      ),
    );
    expect(find.text('Access is blocked for your group. Contact your Society.'), findsOneWidget);
  });

  testWidgets('shows a placeholder while it loads', (tester) async {
    await pump(tester, const InstitutionLoading());
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
  });

  testWidgets('loads again on Try again after a failure', (tester) async {
    await pump(tester, const InstitutionFailed(ApiFailure.network()));
    await tester.tap(find.text('Try again'));
    verify(() => bloc.add(const InstitutionRequested())).called(1);
  });

  testWidgets('reads whole at a large text scale on a small phone', (tester) async {
    getIt
      ..registerSingleton<InstitutionsRepository>(MockInstitutionsRepository())
      ..registerSingleton<FilesRepository>(MockFilesRepository())
      ..registerSingleton<FilePicking>(FakeFilePicking());
    addTearDown(getIt.reset);
    await pump(tester, const InstitutionLoaded(institution), textScale: 2, canSetLogo: true);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    await reveal(tester, 'institution.deactivate');
    expect(tester.takeException(), isNull);
  });
}
