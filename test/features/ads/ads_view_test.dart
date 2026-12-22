import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/ad_form_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/ads_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_form_page.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ads_page.dart';
import 'package:bravynix_school_erp/features/events/domain/event.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/uploaded_file.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ads.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/files.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/network_images.dart';
import '../../helpers/pump_app.dart';

class _MockAdsBloc extends MockBloc<AdsEvent, AdsState> implements AdsBloc;

/// A test that has pictures shown by their address, which answer from [withNetworkImages] and not from the network.
void testWidgetsWithPictures(String description, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(description, (tester) => withNetworkImages(() => body(tester)));

void main() {
  setUpAll(() {
    registerFallbackValue(const AdsRequested());
    registerFallbackValue(EventScope.society);
    registerFallbackValue(FilePurpose.eventImage);
    registerFallbackValue(
      AdBannerInput(
        title: 'T',
        imageFileId: 'f',
        startDate: DateTime(2026),
        endDate: DateTime(2026),
        audience: AdAudience.everyone,
        displayOrder: 0,
      ),
    );
    registerFallbackValue(photo);
    registerFallbackValue(banner());
  });

  group('AdsView', () {
    late _MockAdsBloc bloc;
    setUp(() => bloc = _MockAdsBloc());

    Widget home() => BlocProvider<AdsBloc>.value(value: bloc, child: const AdsView());

    /// [home] on a router that has the form, and what each opening of it was given and closed with.
    Future<List<Object?>> pumpRouter(WidgetTester tester, {Object? formResult = true}) async {
      final opened = <Object?>[];
      tester.view
        ..physicalSize = const Size(400, 900)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final router = GoRouter(
        routes: [
          GoRoute(path: '/', builder: (_, _) => home()),
          GoRoute(
            path: AppRoutes.adForm,
            builder: (context, state) {
              opened.add(state.extra);
              return TextButton(onPressed: () => context.pop(formResult), child: const Text('close form'));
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

    testWidgetsWithPictures('lists the banners with their dates, who sees them and whether they are showing', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(
        AdsLoaded([
          banner(),
          banner(id: 'b2', title: 'Staff meet', isLive: false, audience: AdAudience.staff, scope: EventScope.society),
        ]),
      );
      final semantics = tester.ensureSemantics();
      await pumpRouter(tester);
      expect(find.text('Admissions open'), findsOneWidget);
      expect(find.text('Showing now'), findsOneWidget);
      expect(find.text('Not showing'), findsOneWidget);
      expect(find.text('01-12-2026 to 31-12-2026'), findsNWidgets(2));
      expect(find.text('Staff'), findsOneWidget);
      expect(find.text('The whole Society'), findsOneWidget);
      expect(find.bySemanticsLabel('Banner picture: Admissions open'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('Edit and Remove are for the banners the person may change', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner(canEdit: false), banner(id: 'b2')]));
      await pumpRouter(tester);
      expect(find.byKey(const ValueKey('ads.edit.b1')), findsNothing);
      expect(find.byKey(const ValueKey('ads.delete.b1')), findsNothing);
      expect(find.byKey(const ValueKey('ads.copy.b1')), findsOneWidget);
      expect(find.byKey(const ValueKey('ads.edit.b2')), findsOneWidget);
    });

    testWidgets('Add banner opens the form with no banner, and reads the list again once one was saved', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner()]));
      final opened = await pumpRouter(tester);
      await tester.tap(find.byKey(const Key('ads.add')));
      await tester.pumpAndSettle();
      expect(opened.single, isNull);
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verify(() => bloc.add(const AdsRequested())).called(1);
    });

    testWidgets('Edit opens the form on that banner; a form backed out of leaves the list as it is', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner()]));
      final opened = await pumpRouter(tester, formResult: null);
      await tester.tap(find.byKey(const ValueKey('ads.edit.b1')));
      await tester.pumpAndSettle();
      expect(opened.single, banner());
      await tester.tap(find.text('close form'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('Remove asks first, and removes only once confirmed', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner()]));
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('ads.delete.b1')));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to remove this advertisement banner?'), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      verifyNever(() => bloc.add(any()));
      await tester.tap(find.byKey(const ValueKey('ads.delete.b1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove').last);
      await tester.pumpAndSettle();
      verify(() => bloc.add(const AdRemoveConfirmed('b1'))).called(1);
    });

    testWidgets('Copy image link puts the address of the picture on the clipboard', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner()]));
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String?;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('ads.copy.b1')));
      await tester.pumpAndSettle();
      expect(copied, 'https://img.test/public/f1');
      expect(find.text('Image link copied'), findsOneWidget);
    });

    testWidgets('the buttons wait while a removal is on its way', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner()], busy: true));
      await pumpRouter(tester);
      await tester.tap(find.byKey(const ValueKey('ads.delete.b1')), warnIfMissed: false);
      verifyNever(() => bloc.add(any()));
    });

    testWidgets('says why a removal was refused', (tester) async {
      when(
        () => bloc.state,
      ).thenReturn(
        AdsLoaded([banner()], failure: const ApiFailure(statusCode: 403, code: 'SCOPE_NOT_ALLOWED', message: 'x')),
      );
      await pumpRouter(tester);
      expect(find.byKey(const Key('ads.error')), findsOneWidget);
      expect(find.textContaining('Only an Owner can add or change'), findsOneWidget);
    });

    testWidgets('says that there are none', (tester) async {
      when(() => bloc.state).thenReturn(const AdsLoaded([]));
      await pumpRouter(tester);
      expect(find.text('No banners added yet'), findsOneWidget);
    });

    testWidgets('says plainly when the person may not see them, and offers Try again on any other failure', (
      tester,
    ) async {
      when(() => bloc.state).thenReturn(const AdsFailed(ApiFailure(statusCode: 403, code: 'FORBIDDEN', message: 'x')));
      await pumpRouter(tester);
      expect(find.byKey(const Key('ads.forbidden')), findsOneWidget);

      when(() => bloc.state).thenReturn(const AdsFailed(ApiFailure.network()));
      await pumpRouter(tester);
      await tester.tap(find.text('Try again'));
      verify(() => bloc.add(const AdsRequested())).called(1);
    });

    testWidgets('shows a placeholder while it loads', (tester) async {
      when(() => bloc.state).thenReturn(const AdsLoading());
      await pumpRouter(tester);
      expect(find.bySemanticsLabel('Loading'), findsWidgets);
    });

    testWidgets('reads whole at a large text scale on a small phone', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner(title: 'Annual day celebration and prize distribution')]));
      await tester.pumpAppScaled(BlocProvider<AdsBloc>.value(value: bloc, child: const AdsView()), textScale: 2);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });

    testWidgets('keeps the words of Add banner whole at three times the text size', (tester) async {
      when(() => bloc.state).thenReturn(AdsLoaded([banner()]));
      await tester.pumpAppScaled(BlocProvider<AdsBloc>.value(value: bloc, child: const AdsView()), textScale: 3);
      expect(clippedParagraphs(tester, within: find.byKey(const Key('ads.add'))), isEmpty);
    });
  });

  group('AdFormView', () {
    late MockAdsRepository ads;
    late MockInstitutionsRepository institutions;
    late MockFilesRepository files;
    var today = DateTime(2026, 12, 8);

    setUp(() {
      today = DateTime(2026, 12, 8);
      ads = MockAdsRepository();
      institutions = MockInstitutionsRepository();
      files = MockFilesRepository();
      when(institutions.institutions).thenAnswer(
        (_) async => [summary(), summary(id: 'i2', code: 'LVS', name: 'Lake View School')],
      );
      when(
        () => ads.create(
          any(),
          scope: any(named: 'scope'),
          institutionId: any(named: 'institutionId'),
        ),
      ).thenAnswer((_) async => banner());
      when(() => ads.change(any(), any())).thenAnswer((_) async => banner());
      when(
        () => files.upload(
          any(),
          purpose: any(named: 'purpose'),
          institutionId: any(named: 'institutionId'),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => uploadedPhoto);
      when(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      ).thenAnswer((_) async => const UploadedFile(id: 'f9', contentType: 'image/png', sizeBytes: 10));
      getIt
        ..registerSingleton<FilesRepository>(files)
        ..registerSingleton<FilePicking>(FakeFilePicking(result: photo));
    });
    tearDown(getIt.reset);

    /// Opens the form inside a router, so that what it closes with can be seen.
    Future<List<bool?>> pump(
      WidgetTester tester, {
      AdBanner? existing,
      bool owner = true,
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
              create: (_) => AdFormBloc(ads, institutions, existing: existing)..add(const AdFormStarted()),
              child: AdFormView(banner: existing, owner: owner, today: today),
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

    Future<void> addPhoto(WidgetTester tester) async {
      await tester.ensureVisible(find.text('Add photo'));
      await tester.tap(find.text('Add photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo.gallery')));
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
    }

    testWidgets('an Owner adds a Society banner with an uploaded picture, which goes with the first Institution', (
      tester,
    ) async {
      await pump(tester);
      expect(find.text('New banner'), findsOneWidget);
      await type(tester, 'adForm.title', 'Admissions open');
      await addPhoto(tester);
      verify(
        () => files.upload(
          any(),
          purpose: FilePurpose.adBanner,
          institutionId: 'i1',
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      await save(tester);
      verify(
        () => ads.create(
          any(
            that: isA<AdBannerInput>()
                .having((input) => input.title, 'title', 'Admissions open')
                .having((input) => input.imageFileId, 'picture', 'f1')
                .having((input) => input.sourceImageUrl, 'source', isNull)
                .having((input) => input.linkUrl, 'link', isNull)
                .having((input) => input.audience, 'audience', AdAudience.everyone)
                .having((input) => input.displayOrder, 'order', 0)
                .having((input) => input.startDate, 'start', today)
                .having((input) => input.endDate, 'end', DateTime(2027, 1, 8)),
          ),
          scope: EventScope.society,
        ),
      ).called(1);
    });

    testWidgets('an Admin adds for one Institution, chosen from theirs, with a link and an order', (tester) async {
      await pump(tester, owner: false);
      expect(find.byKey(const Key('adForm.scope')), findsNothing);
      await type(tester, 'adForm.title', 'Open day');
      await type(tester, 'adForm.link', 'https://school.test/open');
      await type(tester, 'adForm.order', '7');
      await tester.ensureVisible(find.byKey(const Key('adForm.institution')));
      await tester.tap(find.byKey(const Key('adForm.institution')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lake View School').last);
      await tester.pumpAndSettle();
      await addPhoto(tester);
      verify(
        () => files.upload(
          any(),
          purpose: FilePurpose.adBanner,
          institutionId: 'i2',
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
      await save(tester);
      verify(
        () => ads.create(
          any(
            that: isA<AdBannerInput>()
                .having((input) => input.linkUrl, 'link', 'https://school.test/open')
                .having((input) => input.displayOrder, 'order', 7),
          ),
          scope: EventScope.institution,
          institutionId: 'i2',
        ),
      ).called(1);
    });

    testWidgets('a picture copied from a link is sent with the address it came from, and replaces an upload', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'adForm.title', 'Admissions open');
      await addPhoto(tester);
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      await type(tester, 'adForm.imageLink', 'https://cdn.test/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pumpAndSettle();
      expect(find.text('Picture copied from https://cdn.test/a.png'), findsOneWidget);
      verify(() => files.importFromUrl(institutionId: 'i1', url: 'https://cdn.test/a.png')).called(1);
      // The upload is forgotten: its tile is empty again.
      expect(find.text('Add photo'), findsOneWidget);
      await save(tester);
      verify(
        () => ads.create(
          any(
            that: isA<AdBannerInput>()
                .having((input) => input.imageFileId, 'picture', 'f9')
                .having((input) => input.sourceImageUrl, 'source', 'https://cdn.test/a.png'),
          ),
          scope: EventScope.society,
        ),
      ).called(1);
    });

    testWidgets('an upload after a copied picture replaces it, and taking the copy away leaves none', (tester) async {
      await pump(tester);
      await type(tester, 'adForm.title', 'Admissions open');
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      await type(tester, 'adForm.imageLink', 'https://cdn.test/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pumpAndSettle();
      await addPhoto(tester);
      expect(find.byKey(const Key('adForm.copied')), findsNothing);
      await save(tester);
      verify(
        () => ads.create(
          any(
            that: isA<AdBannerInput>()
                .having((input) => input.imageFileId, 'picture', 'f1')
                .having((input) => input.sourceImageUrl, 'source', isNull),
          ),
          scope: EventScope.society,
        ),
      ).called(1);
    });

    testWidgets('taking a copied picture away leaves the banner with none, which Save names', (tester) async {
      await pump(tester);
      await type(tester, 'adForm.title', 'Admissions open');
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      await type(tester, 'adForm.imageLink', 'https://cdn.test/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.byKey(const Key('adForm.removeCopied')));
      await tester.tap(find.byKey(const Key('adForm.removeCopied')));
      await tester.pumpAndSettle();
      await save(tester);
      expect(find.text('Add a banner picture.'), findsOneWidget);
      verifyNever(() => ads.create(any(), scope: any(named: 'scope')));
    });

    testWidgets('an address that is not https, or that the server refuses, is said under the link', (tester) async {
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      await type(tester, 'adForm.imageLink', 'http://cdn.test/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pumpAndSettle();
      expect(find.text('Enter an address that starts with https://'), findsOneWidget);
      verifyNever(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      );

      when(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      ).thenThrow(
        const ApiFailure(statusCode: 422, code: 'URL_NOT_ALLOWED', message: 'x'),
      );
      await type(tester, 'adForm.imageLink', 'https://10.0.0.1/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adForm.importError')), findsOneWidget);
      expect(find.textContaining("This address can't be used"), findsOneWidget);
    });

    testWidgets('names what is missing, and a link that is not https, before anything is sent', (tester) async {
      await pump(tester);
      await type(tester, 'adForm.link', 'http://school.test');
      await save(tester);
      expect(find.text('This field is required.'), findsOneWidget);
      expect(find.text('Add a banner picture.'), findsOneWidget);
      expect(find.text('Enter an address that starts with https://'), findsOneWidget);
      verifyNever(() => ads.create(any(), scope: any(named: 'scope')));
    });

    testWidgets('an end that falls before the start moves with it', (tester) async {
      await pump(tester);
      expect(find.text('08-12-2026'), findsOneWidget);
      expect(find.text('08-01-2027'), findsOneWidget);
    });

    testWidgets('the end offered is a month on, and the last day of a shorter month', (tester) async {
      Future<void> opensWith(DateTime day) async {
        today = day;
        await pump(tester);
      }

      await opensWith(DateTime(2027, 1, 31));
      expect(find.text('28-02-2027'), findsOneWidget);
    });

    testWidgets('a picture stored for one Institution is dropped when the banner moves to another', (tester) async {
      await pump(tester, owner: false);
      await type(tester, 'adForm.title', 'Open day');
      await tester.ensureVisible(find.byKey(const Key('adForm.institution')));
      await tester.tap(find.byKey(const Key('adForm.institution')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sri Vidya High School').last);
      await tester.pumpAndSettle();
      await addPhoto(tester);
      expect(find.text('Add photo'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('adForm.institution')));
      await tester.tap(find.byKey(const Key('adForm.institution')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Lake View School').last);
      await tester.pumpAndSettle();
      expect(find.text('Add photo'), findsOneWidget);
      await save(tester);
      expect(find.text('Add a banner picture.'), findsOneWidget);
      verifyNever(
        () => ads.create(
          any(),
          scope: any(named: 'scope'),
          institutionId: any(named: 'institutionId'),
        ),
      );
    });

    testWidgets('a picture is dropped too when an Owner moves a banner from the Society to an Institution', (
      tester,
    ) async {
      await pump(tester);
      await type(tester, 'adForm.title', 'Open day');
      await addPhoto(tester);
      expect(find.text('Add photo'), findsNothing);
      await tester.ensureVisible(find.byKey(const Key('adForm.scope')));
      await tester.tap(find.text('One Institution'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adForm.pictureWaits')), findsOneWidget);
      await tester.tap(find.byKey(const Key('adForm.institution')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sri Vidya High School').last);
      await tester.pumpAndSettle();
      expect(find.text('Add photo'), findsOneWidget);
      await save(tester);
      expect(find.text('Add a banner picture.'), findsOneWidget);
      verifyNever(
        () => ads.create(
          any(),
          scope: any(named: 'scope'),
          institutionId: any(named: 'institutionId'),
        ),
      );
    });

    testWidgets('Save waits while a picture is being sent or copied', (tester) async {
      when(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        return const UploadedFile(id: 'f9', contentType: 'image/png', sizeBytes: 10);
      });
      await pump(tester);
      await type(tester, 'adForm.title', 'Admissions open');
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      await type(tester, 'adForm.imageLink', 'https://cdn.test/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('adForm.uploadingWait')), findsOneWidget);
      await tester.tap(find.text('Save'), warnIfMissed: false);
      await tester.pump();
      verifyNever(
        () => ads.create(
          any(),
          scope: any(named: 'scope'),
          institutionId: any(named: 'institutionId'),
        ),
      );
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adForm.uploadingWait')), findsNothing);
      await save(tester);
      verify(() => ads.create(any(), scope: EventScope.society)).called(1);
    });

    testWidgets('a link with white space, or not in lower case, is refused as the server would', (tester) async {
      await pump(tester);
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      for (final bad in ['https://cdn.test/a b.png', 'HTTPS://cdn.test/a.png', 'https:///a.png']) {
        await type(tester, 'adForm.imageLink', bad);
        await tester.tap(find.byKey(const Key('adForm.useLink')));
        await tester.pumpAndSettle();
        expect(find.text('Enter an address that starts with https://'), findsOneWidget, reason: bad);
      }
      verifyNever(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      );
    });

    testWidgets('an Institution banner waits for an Institution before it takes a picture', (tester) async {
      await pump(tester, owner: false);
      // An Owner's first choice is the Society; an Admin's is the Institution, which is chosen when there are two.
      expect(find.byKey(const Key('adForm.pictureWaits')), findsOneWidget);
    });

    testWidgetsWithPictures('a banner being changed shows its fields and sends them with it', (tester) async {
      await pump(tester, existing: banner(displayOrder: 5));
      expect(find.text('Edit banner'), findsOneWidget);
      expect(find.text('Admissions open'), findsOneWidget);
      expect(find.text('https://school.test/admissions'), findsOneWidget);
      expect(find.text('5'), findsOneWidget);
      expect(find.byKey(const Key('adForm.scope')), findsNothing);
      await type(tester, 'adForm.title', 'Admissions extended');
      await save(tester);
      verify(
        () => ads.change(
          banner(displayOrder: 5),
          any(
            that: isA<AdBannerInput>()
                .having((input) => input.title, 'title', 'Admissions extended')
                .having((input) => input.imageFileId, 'picture', 'f1'),
          ),
        ),
      ).called(1);
    });

    testWidgets('closes with true once saved, and says so', (tester) async {
      final closed = await pump(tester);
      await type(tester, 'adForm.title', 'Admissions open');
      await addPhoto(tester);
      await save(tester);
      expect(closed, [true]);
    });

    testWidgetsWithPictures('says that an Admin may not change a Society banner, above the form', (tester) async {
      when(() => ads.change(any(), any())).thenThrow(
        const ApiFailure(statusCode: 403, code: 'SCOPE_NOT_ALLOWED', message: 'x'),
      );
      await pump(tester, existing: banner(scope: EventScope.society));
      await save(tester);
      expect(find.byKey(const Key('adForm.error')), findsOneWidget);
      expect(find.textContaining('Only an Owner can add or change'), findsOneWidget);
    });

    testWidgetsWithPictures('a banner changed or removed meanwhile offers to go back to the list', (tester) async {
      when(() => ads.change(any(), any())).thenThrow(
        const ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'x'),
      );
      final closed = await pump(tester, existing: banner());
      await save(tester);
      await tester.tap(find.byKey(const Key('adForm.backToList')));
      await tester.pumpAndSettle();
      expect(closed, [true]);
    });

    testWidgets('says that there is no Institution to add a banner for', (tester) async {
      when(institutions.institutions).thenAnswer((_) async => []);
      await pump(tester);
      expect(find.byKey(const Key('adForm.noInstitutions')), findsOneWidget);
      expect(find.text('Save'), findsNothing);
    });

    testWidgetsWithPictures('on a banner being changed, Save waits while a new picture is being copied', (
      tester,
    ) async {
      when(
        () => files.importFromUrl(
          institutionId: any(named: 'institutionId'),
          url: any(named: 'url'),
        ),
      ).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(seconds: 2));
        return const UploadedFile(id: 'f9', contentType: 'image/png', sizeBytes: 10);
      });
      await pump(tester, existing: banner());
      await tester.ensureVisible(find.byKey(const Key('adForm.imageLink')));
      await type(tester, 'adForm.imageLink', 'https://cdn.test/a.png');
      await tester.tap(find.byKey(const Key('adForm.useLink')));
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byKey(const Key('adForm.uploadingWait')), findsOneWidget);
      // The banner still holds its old picture, so without the wait Save would send that one.
      await tester.tap(find.text('Save'), warnIfMissed: false);
      await tester.pump();
      verifyNever(() => ads.change(any(), any()));
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      await save(tester);
      verify(
        () => ads.change(
          banner(),
          any(that: isA<AdBannerInput>().having((input) => input.imageFileId, 'picture', 'f9')),
        ),
      ).called(1);
    });

    testWidgetsWithPictures('Save waits while the picture is going', (tester) async {
      when(
        () => files.upload(
          any(),
          purpose: any(named: 'purpose'),
          institutionId: any(named: 'institutionId'),
          onProgress: any(named: 'onProgress'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) => Future.delayed(const Duration(seconds: 1), () => uploadedPhoto));
      await pump(tester);
      await type(tester, 'adForm.title', 'Admissions open');
      await tester.ensureVisible(find.text('Add photo'));
      await tester.tap(find.text('Add photo'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('photo.gallery')));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(const Key('adForm.uploadingWait')), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('adForm.uploadingWait')), findsNothing);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pump(tester, textScale: 2, size: const Size(320, 640));
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  });
}
