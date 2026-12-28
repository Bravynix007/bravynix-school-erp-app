import 'dart:async';

import 'package:bravynix_school_erp/app/app.dart';
import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/device/device_phone_settings.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/storage/install_marker.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/glass_dock_nav.dart';
import 'package:bravynix_school_erp/core/widgets/quick_access_tile.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_of_notice_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_bell_button.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import '../helpers/attendance.dart';
import '../helpers/diary.dart';
import '../helpers/events.dart';
import '../helpers/exam_papers.dart';
import '../helpers/exams.dart';
import '../helpers/fake_http.dart';
import '../helpers/institutions.dart';
import '../helpers/marks_sheets.dart';
import '../helpers/network.dart';
import '../helpers/notifications.dart';
import '../helpers/photo_links.dart';
import '../helpers/shell.dart';
import '../helpers/timetable.dart';

/// The whole app wired as in production, with only the phone and the network faked.
Map<String, Object?> _owner(String societyId, {String? name}) => {
  'roleCode': 2,
  'societyId': societyId,
  'societyName': ?name,
};

class _FakePush implements PushMessaging {
  const new(
    this._token,
    this.tokenRefreshes, {
    this.screenTaps = const Stream.empty(),
    this.launch,
  });

  final String _token;
  final String? launch;

  @override
  final Stream<String> tokenRefreshes;

  @override
  final Stream<String> screenTaps;

  @override
  Future<String?> token() async => _token;

  @override
  Future<String?> launchScreen() async => launch;

  @override
  Future<bool> alertsRefused() async => false;
}

/// Preferences that fail for the language choice and work for everything else.
base class _NoLanguageMemory extends InMemorySharedPreferencesAsync {
  new() : super.empty();

  static void _refuse(String key) {
    if (key.startsWith('app.language')) throw PlatformException(code: 'unreadable');
  }

  @override
  Future<String?> getString(String key, SharedPreferencesOptions options) {
    _refuse(key);
    return super.getString(key, options);
  }

  @override
  Future<bool?> getBool(String key, SharedPreferencesOptions options) {
    _refuse(key);
    return super.getBool(key, options);
  }

  @override
  Future<bool> setString(String key, String value, SharedPreferencesOptions options) {
    _refuse(key);
    return super.setString(key, value, options);
  }
}

void main() {
  const config = AppConfig(apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '0.1.0');

  Future<FakeHttpAdapter> start(
    WidgetTester tester, {
    required Future<FakeReply> Function(String path) reply,
    AuthTokens? tokens,
    PushMessaging? push,
    PhotoLinks? photoLinks,
    AppLanguage? language,
    String? rememberedLanguage,
    SharedPreferencesAsyncPlatform? preferences,
  }) async {
    // Every home has the bell, which reads the unread count.
    final adapter = FakeHttpAdapter(
      (options) =>
          options.path == 'notifications/unread-count' ? Future.value(okReply({'count': 2})) : reply(options.path),
    );
    // The app keeps the child a parent chose in the preferences; here they stay in memory.
    SharedPreferencesAsyncPlatform.instance =
        preferences ?? InMemorySharedPreferencesAsync.withData({'app.language': ?rememberedLanguage});
    await configureDependencies(
      config,
      device: device,
      tokens: InMemoryTokenStorage(tokens),
      installMarker: InMemoryInstallMarker(started: true),
      network: FakeNetworkStatus(),
      httpAdapter: adapter,
      appLanguage: language,
    );
    if (push != null) {
      getIt
        ..unregister<PushMessaging>()
        ..registerSingleton<PushMessaging>(push);
    }
    if (photoLinks != null) {
      getIt
        ..unregister<PhotoLinks>()
        ..registerSingleton<PhotoLinks>(photoLinks);
    }
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    return adapter;
  }

  tearDown(getIt.reset);

  /// The last request that was not the home reading its cards again for a child that was switched to.
  RequestOptions lastRead(FakeHttpAdapter adapter) =>
      adapter.requests.lastWhere((request) => request.uri.path != '/v1/home');

  testWidgets('with no session, starts on sign-in', (tester) async {
    await start(tester, reply: (_) async => throw StateError('no call expected'));
    expect(find.text('Welcome back'), findsOneWidget);
    // Every Open settings button asks for it only when tapped.
    expect(getIt<PhoneSettings>(), isA<DevicePhoneSettings>());
  });

  testWidgets('with a stored session, restores it from /me and opens home', (tester) async {
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => path == 'society/access-blocks' || path == 'institutions'
          ? okReply([])
          : okReply({
              'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
              'contexts': [_owner('s1')],
            }),
    );
    // An Owner's home also asks what is blocked in the Society (SOC-02), which Institutions there are (INS-01) and how
    // many notices are unread (NTF-02). With no Institution there are no cards to read.
    expect(
      adapter.paths,
      unorderedEquals(['/v1/me', '/v1/society/access-blocks', '/v1/institutions', '/v1/notifications/unread-count']),
    );
    expect(find.byKey(const Key('home.greeting')), findsOneWidget);
  });

  group('the two tabs', () {
    const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');
    Future<FakeReply> owner(String path) async => path == 'society/access-blocks' || path == 'institutions'
        ? okReply([])
        : okReply({
            'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
            'contexts': [_owner('s1')],
          });

    testWidgets('Home and Profile sit in the glass navigation over the aurora, and Profile is a tab, not a page', (
      tester,
    ) async {
      await start(tester, tokens: tokens, reply: owner);
      expect(find.byType(AuroraBackdrop), findsOneWidget);
      expect(find.byType(GlassDockNav), findsOneWidget);
      expect(find.text('Home'), findsWidgets);
      expect(find.byTooltip('Profile'), findsOneWidget);
      expect(find.text('Chat Buddy'), findsNothing, reason: 'Chat Buddy is for parents');

      await openProfileTab(tester);
      expect(find.byKey(const Key('profile.logOut')), findsOneWidget);
      expect(find.byTooltip('Back'), findsNothing, reason: 'a tab has no way back');
      expect(find.byType(GlassDockNav), findsOneWidget);

      await tester.tap(find.byTooltip('Home'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.greeting')), findsOneWidget);
    });

    testWidgets('the navigation marks the tab that is open', (tester) async {
      await start(tester, tokens: tokens, reply: owner);
      int selected() => tester.widget<GlassDockNav>(find.byType(GlassDockNav)).currentIndex;
      expect(selected(), 0);
      await openProfileTab(tester);
      expect(selected(), 1);
      await tester.tap(find.byTooltip('Home'));
      await tester.pumpAndSettle();
      expect(selected(), 0);
    });

    testWidgets("the end of an Owner's home scrolls clear of the navigation", (tester) async {
      await start(tester, tokens: tokens, reply: owner);
      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(100000);
      await tester.pumpAndSettle();
      final lowest = tester
          .widgetList<QuickAccessTile>(find.byType(QuickAccessTile))
          .map((tile) => tester.getRect(find.byWidget(tile)).bottom)
          .reduce((a, b) => a > b ? a : b);
      expect(lowest, lessThanOrEqualTo(tester.getRect(find.byType(GlassDockNav)).top));
    });

    testWidgets('a screen opened from a tab covers the navigation and gives it back on return', (tester) async {
      await start(tester, tokens: tokens, reply: owner);
      await tester.tap(find.byType(NotificationBellButton));
      await tester.pumpAndSettle();
      expect(find.byType(GlassDockNav), findsNothing);
      await tester.tap(find.byTooltip('Back'));
      await tester.pumpAndSettle();
      expect(find.byType(GlassDockNav), findsOneWidget);
    });

    testWidgets("the parent's Chat Buddy sits in the dock, and the end of the home scrolls clear of it", (
      tester,
    ) async {
      await start(
        tester,
        tokens: tokens,
        reply: (path) async => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [
            {
              'roleCode': 5,
              'isBlocked': false,
              'children': [
                {
                  'studentId': 's1',
                  'firstName': 'Diya',
                  'lastName': 'Shetty',
                  'institutionName': 'Green Valley School',
                  'className': '7th',
                  'sectionName': 'A',
                  'isBlocked': false,
                },
              ],
            },
          ],
        }),
      );
      final nav = tester.getRect(find.byType(GlassDockNav));
      expect(
        find.descendant(of: find.byType(GlassDockNav), matching: find.text('Chat Buddy')),
        findsOneWidget,
        reason: 'no button floats over the cards',
      );
      tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(100000);
      await tester.pumpAndSettle();
      final lowest = tester
          .widgetList<QuickAccessTile>(find.byType(QuickAccessTile))
          .map((tile) => tester.getRect(find.byWidget(tile)).bottom)
          .reduce((a, b) => a > b ? a : b);
      expect(lowest, lessThanOrEqualTo(nav.top), reason: 'the last tiles clear the dock, the button and the fade');
    });

    testWidgets('the end of Profile scrolls clear of the navigation', (tester) async {
      await start(tester, tokens: tokens, reply: owner);
      await openProfileTab(tester);
      final logOut = find.byKey(const Key('profile.logOut'));
      await tester.scrollUntilVisible(logOut, 200, scrollable: find.byType(Scrollable).first);
      await tester.pumpAndSettle();
      expect(tester.getRect(logOut).bottom, lessThanOrEqualTo(tester.getRect(find.byType(GlassDockNav)).top));
    });

    testWidgets('back on Profile goes to Home, and back on Home leaves the app', (tester) async {
      var closed = 0;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'SystemNavigator.pop') closed += 1;
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
      await start(tester, tokens: tokens, reply: owner);
      await openProfileTab(tester);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.greeting')), findsOneWidget);
      expect(find.byKey(const Key('profile.logOut')), findsNothing);
      expect(closed, 0);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(closed, 1);
    });

    testWidgets('a redirect to Profile for an Owner without a staff record shows the Profile tab', (tester) async {
      await start(tester, tokens: tokens, reply: owner);
      final context = tester.element(find.byType(GlassDockNav));
      unawaited(GoRouter.of(context).push(AppRoutes.ownStaffRecord));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('profile.logOut')), findsOneWidget);
      expect(find.byType(GlassDockNav), findsOneWidget);
    });

    testWidgets('a tab keeps what it showed while the other is open', (tester) async {
      final adapter = await start(tester, tokens: tokens, reply: owner);
      final reads = adapter.paths.where((path) => path == '/v1/institutions').length;
      await openProfileTab(tester);
      await tester.tap(find.byTooltip('Home'));
      await tester.pumpAndSettle();
      expect(adapter.paths.where((path) => path == '/v1/institutions').length, reads, reason: 'Home was not rebuilt');
    });
  });

  testWidgets('the accent picked in Profile colours the app at once and is the one it opens in next time', (
    tester,
  ) async {
    const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');
    Future<FakeReply> reply(String path) async => path == 'society/access-blocks'
        ? okReply([])
        : okReply({
            'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
            'contexts': [_owner('s1')],
          });
    Color primary() => Theme.of(tester.element(find.byType(Scaffold).first)).colorScheme.primary;

    await start(tester, tokens: tokens, reply: reply);
    expect(primary(), AppAccent.teal.primary);

    await openProfileTab(tester);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('accent.royalPurple')));
    await tester.pumpAndSettle();
    expect(primary(), AppAccent.royalPurple.primary);

    // A new start of the app, with the same preferences.
    await tester.pumpWidget(const SizedBox());
    await getIt.reset();
    await configureDependencies(
      config,
      device: device,
      tokens: InMemoryTokenStorage(tokens),
      installMarker: InMemoryInstallMarker(started: true),
      network: FakeNetworkStatus(),
      httpAdapter: FakeHttpAdapter(
        (options) =>
            options.path == 'notifications/unread-count' ? Future.value(okReply({'count': 0})) : reply(options.path),
      ),
    );
    await tester.pumpWidget(const App());
    await tester.pumpAndSettle();
    expect(primary(), AppAccent.royalPurple.primary);
  });

  testWidgets('a parent opens on their first child and can switch to a sibling, and logging out clears it', (
    tester,
  ) async {
    Map<String, Object?> child(String id, String name) => {
      'studentId': id,
      'firstName': name,
      'lastName': 'Shetty',
      'institutionName': 'Green Valley School',
      'className': '7th',
      'sectionName': 'A',
      'isBlocked': false,
    };
    await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => path == 'auth/logout'
          ? okReply(null)
          : okReply({
              'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
              'contexts': [
                {
                  'roleCode': 5,
                  'isBlocked': false,
                  'children': [child('s1', 'Diya'), child('s2', 'Arun')],
                },
              ],
            }),
    );
    expect(find.text('Diya Shetty'), findsOneWidget);

    await tester.tap(find.byKey(const Key('child.switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('child.option.s2')));
    await tester.pumpAndSettle();
    expect(find.text('Arun Shetty'), findsOneWidget);
    expect(find.text('Diya Shetty'), findsNothing);

    await logOutFromProfile(tester);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.byKey(const Key('child.switcher')), findsNothing);
  });

  testWidgets('a parent reads the events of the child shown, and of the sibling after switching', (tester) async {
    Map<String, Object?> child(String id, String name) => {
      'studentId': id,
      'firstName': name,
      'institutionName': 'Green Valley School',
      'isBlocked': false,
    };
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => switch (path) {
        'events' => okReply([eventJson()]),
        'events/e1' => okReply(eventJson()),
        _ => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [
            {
              'roleCode': 5,
              'isBlocked': false,
              'children': [child('s1', 'Diya'), child('s2', 'Arun')],
            },
          ],
        }),
      },
    );
    List<String?> asked() => [
      for (final request in adapter.requests.where((request) => request.uri.path == '/v1/events'))
        request.uri.queryParameters['studentId'],
    ];

    await tester.tap(find.byKey(const Key('home.quick.events')));
    await tester.pumpAndSettle();
    expect(find.text('Annual Day'), findsOneWidget);
    expect(asked(), ['s1']);

    await tester.tap(find.byKey(const Key('child.switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('child.option.s2')));
    await tester.pumpAndSettle();
    expect(asked(), ['s1', 's2']);

    await tester.tap(find.text('Annual Day'));
    await tester.pumpAndSettle();
    expect(find.text('20-11-2026 to 22-11-2026'), findsOneWidget);
    expect(lastRead(adapter).uri.queryParameters, {'studentId': 's2'});
  });

  testWidgets('a parent reads the timetable of the child shown, and of the sibling after switching', (tester) async {
    Map<String, Object?> child(String id, String name) => {
      'studentId': id,
      'firstName': name,
      'institutionName': 'Green Valley School',
      'isBlocked': false,
    };
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => switch (path) {
        'timetable/entries' => okReply([entryJson()]),
        _ => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [
            {
              'roleCode': 5,
              'isBlocked': false,
              'children': [child('s1', 'Diya'), child('s2', 'Arun')],
            },
          ],
        }),
      },
    );
    List<String?> asked() => [
      for (final request in adapter.requests.where((request) => request.uri.path == '/v1/timetable/entries'))
        request.uri.queryParameters['studentId'],
    ];

    await tester.tap(find.byKey(const Key('home.quick.timetable')));
    await tester.pumpAndSettle();
    expect(find.text('Monday'), findsOneWidget);
    expect(asked(), ['s1']);

    await tester.tap(find.byKey(const Key('child.switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('child.option.s2')));
    await tester.pumpAndSettle();
    expect(asked(), ['s1', 's2']);
  });

  testWidgets('a teacher reads their own week at the Institution chosen', (tester) async {
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => switch (path) {
        'institutions' => okReply([summaryJson()]),
        'timetable/entries' => okReply([entryJson(dayOfWeek: 2)]),
        _ => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [
            {'roleCode': 4, 'isBlocked': false, 'societyId': 's1', 'societyName': 'North Trust', 'staffMemberId': 'f1'},
          ],
        }),
      },
    );
    await tester.tap(find.byKey(const Key('home.quick.timetable')));
    await tester.pumpAndSettle();
    expect(find.text('Tuesday'), findsOneWidget);
    final read = adapter.requests.singleWhere((request) => request.uri.path == '/v1/timetable/entries');
    expect(read.uri.queryParameters, {'staffMemberId': 'me', 'institutionId': 'i1'});
  });

  testWidgets('a teacher at two Institutions reads the week of the one switched to, not the first', (tester) async {
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => switch (path) {
        'institutions' => okReply([summaryJson(), summaryJson(id: 'i2')]),
        'timetable/entries' => okReply([entryJson(dayOfWeek: 2)]),
        _ => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [
            {'roleCode': 4, 'isBlocked': false, 'societyId': 's1', 'societyName': 'North Trust', 'staffMemberId': 'f1'},
          ],
        }),
      },
    );
    List<String?> asked() => [
      for (final request in adapter.requests.where((request) => request.uri.path == '/v1/timetable/entries'))
        request.uri.queryParameters['institutionId'],
    ];

    await tester.tap(find.byKey(const Key('home.quick.timetable')));
    await tester.pumpAndSettle();
    expect(asked(), ['i1']);

    await tester.tap(find.byKey(const Key('institutionScope.switcher')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('institutionScope.option.i2')));
    await tester.pumpAndSettle();
    expect(asked(), ['i1', 'i2']);
  });

  testWidgets('a notice about a marks sheet opens the marks of that sheet, whichever Institution it is of', (
    tester,
  ) async {
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => switch (path) {
        'society/access-blocks' => okReply([]),
        'me/push-device' => okReply(null),
        'institutions' => okReply([summaryJson(), summaryJson(id: 'i2')]),
        'notifications' => okReply(
          [
            inboxItemJson(target: {'type': 9, 'id': 'm1'}),
          ],
          meta: {'limit': 20, 'nextCursor': null, 'hasMore': false},
        ),
        'notifications/n1/read' => okReply(inboxItemJson(isRead: true)),
        'marks-sheets/m1' => okReply(sheetSummaryJson(paperId: 'p9')),
        'exam-papers/p9/marks-sheet' => okReply(sheetJson()),
        _ => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [_owner('s1')],
        }),
      },
    );
    await tester.tap(find.byKey(const Key('home.bell')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inbox.item.n1')));
    await tester.pumpAndSettle();
    // The notice names the sheet; its paper is read in the notice's place, and not the list of sheets.
    expect(adapter.paths, containsAllInOrder(['/v1/marks-sheets/m1', '/v1/exam-papers/p9/marks-sheet']));
    expect(adapter.paths, isNot(contains('/v1/marks-sheets')));
    expect(find.byType(MarksSheetPage), findsOneWidget);
    // The lookup is replaced by the sheet, so Back goes to the inbox and not to a lookup that has nothing to show.
    expect(find.byType(MarksOfNoticePage), findsNothing);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(MarksSheetPage), findsNothing);
    expect(find.byType(MarksOfNoticePage), findsNothing);
    expect(find.byKey(const ValueKey('inbox.item.n1')), findsOneWidget);
  });

  testWidgets('a notice about an event opens it for the child the notice is about, not the one shown', (tester) async {
    Map<String, Object?> child(String id, String name, String school) => {
      'studentId': id,
      'firstName': name,
      'institutionName': school,
      'isBlocked': false,
    };
    final adapter = await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => switch (path) {
        'notifications' => okReply(
          [
            inboxItemJson(target: {'type': 3, 'id': 'e1'})..['studentId'] = 's2',
          ],
          meta: {'limit': 20, 'nextCursor': null, 'hasMore': false},
        ),
        'notifications/n1/read' => okReply(inboxItemJson(isRead: true)),
        'events/e1' => okReply(eventJson()),
        _ => okReply({
          'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
          'contexts': [
            {
              'roleCode': 5,
              'isBlocked': false,
              'children': [child('s1', 'Diya', 'Green Valley School'), child('s2', 'Arun', 'Lake View School')],
            },
          ],
        }),
      },
    );
    // Diya, the first child, is the one shown on the home.
    expect(find.text('Diya'), findsOneWidget);
    await tester.tap(find.byKey(const Key('home.bell')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('inbox.item.n1')));
    await tester.pumpAndSettle();
    expect(find.text('Annual Day'), findsOneWidget);
    expect(lastRead(adapter).uri.path, '/v1/events/e1');
    expect(lastRead(adapter).uri.queryParameters, {'studentId': 's2'});
    // The event names its child itself, so the child shown at the top is left as it was.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Diya'), findsOneWidget);
    expect(find.text('Arun'), findsNothing);
  });

  group('a notice about a child opens that child’s screen, not the one shown', () {
    Map<String, Object?> child(String id, String name, String school) => {
      'studentId': id,
      'firstName': name,
      'institutionName': school,
      'isBlocked': false,
    };

    for (final (name, target, path, shows, asks)
        in <(String, Map<String, Object?>, String, String, Map<String, String>)>[
          (
            'an absent alert opens the attendance calendar',
            {'type': 1, 'id': 'x1'},
            'students/s2/attendance',
            '66.67%',
            {},
          ),
          (
            'a diary entry opens the diary on the day it is for',
            {'type': 2, 'id': 'x1', 'date': '2026-11-10'},
            'diary-entries',
            'Exercise 4.2, questions 1 to 5.',
            {'studentId': 's2', 'date': '2026-11-10'},
          ),
          (
            "an exam notice opens the exams of the child it is about, under that child's datesheet",
            {'type': 4, 'id': 'e1'},
            'exams',
            'Exam datesheet',
            {'studentId': 's2'},
          ),
        ]) {
      testWidgets(name, (tester) async {
        final adapter = await start(
          tester,
          tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
          reply: (requested) async => switch (requested) {
            'notifications' => okReply(
              [
                inboxItemJson(target: target)..['studentId'] = 's2',
              ],
              meta: {'limit': 20, 'nextCursor': null, 'hasMore': false},
            ),
            'notifications/n1/read' => okReply(inboxItemJson(isRead: true)),
            'students/s2/attendance' => okReply(calendarJson()),
            'diary-entries' => okReply([diaryJson()]),
            'exams' => okReply([examJson()]),
            _ => okReply({
              'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
              'contexts': [
                {
                  'roleCode': 5,
                  'isBlocked': false,
                  'children': [child('s1', 'Diya', 'Green Valley School'), child('s2', 'Arun', 'Lake View School')],
                },
              ],
            }),
          },
        );
        // Diya, the first child, is the one shown on the home.
        expect(find.text('Diya'), findsOneWidget);
        await tester.tap(find.byKey(const Key('home.bell')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const ValueKey('inbox.item.n1')));
        await tester.pumpAndSettle();
        expect(find.text(shows), findsOneWidget);
        expect(find.text('Arun'), findsOneWidget);
        expect(lastRead(adapter).uri.path, '/v1/$path');
        expect(lastRead(adapter).uri.queryParameters['studentId'] ?? 's2', 's2');
        for (final MapEntry(:key, :value) in asks.entries) {
          expect(lastRead(adapter).uri.queryParameters[key], value, reason: key);
        }
      });
    }

    testWidgets('an exam notice shows the exam it names, not the one the datesheet would open on', (tester) async {
      final adapter = await start(
        tester,
        tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
        reply: (requested) async => switch (requested) {
          'notifications' => okReply(
            [
              inboxItemJson(target: {'type': 4, 'id': 'e1'})..['studentId'] = 's2',
            ],
            meta: {'limit': 20, 'nextCursor': null, 'hasMore': false},
          ),
          'notifications/n1/read' => okReply(inboxItemJson(isRead: true)),
          // Term 1 is over and Term 2 is next, so with no notice the datesheet opens on Term 2.
          'exams' => okReply([
            examJson(datesheetPublishedAt: '2026-08-01T09:00:00.000Z'),
            examJson(
              id: 'e2',
              name: 'Term 2',
              startDate: '2099-08-10',
              endDate: '2099-08-14',
              datesheetPublishedAt: '2099-08-01T09:00:00.000Z',
            ),
          ]),
          'exams/e1/papers' => okReply([paperJson(forParent: true)]),
          'exams/e2/papers' => okReply([paperJson(id: 'p2', subjectName: 'Physics', forParent: true)]),
          _ => okReply({
            'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
            'contexts': [
              {
                'roleCode': 5,
                'isBlocked': false,
                'children': [child('s1', 'Diya', 'Green Valley School'), child('s2', 'Arun', 'Lake View School')],
              },
            ],
          }),
        },
      );
      await tester.tap(find.byKey(const Key('home.bell')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inbox.item.n1')));
      await tester.pumpAndSettle();
      expect(find.text('Mathematics'), findsOneWidget);
      expect(find.text('Physics'), findsNothing);
      expect(adapter.paths, contains('/v1/exams/e1/papers'));
      expect(adapter.paths, isNot(contains('/v1/exams/e2/papers')));
    });
  });

  group('the language', () {
    const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');
    const offered = {'en': 'English', 'kn': 'ಕನ್ನಡ', 'hi': 'हिन्दी'};
    Map<String, Object?> me(String language, {List<Object?>? contexts}) => {
      'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': language},
      'contexts': contexts ?? [_owner('s1')],
    };
    Future<FakeReply> Function(String) api(Map<String, Object?> session) =>
        (path) async => switch (path) {
          'society/access-blocks' || 'institutions' => okReply([]),
          'me/push-device' => okReply(null),
          'auth/context' => okReply({'accessToken': 'a2', 'activeContext': _owner('s2')}),
          'auth/otp' => okReply({'resendAfterSeconds': 60, 'expiresInSeconds': 600}),
          'auth/otp/verify' => okReply({
            'accessToken': 'a',
            'accessTokenExpiresAt': '2026-10-23T04:25:00.000Z',
            'refreshToken': 'r',
            'session': {'id': 'x1', 'activeContext': null},
            ...session,
          }),
          _ => okReply(session),
        };
    Iterable<RequestOptions> saves(FakeHttpAdapter adapter) =>
        adapter.requests.where((request) => request.uri.path == '/v1/me' && request.method == 'PATCH');
    Object? registeredIn(FakeHttpAdapter adapter) =>
        bodyOf(adapter.requests.lastWhere((request) => request.uri.path == '/v1/me/push-device'))['language'];

    Future<void> signIn(WidgetTester tester) async {
      await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
      await tester.tap(find.byKey(const Key('login.sendCode')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.code')), '482017');
      await tester.pumpAndSettle();
    }

    Future<void> choose(WidgetTester tester, Key opener, String code) async {
      await tester.tap(find.byKey(opener));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(ValueKey('language.option.$code')));
      await tester.pumpAndSettle();
    }

    testWidgets('a restored session is shown, asked for and alerted in the account’s language', (tester) async {
      final language = AppLanguage(initial: 'en', offered: offered);
      final adapter = await start(
        tester,
        tokens: tokens,
        reply: api(me('kn')),
        push: const _FakePush('tok-1', Stream.empty()),
        language: language,
      );
      expect(language.value, 'kn');
      expect(registeredIn(adapter), 'kn');
      expect(saves(adapter), isEmpty);
    });

    testWidgets('the sign-in screen opens in the language the phone last showed', (tester) async {
      final language = AppLanguage(initial: 'en', offered: offered);
      await start(tester, reply: api(me('en')), language: language, rememberedLanguage: 'kn');
      expect(language.value, 'kn');
    });

    testWidgets('with no internet, the app opens and asks in the language the phone last showed', (tester) async {
      final adapter = await start(
        tester,
        tokens: tokens,
        reply: (path) async => throw DioException.connectionError(
          requestOptions: RequestOptions(path: path),
          reason: 'offline',
        ),
        language: AppLanguage(initial: 'en'),
        rememberedLanguage: 'kn',
      );
      final kannada = lookupAppLocalizations(const Locale('kn'));
      expect(find.text(kannada.authRestoreTitle), findsOneWidget);
      expect(find.text(kannada.retry), findsOneWidget);
      expect(adapter.requests.first.headers['Accept-Language'], 'kn');
    });

    testWidgets('a sign-in on a phone someone else left in Kannada does not give an English account Kannada', (
      tester,
    ) async {
      final language = AppLanguage(initial: 'en', offered: offered);
      final adapter = await start(tester, reply: api(me('en')), language: language, rememberedLanguage: 'kn');
      await signIn(tester);
      expect(saves(adapter), isEmpty);
      expect(language.value, 'en');
    });

    testWidgets('a phone that cannot read or keep the choice still starts, and follows the account', (tester) async {
      final language = AppLanguage(initial: 'en', offered: offered);
      await start(tester, reply: api(me('hi')), language: language, preferences: _NoLanguageMemory());
      expect(find.text('Welcome back'), findsOneWidget);
      await signIn(tester);
      expect(language.value, 'hi');
    });

    testWidgets('a restored session follows an account in English, even on a Kannada phone', (tester) async {
      final language = AppLanguage(initial: 'kn', offered: offered);
      final adapter = await start(tester, tokens: tokens, reply: api(me('en')), language: language);
      expect(language.value, 'en');
      expect(saves(adapter), isEmpty);
    });

    testWidgets('a fresh sign-in on a Kannada phone gives the account Kannada', (tester) async {
      final language = AppLanguage(initial: 'kn', offered: offered);
      final adapter = await start(tester, reply: api(me('en')), language: language);
      await signIn(tester);
      expect(saves(adapter).single.data, {'preferredLanguage': 'kn'});
      expect(language.value, 'kn');
    });

    testWidgets('a fresh sign-in takes the language picked on the sign-in screen', (tester) async {
      final language = AppLanguage(initial: 'en', offered: offered);
      final adapter = await start(tester, reply: api(me('kn')), language: language);
      await choose(tester, const Key('login.language'), 'hi');
      await signIn(tester);
      expect(saves(adapter).single.data, {'preferredLanguage': 'hi'});
      expect(language.value, 'hi');
    });

    testWidgets('a language chosen on Profile is saved, used from then on, and kept through a change of role', (
      tester,
    ) async {
      final language = AppLanguage(initial: 'en', offered: offered);
      final adapter = await start(
        tester,
        tokens: tokens,
        reply: api(
          me(
            'hi',
            contexts: [
              _owner('s1', name: 'North Trust'),
              _owner('s2', name: 'South Trust'),
            ],
          ),
        ),
        push: const _FakePush('tok-1', Stream.empty()),
        language: language,
      );
      await tester.tap(find.text('North Trust'));
      await tester.pumpAndSettle();
      await openProfileTab(tester);
      await choose(tester, const Key('profile.language'), 'kn');

      expect(saves(adapter).single.data, {'preferredLanguage': 'kn'});
      expect(registeredIn(adapter), 'kn');

      await tester.ensureVisible(find.byKey(const Key('profile.switchRole')));
      await tester.tap(find.byKey(const Key('profile.switchRole')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('South Trust'));
      await tester.pumpAndSettle();
      expect(language.value, 'kn');
      expect(adapter.requests.last.headers['Accept-Language'], 'kn');
    });
  });

  group('notifications', () {
    const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');
    Future<FakeReply> Function(String path) ownerIn(String language) =>
        (path) async => switch (path) {
          'society/access-blocks' => okReply([]),
          'notifications' => okReply([], meta: {'limit': 20, 'nextCursor': null, 'hasMore': false}),
          'me/push-device' => okReply(null),
          _ => okReply({
            'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': language},
            'contexts': [_owner('s1')],
          }),
        };
    final owner = ownerIn('en');

    testWidgets('the bell shows the unread count, opens the inbox and reads the count again on the way back', (
      tester,
    ) async {
      final adapter = await start(tester, tokens: tokens, reply: owner);
      expect(find.bySemanticsLabel('Notifications, 2 unread'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home.bell')));
      await tester.pumpAndSettle();
      // An Owner has all four tabs.
      expect(find.text('All teachers'), findsOneWidget);
      expect(find.text('Nothing here yet'), findsOneWidget);
      expect(adapter.requests.where((request) => request.uri.path == '/v1/notifications').single.uri.queryParameters, {
        'tab': '1',
      });

      await tester.tap(find.byType(BackButton).evaluate().isEmpty ? find.byTooltip('Back') : find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(adapter.paths.where((path) => path == '/v1/notifications/unread-count'), hasLength(2));
    });

    testWidgets('a notice about an event opens the event', (tester) async {
      final adapter = await start(
        tester,
        tokens: tokens,
        reply: (path) async => switch (path) {
          'notifications' => okReply(
            [
              inboxItemJson(target: {'type': 3, 'id': 'e1'}),
            ],
            meta: {'limit': 20, 'nextCursor': null, 'hasMore': false},
          ),
          'notifications/n1/read' => okReply(inboxItemJson(isRead: true)),
          'events/e1' => okReply(eventJson()),
          _ => await owner(path),
        },
      );
      await tester.tap(find.byKey(const Key('home.bell')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('inbox.item.n1')));
      await tester.pumpAndSettle();
      expect(adapter.paths, containsAll(['/v1/notifications/n1/read', '/v1/events/e1']));
      expect(find.text('Annual Day'), findsOneWidget);
    });

    testWidgets('signing in registers the phone’s push token, and a new token is registered again', (tester) async {
      final refreshes = StreamController<String>();
      addTearDown(refreshes.close);
      final adapter = await start(
        tester,
        tokens: tokens,
        reply: ownerIn('kn'),
        push: _FakePush('tok-1', refreshes.stream),
        language: AppLanguage(initial: 'en', offered: const {'en': 'English', 'kn': 'ಕನ್ನಡ'}),
      );
      Iterable<Object?> registered() => adapter.requests
          .where((request) => request.uri.path == '/v1/me/push-device')
          .map((request) => bodyOf(request)['fcmToken']);
      // The language is the person's, which the app took on at sign-in.
      expect(
        adapter.requests.lastWhere((request) => request.uri.path == '/v1/me/push-device').data,
        containsPair('language', 'kn'),
      );
      expect(registered(), everyElement('tok-1'));

      final before = registered().length;
      refreshes.add('tok-2');
      await tester.pumpAndSettle();
      expect(registered(), hasLength(before + 1));
    });

    testWidgets('a new token while signed out is not registered: there is no one to register it for', (tester) async {
      final refreshes = StreamController<String>();
      addTearDown(refreshes.close);
      final adapter = await start(
        tester,
        reply: (_) async => throw StateError('no call expected'),
        push: _FakePush('tok-1', refreshes.stream),
      );
      refreshes.add('tok-2');
      await tester.pumpAndSettle();
      expect(adapter.paths, isNot(contains('/v1/me/push-device')));
    });

    testWidgets('tapping an alert while the app is open opens the inbox above the home', (tester) async {
      final taps = StreamController<String>();
      addTearDown(taps.close);
      await start(
        tester,
        tokens: tokens,
        reply: owner,
        push: _FakePush('tok-1', const Stream.empty(), screenTaps: taps.stream),
      );
      expect(find.text('Nothing here yet'), findsNothing);

      taps.add('inbox');
      await tester.pumpAndSettle();
      expect(find.text('Nothing here yet'), findsOneWidget);

      await tester.tap(find.byType(BackButton).evaluate().isEmpty ? find.byTooltip('Back') : find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.bell')), findsOneWidget);
    });

    testWidgets('an alert that started the app opens the inbox once the person is signed in', (tester) async {
      await start(
        tester,
        tokens: tokens,
        reply: owner,
        push: const _FakePush('tok-1', Stream.empty(), launch: 'inbox'),
      );
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('an alert that started the app while signed out waits for the sign-in, then opens the inbox once', (
      tester,
    ) async {
      await start(
        tester,
        reply: (path) async => switch (path) {
          'auth/otp' => okReply({'resendAfterSeconds': 60, 'expiresInSeconds': 600}),
          'auth/otp/verify' => okReply({
            'accessToken': 'a',
            'accessTokenExpiresAt': '2026-10-23T04:25:00.000Z',
            'refreshToken': 'r',
            'session': {'id': 'x1', 'activeContext': null},
            'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
            'contexts': [_owner('s1')],
          }),
          _ => await owner(path),
        },
        push: const _FakePush('tok-1', Stream.empty(), launch: 'inbox'),
      );
      // Signed out: the alert opens nothing yet.
      expect(find.text('Welcome back'), findsOneWidget);
      expect(find.text('Nothing here yet'), findsNothing);

      await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
      await tester.tap(find.byKey(const Key('login.sendCode')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.code')), '482017');
      await tester.pumpAndSettle();
      expect(find.text('Nothing here yet'), findsOneWidget);

      // Back to the home: the alert is spent, and the inbox does not open again on the next sign-in state.
      await tester.tap(find.byType(BackButton).evaluate().isEmpty ? find.byTooltip('Back') : find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.bell')), findsOneWidget);
      await logOutFromProfile(tester);
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('login.email')), 'asha.rao@example.com');
      await tester.tap(find.byKey(const Key('login.sendCode')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('login.code')), '482017');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.bell')), findsOneWidget);
      expect(find.text('Nothing here yet'), findsNothing);
    });

    testWidgets(
      'an alert that started the app waits for the role to be chosen, and a later role change keeps it spent',
      (
        tester,
      ) async {
        await start(
          tester,
          tokens: tokens,
          reply: (path) async => switch (path) {
            'auth/context' => okReply({'accessToken': 'a2', 'activeContext': _owner('s2')}),
            'society/access-blocks' => okReply([]),
            'notifications' => okReply([], meta: {'limit': 20, 'nextCursor': null, 'hasMore': false}),
            'me/push-device' => okReply(null),
            _ => okReply({
              'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
              'contexts': [_owner('s1', name: 'North Trust'), _owner('s2', name: 'South Trust')],
            }),
          },
          push: const _FakePush('tok-1', Stream.empty(), launch: 'inbox'),
        );
        expect(find.text('Choose a role'), findsOneWidget);
        expect(find.text('Nothing here yet'), findsNothing);

        await tester.tap(find.text('South Trust'));
        await tester.pumpAndSettle();
        expect(find.text('Nothing here yet'), findsOneWidget);

        await tester.tap(find.byType(BackButton).evaluate().isEmpty ? find.byTooltip('Back') : find.byType(BackButton));
        await tester.pumpAndSettle();
        await openProfileTab(tester);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile.switchRole')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('South Trust'));
        await tester.pumpAndSettle();
        expect(find.text('Nothing here yet'), findsNothing);
      },
    );

    testWidgets('an alert tapped while the role chooser is showing waits for the role, and is not lost', (
      tester,
    ) async {
      final taps = StreamController<String>();
      addTearDown(taps.close);
      await start(
        tester,
        tokens: tokens,
        reply: (path) async => switch (path) {
          'auth/context' => okReply({'accessToken': 'a2', 'activeContext': _owner('s2')}),
          'society/access-blocks' => okReply([]),
          'notifications' => okReply([], meta: {'limit': 20, 'nextCursor': null, 'hasMore': false}),
          'me/push-device' => okReply(null),
          _ => okReply({
            'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
            'contexts': [_owner('s1', name: 'North Trust'), _owner('s2', name: 'South Trust')],
          }),
        },
        push: _FakePush('tok-1', const Stream.empty(), screenTaps: taps.stream),
      );
      expect(find.text('Choose a role'), findsOneWidget);

      taps.add('inbox');
      await tester.pumpAndSettle();
      expect(find.text('Nothing here yet'), findsNothing);

      await tester.tap(find.text('South Trust'));
      await tester.pumpAndSettle();
      expect(find.text('Nothing here yet'), findsOneWidget);
    });

    testWidgets('an alert that names a screen the app does not know opens nothing', (tester) async {
      final taps = StreamController<String>();
      addTearDown(taps.close);
      await start(
        tester,
        tokens: tokens,
        reply: owner,
        push: _FakePush('tok-1', const Stream.empty(), screenTaps: taps.stream),
      );
      taps.add('somewhere-new');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.bell')), findsOneWidget);
      expect(find.text('Nothing here yet'), findsNothing);
    });

    testWidgets('with no push token from the phone, nothing is registered', (tester) async {
      final adapter = await start(tester, tokens: tokens, reply: owner);
      expect(adapter.paths, isNot(contains('/v1/me/push-device')));
    });
  });

  testWidgets('a 426 shows the update screen', (tester) async {
    await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (_) async => errorReply(
        426,
        'APP_UPDATE_REQUIRED',
        extra: {
          'data': {'storeUrl': 'https://downloads.example/bravynix-erp.apk', 'minimumVersion': '9.0.0'},
        },
      ),
    );
    expect(find.text('Update required'), findsOneWidget);
    expect(find.text('Update'), findsOneWidget);
  });

  testWidgets('logging out returns to sign-in', (tester) async {
    await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      reply: (path) async => path == 'auth/logout' || path == 'society/access-blocks'
          ? okReply(path == 'auth/logout' ? null : [])
          : okReply({
              'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
              'contexts': [_owner('s1')],
            }),
    );
    await logOutFromProfile(tester);
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('the addresses of pictures are forgotten on signing out, as the next person may open others', (
    tester,
  ) async {
    final photos = FakePhotoLinks();
    await start(
      tester,
      tokens: const AuthTokens(accessToken: 'a', refreshToken: 'r'),
      photoLinks: photos,
      reply: (path) async => path == 'auth/logout' || path == 'society/access-blocks'
          ? okReply(path == 'auth/logout' ? null : [])
          : okReply({
              'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
              'contexts': [_owner('s1')],
            }),
    );
    final signedIn = photos.cleared;
    await logOutFromProfile(tester);
    await tester.pumpAndSettle();
    expect(photos.cleared, signedIn + 1);
  });

  group('role chooser', () {
    const tokens = AuthTokens(accessToken: 'a', refreshToken: 'r');

    Map<String, Object?> me(List<Object?> contexts) => {
      'person': {'id': 'p1', 'email': 'asha.rao@example.com', 'firstName': 'Asha', 'preferredLanguage': 'en'},
      'contexts': contexts,
    };

    testWidgets('two roles: choose one, AUTH-06 is called, and home opens as that role', (tester) async {
      final adapter = await start(
        tester,
        tokens: tokens,
        reply: (path) async => switch (path) {
          'auth/context' => okReply({'accessToken': 'a2', 'activeContext': _owner('s2')}),
          'society/access-blocks' => okReply([]),
          _ => okReply(me([_owner('s1', name: 'North Trust'), _owner('s2', name: 'South Trust')])),
        },
      );
      expect(find.text('Choose a role'), findsOneWidget);
      expect(find.text('North Trust'), findsOneWidget);
      expect(find.byKey(const Key('home.greeting')), findsNothing);

      await tester.tap(find.text('South Trust'));
      await tester.pumpAndSettle();

      final call = adapter.requests.singleWhere((request) => request.uri.path == '/v1/auth/context');
      expect(call.data, {'roleCode': 2, 'societyId': 's2'});
      expect(find.byKey(const Key('home.greeting')), findsOneWidget);

      await openProfileTab(tester);
      await tester.pumpAndSettle();
      expect(find.text('Society Owner'), findsOneWidget);
      expect(find.text('South Trust'), findsOneWidget);
      expect(find.byKey(const Key('profile.switchRole')), findsOneWidget);
    });

    testWidgets('a role that is gone is explained, and the list stays', (tester) async {
      await start(
        tester,
        tokens: tokens,
        reply: (path) async => path == 'auth/context'
            ? errorReply(403, 'CONTEXT_NOT_AVAILABLE')
            : okReply(me([_owner('s1', name: 'North Trust'), _owner('s2', name: 'South Trust')])),
      );
      await tester.tap(find.text('North Trust'));
      await tester.pumpAndSettle();
      expect(find.text('You no longer have that role. Choose another one or sign in again.'), findsOneWidget);
      expect(find.text('South Trust'), findsOneWidget);
    });

    testWidgets('an account with no role says so and can log out', (tester) async {
      await start(
        tester,
        tokens: tokens,
        reply: (path) async => path == 'auth/logout' ? okReply(null) : okReply(me([])),
      );
      expect(find.text('No role available'), findsOneWidget);
      await tester.tap(find.text('Log out'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    });
  });
}
