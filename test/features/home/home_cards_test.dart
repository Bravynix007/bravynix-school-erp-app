import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/app_tag.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/count_up.dart';
import 'package:bravynix_school_erp/core/widgets/day_bars.dart';
import 'package:bravynix_school_erp/core/widgets/glass_bar.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/sparkline.dart';
import 'package:bravynix_school_erp/core/widgets/split_bar.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/domain/home_repository.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_page.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_quick_access.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_bell_button.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/home.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/network_images.dart';
import '../../helpers/pump_app.dart';

class _MockSessionBloc extends MockBloc<SessionEvent, SessionState> implements SessionBloc;

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

const _admin = AuthContext(role: RoleCode.institutionAdmin, societyId: 's1', societyName: 'Sunrise Education Trust');
const _teacher = AuthContext(
  role: RoleCode.teacherStaff,
  societyId: 's1',
  societyName: 'Sunrise Education Trust',
  homeInstitutionId: 'i1',
);
const _diya = LinkedChild(
  studentId: 's1',
  firstName: 'Diya',
  institutionName: 'Green Valley School',
  className: '7th',
  sectionName: 'A',
  isBlocked: false,
);
const _parent = AuthContext(role: RoleCode.studentParent, children: [_diya]);

/// 10:00 in IST on 13 December 2026.
DateTime _morning() => DateTime.utc(2026, 12, 13, 4, 30);

void main() {
  late MockHomeRepository home;
  late MockFileOpening files;

  setUpAll(() {
    registerFallbackValue(const InstitutionHome('i1'));
    registerFallbackValue(Uri());
  });

  setUp(() {
    home = MockHomeRepository();
    files = MockFileOpening();
    final notifications = MockNotificationsRepository();
    when(notifications.unreadCount).thenAnswer((_) async => 0);
    final institutions = MockInstitutionsRepository();
    when(institutions.institutions).thenAnswer((_) async => [summary()]);
    getIt
      ..registerSingleton<NotificationsRepository>(notifications)
      ..registerSingleton<HomeRepository>(home)
      ..registerSingleton<InstitutionsRepository>(institutions)
      ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore())
      ..registerSingleton<FileOpening>(files);
  });
  tearDown(getIt.reset);

  /// The home of [active] with every screen it opens drawn as "opened <path>".
  Future<void> pumpHome(
    WidgetTester tester,
    AuthContext active, {
    ActiveChildState child = const ActiveChildNone(),
    double textScale = 1,
    Size size = const Size(400, 4000),
    DateTime Function() clock = _morning,
  }) async {
    tester.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final session = _MockSessionBloc();
    when(() => session.state).thenReturn(
      SessionAuthenticated(AuthSession(person: testPerson, contexts: [active], activeContext: active)),
    );
    final childBloc = _MockActiveChildBloc();
    when(() => childBloc.state).thenReturn(child);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => HomePage(clock: clock),
        ),
        for (final path in [
          AppRoutes.admissions,
          AppRoutes.enquiryPattern,
          AppRoutes.events,
          AppRoutes.eventPattern,
          AppRoutes.attendance,
          AppRoutes.attendanceCalendar,
          AppRoutes.timetable,
          AppRoutes.diary,
          AppRoutes.childResults,
          AppRoutes.students,
          AppRoutes.staff,
        ])
          GoRoute(
            path: path,
            builder: (_, state) => Scaffold(appBar: AppBar(), body: Text('opened ${state.uri.path}')),
          ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      noPhotos(
        MultiBlocProvider(
          providers: [
            BlocProvider<SessionBloc>.value(value: session),
            BlocProvider<ActiveChildBloc>.value(value: childBloc),
          ],
          child: MaterialApp.router(
            theme: AppTheme.light(),
            routerConfig: router,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
              child: child!,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  void homeAnswers(HomeOverview overview) => when(() => home.overview(any())).thenAnswer((_) async => overview);

  group('an Institution Admin', () {
    setUp(() => homeAnswers(adminHome));

    testWidgets('reads the cards of the Institution chosen, and greets by the hour with the role and the date', (
      tester,
    ) async {
      await pumpHome(tester, _admin);
      verify(() => home.overview(const InstitutionHome('i1'))).called(1);
      expect(find.text('Good morning · Sun, 13 Dec'), findsOneWidget);
      expect(find.text('Asha'), findsOneWidget);
      expect(find.text('Institution Admin'), findsOneWidget);
    });

    testWidgets('shows the school logo the cards carry on the greeting, and none at the largest text', (tester) async {
      await pumpHome(tester, _admin);
      final logo = tester.widget<LogoAvatar>(find.byKey(const Key('home.logo')));
      expect(logo.image, isA<NetworkImage>().having((image) => image.url, 'url', homeLogoUrl));
      expect(
        find.descendant(of: find.byKey(const Key('home.greeting')), matching: find.byType(LogoAvatar)),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox());
      await pumpHome(tester, _admin, textScale: 2);
      expect(find.byKey(const Key('home.logo')), findsNothing);
    });

    testWidgets('greets in the afternoon and in the evening', (tester) async {
      for (final (hour, words) in [(9, 'Good afternoon'), (13, 'Good evening')]) {
        await tester.pumpWidget(const SizedBox());
        await pumpHome(tester, _admin, clock: () => DateTime.utc(2026, 12, 13, hour));
        expect(find.text('$words · Sun, 13 Dec'), findsOneWidget);
      }
    });

    testWidgets('shows the three tiles, the students one as the hero, and each opens its screen', (tester) async {
      await pumpHome(tester, _admin);
      expect(find.text('412'), findsOneWidget);
      expect(find.text('38'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.byKey(const Key('home.tile.events')), findsNothing);
      for (final (key, path) in [
        ('home.tile.students', AppRoutes.students),
        ('home.tile.staff', AppRoutes.staff),
        ('home.tile.pending', AppRoutes.admissions),
      ]) {
        await tester.tap(find.byKey(Key(key)));
        await tester.pumpAndSettle();
        expect(find.text('opened $path'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
      }
    });

    testWidgets('count every figure of the tiles up when they first show, and end on the figure', (tester) async {
      await pumpHome(tester, _admin);
      for (final (key, figure) in [
        ('home.tile.students', '412'),
        ('home.tile.staff', '38'),
        ('home.tile.pending', '9'),
        ('home.fees.collected', '₹12,45,000'),
        ('home.fees.dues', '₹3,20,500'),
      ]) {
        final counting = find.descendant(of: find.byKey(Key(key)), matching: find.byType(CountUp));
        expect(counting, findsOneWidget, reason: '$key counts up');
        expect(tester.widget<CountUp>(counting).text, figure);
      }
    });

    group('the fees tiles', () {
      HomeOverview withFees(HomeFeesSnapshot? fees) =>
          HomeOverview(tiles: adminHome.tiles, upcomingEvents: const [], feesSnapshot: fees);

      testWidgets('show what was collected, how far along that is, and what is still owed', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, _admin);
        expect(find.text('₹12,45,000'), findsOneWidget);
        expect(find.text('Fees collected'), findsOneWidget);
        expect(find.text('of ₹18,30,000'), findsOneWidget);
        expect(find.text('68%'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('68% collected')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Fees collected, 68% of ₹18,30,000')), findsOneWidget);
        expect(find.text('₹3,20,500'), findsOneWidget, reason: 'the paise are left out, not rounded');
        expect(find.text('Dues pending'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('draw the dues in red, in words as well, and the collected tile in the accent', (tester) async {
        await pumpHome(tester, _admin);
        expect(tester.widget<Text>(find.text('₹3,20,500')).style!.color, AppColors.error);
        expect(tester.widget<Text>(find.text('₹12,45,000')).style!.color, Colors.white);
        final bar = tester.widget<AppProgressBar>(find.byType(AppProgressBar));
        expect(bar.value, closeTo(0.68, 0.0001));
      });

      testWidgets('stand side by side at the usual size, as tall as each other', (tester) async {
        await pumpHome(tester, _admin);
        final collected = tester.getRect(find.byKey(const Key('home.fees.collected')));
        final dues = tester.getRect(find.byKey(const Key('home.fees.dues')));
        expect(collected.right, lessThan(dues.left));
        expect(collected.height, dues.height);
      });

      for (final (collected, pending, percent, shown) in [
        ('996.00', '4.00', 99.6, '99%'),
        ('4.00', '996.00', 0.4, '1%'),
        ('1000.00', '0.00', 100.0, '100%'),
        ('0.00', '1000.00', 0.0, '0%'),
      ]) {
        testWidgets('say $shown for $percent% collected with $pending pending, never all or none paid by rounding', (
          tester,
        ) async {
          final handle = tester.ensureSemantics();
          homeAnswers(
            withFees(
              HomeFeesSnapshot(total: '1000.00', collected: collected, pending: pending, collectedPercent: percent),
            ),
          );
          await pumpHome(tester, _admin);
          expect(find.text(shown), findsOneWidget);
          expect(find.bySemanticsLabel(RegExp('$shown collected')), findsOneWidget);
          expect(find.bySemanticsLabel(RegExp('Fees collected, $shown of')), findsOneWidget);
          handle.dispose();
        });
      }

      testWidgets('have no bar and no badge while nothing is billed, and still say the amounts', (tester) async {
        homeAnswers(withFees(const HomeFeesSnapshot(total: '0.00', collected: '0.00', pending: '0.00')));
        await pumpHome(tester, _admin);
        expect(find.byType(AppProgressBar), findsNothing);
        expect(find.textContaining('%'), findsNothing);
        expect(find.text('₹0'), findsNWidgets(2));
      });

      testWidgets('are left out when the Institution has no current year', (tester) async {
        homeAnswers(withFees(null));
        await pumpHome(tester, _admin);
        expect(find.byKey(const Key('home.fees.collected')), findsNothing);
        expect(find.byKey(const Key('home.fees.dues')), findsNothing);
      });

      testWidgets('stack at a large text size with every word readable', (tester) async {
        await pumpHome(tester, _admin, textScale: 2, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byKey(const Key('home.fees.dues'))).top,
          greaterThanOrEqualTo(tester.getRect(find.byKey(const Key('home.fees.collected'))).bottom),
        );
        expect(
          clippedParagraphs(tester, unbreakable: 320 - 4 * 16).where((c) => !c.contains('Sri Vidya High School')),
          isEmpty,
        );
      });

      testWidgets('keep their amounts whole at the smallest phone width', (tester) async {
        await pumpHome(tester, _admin, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        final text = tester.widget<Text>(find.text('₹12,45,000'));
        expect(text.maxLines, 1);
        final box = tester.getRect(find.text('₹12,45,000'));
        expect(box.width, lessThanOrEqualTo(tester.getRect(find.byKey(const Key('home.fees.collected'))).width - 32));
      });
    });

    group('the attendance card', () {
      HomeOverview withWeek(HomeWeekAttendance? week) =>
          HomeOverview(tiles: adminHome.tiles, upcomingEvents: const [], weekAttendance: week);
      List<HomeAttendanceDay> days(List<double?> percentages) => [
        for (final (i, percentage) in percentages.indexed)
          HomeAttendanceDay(date: DateTime(2026, 12, 7 + i), percentage: percentage),
      ];

      testWidgets('shows the week as a headline, how it stands against last week, and a bar a day', (tester) async {
        await pumpHome(tester, _admin);
        expect(find.text('Attendance this week'), findsOneWidget);
        expect(find.byKey(const Key('home.attendance.week')), findsOneWidget);
        expect(tester.widget<Text>(find.byKey(const Key('home.attendance.week'))).data, '93%');
        expect(find.text('▲ 2 points vs last week'), findsOneWidget);
        expect(find.byType(DayBars), findsOneWidget);
        expect(tester.widget<DayBars>(find.byType(DayBars)).bars, hasLength(7));
      });

      testWidgets('names each day by its weekday, and says a day without a register has none', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, _admin);
        final bars = tester.widget<DayBars>(find.byType(DayBars)).bars;
        expect(bars.first.label, 'M');
        expect(bars.first.reading, 'Mon · 93%');
        expect(bars[1].reading, 'Tue · 96%', reason: '95.5 rounds up');
        expect(bars.last.reading, 'Sun · no register');
        expect(bars.last.fraction, isNull);
        expect(find.bySemanticsLabel('Monday, 93% present'), findsOneWidget);
        expect(find.bySemanticsLabel('Sunday, no register'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('says a fall with a down arrow, and the same week in words', (tester) async {
        homeAnswers(
          withWeek(HomeWeekAttendance(days: days(const [90, 90]), weekPercentage: 88.4, previousWeekPercentage: 92)),
        );
        await pumpHome(tester, _admin);
        expect(find.text('▼ 4 points vs last week'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        homeAnswers(
          withWeek(HomeWeekAttendance(days: days(const [90, 90]), weekPercentage: 91, previousWeekPercentage: 90)),
        );
        await pumpHome(tester, _admin);
        expect(find.text('▲ 1 point vs last week'), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        homeAnswers(
          withWeek(HomeWeekAttendance(days: days(const [90, 90]), weekPercentage: 90.2, previousWeekPercentage: 90)),
        );
        await pumpHome(tester, _admin);
        expect(find.text('Same as last week'), findsOneWidget);
      });

      testWidgets('says no register was taken for a week with none, and the card still stands', (tester) async {
        homeAnswers(withWeek(HomeWeekAttendance(days: days(const [null, null, null, null, null, null, null]))));
        await pumpHome(tester, _admin);
        expect(find.text('No register was taken this week.'), findsOneWidget);
        expect(find.byKey(const Key('home.attendance.week')), findsNothing);
        expect(find.textContaining('vs last week'), findsNothing);
        expect(find.byType(DayBars), findsOneWidget);
      });

      testWidgets('shows no change when last week had no register', (tester) async {
        homeAnswers(withWeek(HomeWeekAttendance(days: days(const [90, 92]), weekPercentage: 91)));
        await pumpHome(tester, _admin);
        expect(find.byKey(const Key('home.attendance.week')), findsOneWidget);
        expect(find.textContaining('vs last week'), findsNothing);
        expect(find.text('Same as last week'), findsNothing);
      });

      testWidgets('is left out when the card could not be read', (tester) async {
        homeAnswers(withWeek(null));
        await pumpHome(tester, _admin);
        expect(find.byKey(const Key('home.attendance')), findsNothing);
      });

      testWidgets('puts the bars under the words at a large text size, with every word readable', (tester) async {
        await pumpHome(tester, _admin, textScale: 2, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byType(DayBars)).top,
          greaterThan(tester.getRect(find.byKey(const Key('home.attendance.week'))).bottom),
        );
        expect(
          clippedParagraphs(tester, unbreakable: 320 - 4 * 16).where((c) => !c.contains('Sri Vidya High School')),
          isEmpty,
        );
      });

      for (final width in [320.0, 360.0, 412.0]) {
        testWidgets('gives every bar a touch target of at least 24 px at $width px wide', (tester) async {
          await pumpHome(tester, _admin, size: Size(width, 4000));
          final targets = find.descendant(of: find.byType(DayBars), matching: find.byType(GestureDetector));
          expect(targets, findsNWidgets(7));
          for (final target in targets.evaluate()) {
            final rect = tester.getRect(find.byWidget(target.widget));
            expect(rect.width, greaterThanOrEqualTo(DayBars.minBarWidth));
            expect(rect.height, greaterThanOrEqualTo(DayBars.minBarWidth));
          }
        });
      }

      for (final scale in [1.5, 2.0]) {
        testWidgets('puts the bars under the words at $scale x text even where the width has room for both', (
          tester,
        ) async {
          // At 412 px and the usual size they sit side by side, as the next test shows.
          await pumpHome(tester, _admin, size: const Size(412, 4000), textScale: scale);
          expect(
            tester.getRect(find.byType(DayBars)).top,
            greaterThan(tester.getRect(find.byKey(const Key('home.attendance.week'))).bottom),
          );
        });
      }

      testWidgets('stacks the bars under the words where side by side each bar would be under 24 px', (tester) async {
        await pumpHome(tester, _admin, size: const Size(360, 4000));
        expect(
          tester.getRect(find.byType(DayBars)).top,
          greaterThan(tester.getRect(find.byKey(const Key('home.attendance.week'))).bottom),
        );
      });

      testWidgets('speaks the change in points, not the arrow and a percent', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, _admin);
        expect(find.bySemanticsLabel(RegExp('Up 2 points from last week')), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('▲')), findsNothing);

        await tester.pumpWidget(const SizedBox());
        homeAnswers(
          withWeek(HomeWeekAttendance(days: days(const [90, 90]), weekPercentage: 91.4, previousWeekPercentage: 92)),
        );
        await pumpHome(tester, _admin);
        expect(find.bySemanticsLabel(RegExp('Down 1 point from last week')), findsOneWidget);
        handle.dispose();
      });

      testWidgets('puts them side by side at the usual size', (tester) async {
        await pumpHome(tester, _admin);
        expect(
          tester.getRect(find.byType(DayBars)).left,
          greaterThan(tester.getRect(find.byKey(const Key('home.attendance.week'))).right),
        );
      });
    });

    group('the chart cards', () {
      HomeOverview withCharts({HomeStudentTrend? trend, HomeAdmissionsSplit? split}) =>
          HomeOverview(tiles: adminHome.tiles, upcomingEvents: const [], studentTrend: trend, admissionsSplit: split);

      testWidgets("show this week's change, the eight weeks as a line, and where the enquiries stand", (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, _admin);
        expect(find.text('▲ 8'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('8 more students than a week ago')), findsOneWidget);
        expect(find.text('Last 8 weeks 380 → 412'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Students over the last 8 weeks, 380 to 412')), findsOneWidget);
        expect(find.byType(Sparkline), findsOneWidget);
        expect(find.text('5 new · 4 visited · 3 due'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('5 new enquiries, 4 visited, 3 follow-ups due')), findsOneWidget);
        handle.dispose();
      });

      testWidgets('cut the open enquiries into new, visited and the rest, and say the follow-ups due in words only', (
        tester,
      ) async {
        // 12 are open; 5 are new and 4 visited, so 3 are the rest; 2 are due, and those are among the new ones.
        homeAnswers(
          const HomeOverview(
            tiles: HomeTiles(totalStudents: 412, teachersAndStaff: 38, pendingAdmissions: 12),
            upcomingEvents: [],
            admissionsSplit: HomeAdmissionsSplit(newEnquiries: 5, visited: 4, followUpsDue: 2),
          ),
        );
        await pumpHome(tester, _admin);
        final bar = tester.widget<SplitBar>(find.byType(SplitBar));
        expect([for (final segment in bar.segments) segment.value], [5, 4, 3]);
        expect(bar.segments.map((segment) => segment.color).toSet(), hasLength(3));
        expect(find.text('5 new · 4 visited · 2 due'), findsOneWidget);
      });

      testWidgets('never draw a share below nothing when the counts were read a moment apart', (tester) async {
        homeAnswers(
          const HomeOverview(
            tiles: HomeTiles(totalStudents: 412, teachersAndStaff: 38, pendingAdmissions: 6),
            upcomingEvents: [],
            admissionsSplit: HomeAdmissionsSplit(newEnquiries: 5, visited: 4, followUpsDue: 3),
          ),
        );
        await pumpHome(tester, _admin);
        expect(tester.takeException(), isNull);
        expect(find.byType(SplitBar), findsOneWidget);
      });

      testWidgets('say a fall with a down arrow, and nothing for a week that did not change', (tester) async {
        final handle = tester.ensureSemantics();
        homeAnswers(withCharts(trend: const HomeStudentTrend([420, 415, 412])));
        await pumpHome(tester, _admin);
        expect(find.text('▼ 3'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('3 fewer students than a week ago')), findsOneWidget);

        await tester.pumpWidget(const SizedBox());
        homeAnswers(withCharts(trend: const HomeStudentTrend([412, 412])));
        await pumpHome(tester, _admin);
        expect(find.textContaining('▲'), findsNothing);
        expect(find.textContaining('▼'), findsNothing);
        expect(find.byType(Sparkline), findsOneWidget);
        handle.dispose();
      });

      testWidgets('are left out when they could not be read, and the tiles still show', (tester) async {
        homeAnswers(withCharts());
        await pumpHome(tester, _admin);
        expect(find.byType(Sparkline), findsNothing);
        expect(find.byType(SplitBar), findsNothing);
        expect(find.textContaining('Last 8 weeks'), findsNothing);
        expect(find.text('412'), findsOneWidget);
        expect(find.text('9'), findsOneWidget);
      });

      testWidgets('keep every word readable at a large text scale', (tester) async {
        await pumpHome(tester, _admin, textScale: 2, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        expect(find.byType(Sparkline), findsOneWidget);
        // Not the school's name in the bar, which is one line on purpose.
        expect(
          clippedParagraphs(tester, unbreakable: 320 - 4 * 16).where((c) => !c.contains('Sri Vidya High School')),
          isEmpty,
        );
      });
    });

    testWidgets('lists the follow-ups that are due and the latest enquiries, and opens one', (tester) async {
      await pumpHome(tester, _admin);
      expect(find.text('Action Required'), findsOneWidget);
      expect(find.text('Follow up 12-12-2026'), findsOneWidget);
      expect(find.text('Recent Admissions'), findsOneWidget);
      expect(find.text('Bala Menon'), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('home.enquiry.q1')));
      await tester.pumpAndSettle();
      expect(find.text('opened /admissions/enquiry/q1'), findsOneWidget);
    });

    testWidgets('View all opens the enquiries, and See all the events', (tester) async {
      await pumpHome(tester, _admin);
      await tester.tap(find.text('View all'));
      await tester.pumpAndSettle();
      expect(find.text('opened ${AppRoutes.admissions}'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.text('See all'));
      await tester.pumpAndSettle();
      expect(find.text('opened ${AppRoutes.events}'), findsOneWidget);
    });

    testWidgets('says so when nothing is due and nothing has come in', (tester) async {
      homeAnswers(
        HomeOverview(
          tiles: adminHome.tiles,
          actionRequired: const [],
          recentAdmissions: const [],
          upcomingEvents: const [],
        ),
      );
      await pumpHome(tester, _admin);
      expect(find.text('No follow-ups are due.'), findsOneWidget);
      expect(find.text('No enquiries yet.'), findsOneWidget);
      expect(find.text('No events are coming up.'), findsOneWidget);
    });

    testWidgets('shows no follow-up date for an enquiry that is Admitted or ended, though the server keeps it', (
      tester,
    ) async {
      homeAnswers(
        const HomeOverview(
          recentAdmissions: [
            HomeEnquiry(
              id: 'q3',
              enquiryNo: 'ENQ/2026-27/0003',
              studentName: 'Chitra Nair',
              className: 'Class 2',
              status: EnquiryStatus.admitted,
              followUpDate: '2026-12-20',
            ),
          ],
        ),
      );
      await pumpHome(tester, _admin);
      expect(find.text('Chitra Nair'), findsOneWidget);
      expect(find.textContaining('Follow up'), findsNothing);
    });

    testWidgets('shows the upcoming events', (tester) async {
      await pumpHome(tester, _admin);
      expect(find.text('Annual Day'), findsOneWidget);
    });

    testWidgets('reads the cards again when the person comes back from a screen they opened', (tester) async {
      await pumpHome(tester, _admin);
      await tester.tap(find.byKey(const ValueKey('home.enquiry.q1')));
      await tester.pumpAndSettle();
      verify(() => home.overview(any())).called(1);
      await tester.pageBack();
      await tester.pumpAndSettle();
      verify(() => home.overview(any())).called(1);
    });

    testWidgets('reads the cards again when the page is pulled down', (tester) async {
      await pumpHome(tester, _admin, size: const Size(400, 800));
      clearInteractions(home);
      await tester.drag(find.byType(ListView).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      verify(() => home.overview(any())).called(1);
    });

    group('the top bar', () {
      Finder frost() => find.ancestor(of: find.byType(GlassBlur), matching: find.byType(AnimatedOpacity));

      testWidgets(
        'is clear over the greeting, with the bell only, and frosts with the name once the greeting scrolls away',
        (
          tester,
        ) async {
          homeAnswers(teacherHome);
          await pumpHome(tester, _teacher, size: const Size(400, 500));
          expect(find.byType(AppBar), findsNothing);
          expect(find.byType(NotificationBellButton), findsOneWidget);
          expect(find.byKey(const Key('home.collapsedName')), findsNothing);
          expect(tester.widget<AnimatedOpacity>(frost()).opacity, 0);

          await tester.drag(find.byType(ListView).first, const Offset(0, -300));
          await tester.pumpAndSettle();
          expect(tester.widget<AnimatedOpacity>(frost()).opacity, 1);
          expect(tester.widget<Text>(find.byKey(const Key('home.collapsedName'))).data, 'Asha');
          expect(tester.getSemantics(find.byKey(const Key('home.collapsedName'))).flagsCollection.isHeader, isTrue);
          expect(find.byType(NotificationBellButton), findsOneWidget);

          await tester.drag(find.byType(ListView).first, const Offset(0, 600));
          await tester.pumpAndSettle();
          expect(tester.widget<AnimatedOpacity>(frost()).opacity, 0);
          expect(find.byKey(const Key('home.collapsedName')), findsNothing);
        },
      );

      testWidgets('carries the Institution switcher for an Owner, in place of the name, clear and frosted', (
        tester,
      ) async {
        await pumpHome(tester, _admin, size: const Size(400, 500));
        final chip = find.descendant(of: find.byType(GlassBar), matching: find.text('Sri Vidya High School'));
        expect(find.byIcon(Icons.expand_more), findsNothing, reason: 'one Institution: nothing to switch to');
        expect(chip, findsOneWidget);
        expect(
          find.descendant(of: find.byType(GlassBar), matching: find.byKey(const Key('institutionScope.switcher'))),
          findsOneWidget,
          reason: 'the pill, not the plain heading a one-Institution screen shows in its page',
        );
        await tester.drag(find.byType(ListView).first, const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedOpacity>(frost()).opacity, 1);
        expect(chip, findsOneWidget);
        expect(find.byKey(const Key('home.collapsedName')), findsNothing);
      });

      testWidgets('frosts only after the page has scrolled more than 40 px', (tester) async {
        await pumpHome(tester, _admin, size: const Size(400, 500));
        final position = tester.state<ScrollableState>(find.byType(Scrollable).first).position..jumpTo(40);
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedOpacity>(frost()).opacity, 0);
        position.jumpTo(41);
        await tester.pumpAndSettle();
        expect(tester.widget<AnimatedOpacity>(frost()).opacity, 1);
      });

      testWidgets('keeps a long school name on one line, so the greeting starts below the bar at any text size', (
        tester,
      ) async {
        when(getIt<InstitutionsRepository>().institutions).thenAnswer(
          (_) async => [
            summary(name: 'Green Valley International Residential School'),
            summary(id: 'i2', code: 'LVS', name: 'Lake View School'),
          ],
        );
        for (final scale in [1.0, 2.0, 3.0, 4.0]) {
          await tester.pumpWidget(const SizedBox());
          await pumpHome(tester, _admin, textScale: scale, size: const Size(320, 4000));
          expect(tester.takeException(), isNull);
          final bar = tester.getRect(find.byType(GlassBar));
          final greeting = tester.getRect(find.byKey(const Key('home.greeting')));
          if (scale == 4) expect(bar.height, greaterThan(AppTopBar.height), reason: 'a bar that grew is measured');
          expect(greeting.top, greaterThanOrEqualTo(bar.bottom), reason: 'at ${scale}x');
          expect(
            tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).edgeOffset,
            bar.bottom,
            reason: 'the spinner too, at ${scale}x',
          );
        }
      });

      testWidgets('stays clear when the banners are swiped sideways, which is not the page scrolling', (tester) async {
        homeAnswers(
          HomeOverview(
            tiles: adminHome.tiles,
            banners: const [
              HomeBanner(id: 'b1', title: 'One', imageUrl: 'https://cdn.example.com/b1.png'),
              HomeBanner(id: 'b2', title: 'Two', imageUrl: 'https://cdn.example.com/b2.png'),
            ],
            upcomingEvents: const [],
          ),
        );
        await withNetworkImages(() async {
          await pumpHome(tester, _admin, size: const Size(400, 900));
          final banners = tester.state<ScrollableState>(
            find.descendant(of: find.byKey(const Key('home.banners')), matching: find.byType(Scrollable)),
          );
          await tester.drag(find.byKey(const Key('home.banners')), const Offset(-300, 0));
          await tester.pumpAndSettle();
          expect(banners.position.pixels, greaterThan(40), reason: 'the second banner is showing');
          expect(tester.widget<AnimatedOpacity>(frost()).opacity, 0);
        });
      });

      testWidgets('has the pull-down spinner come out below the bar, not from under it', (tester) async {
        await pumpHome(tester, _admin, size: const Size(400, 500));
        expect(tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).edgeOffset, AppTopBar.height);
      });

      testWidgets('clears the list under it, so the greeting starts below the bar', (tester) async {
        await pumpHome(tester, _admin);
        final greeting = tester.getTopLeft(find.byKey(const Key('home.greeting'))).dy;
        expect(greeting, greaterThanOrEqualTo(AppTopBar.height));
      });
    });

    testWidgets('keeps the pull-down spinner until the new cards are in', (tester) async {
      await pumpHome(tester, _admin, size: const Size(400, 800));
      final refreshed = Completer<HomeOverview>();
      when(() => home.overview(any())).thenAnswer((_) => refreshed.future);
      await tester.drag(find.byType(ListView).first, const Offset(0, 600));
      for (var i = 0; i < 30; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.byType(RefreshProgressIndicator), findsOneWidget);
      refreshed.complete(adminHome);
      await tester.pumpAndSettle();
      expect(find.byType(RefreshProgressIndicator), findsNothing);
    });

    testWidgets('greets by the first name the cards carry, not the one the session holds', (tester) async {
      homeAnswers(
        HomeOverview(
          greeting: HomeGreeting(firstName: 'Ananya', date: DateTime(2026, 12, 13)),
          actionRequired: adminHome.actionRequired,
          upcomingEvents: const [],
        ),
      );
      await pumpHome(tester, _admin);
      expect(find.text('Ananya'), findsOneWidget);
      expect(find.text('Asha'), findsNothing);
    });

    testWidgets('a card that could not be read is left out and the page says so, with Try again', (tester) async {
      homeAnswers(
        HomeOverview(
          actionRequired: adminHome.actionRequired,
          upcomingEvents: const [],
          failedCards: const {'tiles'},
        ),
      );
      await pumpHome(tester, _admin);
      expect(find.text('Some of this page could not be loaded.'), findsOneWidget);
      expect(find.byKey(const Key('home.tile.students')), findsNothing);
      expect(find.text('Asha Rao'), findsOneWidget);
      clearInteractions(home);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      verify(() => home.overview(any())).called(1);
    });

    testWidgets('when the cards cannot be read, says why and still offers Quick Access', (tester) async {
      when(() => home.overview(any())).thenThrow(const ApiFailure.network());
      await pumpHome(tester, _admin);
      expect(find.byKey(const Key('home.failed')), findsOneWidget);
      expect(find.byKey(const Key('home.quick.admissions')), findsOneWidget);
      when(() => home.overview(any())).thenAnswer((_) async => adminHome);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.failed')), findsNothing);
      expect(find.text('412'), findsOneWidget);
    });

    testWidgets('keeps the old cards and says so when a refresh fails', (tester) async {
      await pumpHome(tester, _admin, size: const Size(400, 800));
      when(() => home.overview(any())).thenThrow(const ApiFailure.network());
      await tester.drag(find.byType(ListView).first, const Offset(0, 600));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('home.refreshFailed')), findsOneWidget);
      expect(find.text('412'), findsOneWidget);
    });

    testWidgets('an Admin whose Institutions could not be read still has Quick Access, and can try again', (
      tester,
    ) async {
      final institutions = getIt<InstitutionsRepository>();
      when(institutions.institutions).thenThrow(const ApiFailure.network());
      await pumpHome(tester, _admin);
      expect(find.byKey(const Key('home.institutionsFailed')), findsOneWidget);
      expect(find.byKey(const Key('home.quick.admissions')), findsOneWidget);
      verifyNever(() => home.overview(any()));
      when(institutions.institutions).thenAnswer((_) async => [summary()]);
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      verify(() => home.overview(const InstitutionHome('i1'))).called(1);
    });

    testWidgets('an Owner with two Institutions switches, and the cards are read for the one chosen', (tester) async {
      when(getIt<InstitutionsRepository>().institutions).thenAnswer(
        (_) async => [summary(), summary(id: 'i2', code: 'LVS', name: 'Lake View School')],
      );
      await pumpHome(tester, _admin);
      expect(
        find.descendant(of: find.byType(GlassBar), matching: find.byKey(const Key('institutionScope.switcher'))),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.expand_more), findsOneWidget);
      await tester.tap(find.byKey(const Key('institutionScope.switcher')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('institutionScope.option.i2')));
      await tester.pumpAndSettle();
      verify(() => home.overview(const InstitutionHome('i2'))).called(1);
      // The bell sits above the Institution, so a switch does not make it read the unread count again.
      verify(() => getIt<NotificationsRepository>().unreadCount()).called(1);
      expect(find.byType(NotificationBellButton), findsOneWidget);
    });

    testWidgets('an Admin whose Society has no Institution yet has Quick Access and no cards to read', (tester) async {
      when(getIt<InstitutionsRepository>().institutions).thenAnswer((_) async => []);
      await pumpHome(tester, _admin);
      verifyNever(() => home.overview(any()));
      expect(find.byKey(const Key('home.quick.admissions')), findsOneWidget);
    });

    testWidgets('keeps the places of the school switcher and the cards while the schools are read', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final read = Completer<List<InstitutionSummary>>();
      when(getIt<InstitutionsRepository>().institutions).thenAnswer((_) => read.future);
      await pumpHome(tester, _admin);
      final switcher = find.byWidgetPredicate((widget) => widget is SkeletonBox && widget.width == 180);
      expect(switcher, findsOneWidget);
      // Three cards under it, each as wide as the page's content, spoken of once.
      expect(find.byType(SkeletonBox), findsNWidgets(4));
      final content = tester.getSize(find.byType(HomeQuickAccess)).width;
      final cards = find.byWidgetPredicate((widget) => widget is SkeletonBox && widget.width == null);
      expect(cards, findsNWidgets(3));
      for (var card = 0; card < 3; card++) {
        expect(tester.getSize(cards.at(card)).width, content);
      }
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);

      read.complete([summary()]);
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(find.text('412'), findsOneWidget);
    });

    testWidgets('shows the ads carousel, and a tap on a banner opens its link', (tester) async {
      when(() => files.open(any())).thenAnswer((_) async => true);
      await withNetworkImages(() async {
        await pumpHome(tester, _admin);
        expect(find.byKey(const Key('home.banners')), findsOneWidget);
        await tester.tap(find.byKey(const ValueKey('home.banner.b1')));
        await tester.pumpAndSettle();
      });
      verify(() => files.open(Uri.parse('https://example.com/admissions'))).called(1);
    });

    testWidgets('says so when a banner link cannot be opened', (tester) async {
      when(() => files.open(any())).thenAnswer((_) async => false);
      await withNetworkImages(() async {
        await pumpHome(tester, _admin);
        await tester.tap(find.byKey(const ValueKey('home.banner.b1')));
        await tester.pumpAndSettle();
      });
      expect(find.text('Could not open the link.'), findsOneWidget);
    });

    testWidgets('draws no carousel when there is no banner', (tester) async {
      homeAnswers(HomeOverview(tiles: adminHome.tiles, banners: const [], upcomingEvents: const []));
      await pumpHome(tester, _admin);
      expect(find.byKey(const Key('home.banners')), findsNothing);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pumpHome(tester, _admin, textScale: 2, size: const Size(320, 4000));
      expect(tester.takeException(), isNull);
      // The school's name in the bar is kept to one line on purpose, so the bar keeps its height (the sheet has it whole).
      final clipped = clippedParagraphs(
        tester,
        unbreakable: 320 - 4 * 16,
      ).where((c) => !c.contains('Sri Vidya High School'));
      expect(clipped, isEmpty);
    });
  });

  group('a teacher', () {
    setUp(() => homeAnswers(teacherHome));

    testWidgets('shows no logo on the greeting when the school has none, as before logos', (tester) async {
      await pumpHome(tester, _teacher);
      expect(find.byKey(const Key('home.greeting')), findsOneWidget);
      expect(find.byKey(const Key('home.logo')), findsNothing);
    });

    testWidgets("reads the cards of their home Institution and shows today's timetable", (tester) async {
      await pumpHome(tester, _teacher);
      verify(() => home.overview(const InstitutionHome('i1'))).called(1);
      expect(find.text("Today's timetable"), findsOneWidget);
      expect(
        find.descendant(of: find.byKey(const Key('home.timetable')), matching: find.text('Mathematics')),
        findsOneWidget,
      );
      // At 10:00 IST the period of 09:45 to 10:30 is on now and the lunch after it is next.
      expect(find.descendant(of: find.byKey(const Key('home.lesson.2')), matching: find.text('Now')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('home.lesson.3')), matching: find.text('Next')), findsOneWidget);
      expect(find.text('Lunch'), findsOneWidget);
      expect(find.text('30 min'), findsOneWidget);
      // No school-side cards.
      expect(find.byKey(const Key('home.tile.students')), findsNothing);
    });

    group('the tiles', () {
      testWidgets('count their figures up when they first show', (tester) async {
        await pumpHome(tester, _teacher);
        for (final key in ['home.tile.periods', 'home.tile.diaryDue']) {
          expect(
            find.descendant(of: find.byKey(Key(key)), matching: find.byType(CountUp)),
            findsOneWidget,
            reason: '$key counts up',
          );
        }
      });

      testWidgets('count the periods today without the breaks, and the diary entries due', (tester) async {
        await pumpHome(tester, _teacher);
        expect(
          find.descendant(of: find.byKey(const Key('home.tile.periods')), matching: find.text('1')),
          findsOneWidget,
        );
        expect(find.text('Periods today'), findsOneWidget);
        expect(
          find.descendant(of: find.byKey(const Key('home.tile.diaryDue')), matching: find.text('2')),
          findsOneWidget,
        );
        expect(find.text('Diary entries due'), findsOneWidget);
      });

      testWidgets('open the timetable and the diary', (tester) async {
        await pumpHome(tester, _teacher);
        await tester.tap(find.byKey(const Key('home.tile.periods')));
        await tester.pumpAndSettle();
        expect(find.text('opened ${AppRoutes.timetable}'), findsOneWidget);
        await tester.pageBack();
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('home.tile.diaryDue')));
        await tester.pumpAndSettle();
        expect(find.text('opened ${AppRoutes.diary}'), findsOneWidget);
      });

      testWidgets('say none due, and leave out a number that could not be read', (tester) async {
        homeAnswers(
          HomeOverview(
            greeting: teacherHome.greeting,
            upcomingEvents: const [],
            todayTimetable: teacherHome.todayTimetable,
            diaryDue: 0,
          ),
        );
        await pumpHome(tester, _teacher);
        expect(
          find.descendant(of: find.byKey(const Key('home.tile.diaryDue')), matching: find.text('0')),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox());
        homeAnswers(HomeOverview(greeting: teacherHome.greeting, upcomingEvents: const [], diaryDue: 3));
        await pumpHome(tester, _teacher);
        expect(find.byKey(const Key('home.tile.periods')), findsNothing);
        expect(find.byKey(const Key('home.tile.diaryDue')), findsOneWidget);
      });

      testWidgets('sit side by side and keep every word readable at a large text size', (tester) async {
        await pumpHome(tester, _teacher);
        expect(
          tester.getRect(find.byKey(const Key('home.tile.periods'))).right,
          lessThan(tester.getRect(find.byKey(const Key('home.tile.diaryDue'))).left),
        );
        await tester.pumpWidget(const SizedBox());
        await pumpHome(tester, _teacher, textScale: 2, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16, ellipsisOk: true), isEmpty);
      });

      testWidgets('are not on a parent’s or an Admin’s home', (tester) async {
        await pumpHome(tester, _admin);
        expect(find.byKey(const Key('home.tile.periods')), findsNothing);
        expect(find.byKey(const Key('home.tile.diaryDue')), findsNothing);
      });
    });

    testWidgets('names the section a class teacher leads in a second pill under the name', (tester) async {
      await pumpHome(tester, _teacher);
      expect(find.text('Teacher'), findsOneWidget);
      expect(find.text('Class teacher · 7th A'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      homeAnswers(HomeOverview(greeting: teacherHome.greeting, upcomingEvents: const [], todayTimetable: const []));
      await pumpHome(tester, _teacher);
      expect(find.text('Teacher'), findsOneWidget);
      expect(find.textContaining('Class teacher'), findsNothing, reason: 'a teacher who leads no section');
    });

    testWidgets('does not name the role before the home is read', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      final read = Completer<HomeOverview>();
      when(() => home.overview(any())).thenAnswer((_) => read.future);
      await pumpHome(tester, _teacher);
      expect(find.text('Teacher'), findsNothing);

      read.complete(teacherHome);
      await tester.pumpAndSettle();
      expect(find.text('Teacher'), findsOneWidget);
    });

    testWidgets('names the role in the language of the app', (tester) async {
      tester.platformDispatcher.localesTestValue = const [Locale('kn')];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await pumpHome(tester, _teacher);
      expect(find.text(lookupAppLocalizations(const Locale('kn')).roleTeacher), findsOneWidget);
      expect(find.text('Teacher'), findsNothing);
    });

    testWidgets('Full week opens the timetable', (tester) async {
      await pumpHome(tester, _teacher);
      await tester.tap(find.text('Full week'));
      await tester.pumpAndSettle();
      expect(find.text('opened ${AppRoutes.timetable}'), findsOneWidget);
    });

    group('the class card', () {
      HomeOverview withClass({
        int roster = 34,
        int present = 31,
        bool submitted = false,
        bool canMark = true,
        bool holiday = false,
      }) => HomeOverview(
        classAttendance: HomeClassAttendance(
          sectionId: 'sec1',
          sectionName: 'A',
          className: '7th',
          isHoliday: holiday,
          holidayTitle: holiday ? 'Christmas' : null,
          rosterCount: roster,
          presentCount: present,
          isSubmitted: submitted,
          canMark: canMark,
        ),
      );

      testWidgets('shows the section and the roll, and Mark opens the register', (tester) async {
        homeAnswers(withClass());
        await pumpHome(tester, _teacher);
        expect(find.text('My class'), findsOneWidget);
        expect(find.text('7TH A · 34 STUDENTS'), findsOneWidget);
        expect(find.text('Attendance today'), findsOneWidget);
        expect(find.text('Not submitted'), findsOneWidget);
        await tester.tap(find.byKey(const Key('home.mark')));
        await tester.pumpAndSettle();
        expect(find.text('opened ${AppRoutes.attendance}'), findsOneWidget);
      });

      testWidgets('counts nothing before the register is in: no figure, no bar, no absent count', (tester) async {
        // The roll gives every student 1 Present until the register is submitted, so those numbers mean nothing.
        homeAnswers(withClass(present: 34));
        await pumpHome(tester, _teacher);
        expect(find.text('Register not taken yet'), findsOneWidget);
        expect(find.byKey(const Key('home.class.figure')), findsNothing);
        expect(find.byKey(const Key('home.class.bar')), findsNothing);
        expect(find.textContaining('present'), findsNothing);
        expect(find.textContaining('absent'), findsNothing);
        expect(find.byKey(const Key('home.mark')), findsOneWidget);
      });

      testWidgets('once the register is in, shows how many are present out of the roll', (tester) async {
        homeAnswers(withClass(submitted: true));
        await pumpHome(tester, _teacher);
        expect(tester.widget<Text>(find.byKey(const Key('home.class.figure'))).textSpan?.toPlainText(), '31/34');
        expect(find.text('present today'), findsOneWidget);
        expect(find.text('31 present · 3 not present'), findsOneWidget);
        expect(find.text('Register not taken yet'), findsNothing);
      });

      testWidgets('cuts the bar into those present and the rest, in that order', (tester) async {
        homeAnswers(withClass(submitted: true));
        await pumpHome(tester, _teacher);
        final bar = tester.widget<SplitBar>(find.byKey(const Key('home.class.bar')));
        expect([for (final segment in bar.segments) segment.value], [31, 3]);
        expect(bar.segments.first.color, isNot(bar.segments.last.color));
      });

      testWidgets(
        'says present today, and Submitted, once the register is in, with no button when it cannot be marked',
        (
          tester,
        ) async {
          homeAnswers(withClass(present: 37, roster: 40, submitted: true, canMark: false));
          await pumpHome(tester, _teacher);
          expect(find.byKey(const Key('home.mark')), findsNothing);
          expect(find.text('Submitted'), findsOneWidget);
          expect(find.text('present today'), findsOneWidget);
        },
      );

      testWidgets('speaks the count in one phrase', (tester) async {
        final handle = tester.ensureSemantics();
        homeAnswers(withClass(submitted: true));
        await pumpHome(tester, _teacher);
        expect(find.bySemanticsLabel('31 of 34 present today'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('names the holiday instead of a count on a holiday, with no chip and no bar', (tester) async {
        homeAnswers(withClass(holiday: true, canMark: false));
        await pumpHome(tester, _teacher);
        expect(find.text('Holiday: Christmas'), findsOneWidget);
        expect(find.textContaining('present'), findsNothing);
        expect(find.byKey(const Key('home.class.bar')), findsNothing);
        expect(find.text('Not submitted'), findsNothing);
      });

      testWidgets('counts a late, half day or leave student as not present, and never a negative count', (
        tester,
      ) async {
        // The card only knows who was marked Present; the others (Late, Half day, Leave, Absent) are the rest.
        homeAnswers(withClass(present: 38, roster: 40, submitted: true));
        await pumpHome(tester, _teacher);
        expect(find.text('38 present · 2 not present'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        homeAnswers(withClass(present: 40, roster: 40, submitted: true));
        await pumpHome(tester, _teacher);
        expect(find.text('40 present · 0 not present'), findsOneWidget);
        await tester.pumpWidget(const SizedBox());
        homeAnswers(withClass(present: 41, roster: 40, submitted: true));
        await pumpHome(tester, _teacher);
        expect(tester.takeException(), isNull);
        expect(find.text('41 present · 0 not present'), findsOneWidget);
      });

      testWidgets('breaks no word of the card, its title or its button, at three times the text size', (tester) async {
        homeAnswers(withClass());
        await pumpHome(tester, _teacher, textScale: 3, size: const Size(320, 6000));
        expect(tester.takeException(), isNull);
        // By their words, not by the widget that keeps them whole: a title turned back into Text is still looked at.
        for (final part in [
          find.text('7TH A · 34 STUDENTS'),
          find.text('Attendance today'),
          find.byKey(const Key('home.mark')),
        ]) {
          expect(clippedParagraphs(tester, within: part), isEmpty);
        }
      });

      testWidgets('keeps every word readable at a large text size on the smallest phone', (tester) async {
        for (final submitted in [false, true]) {
          homeAnswers(withClass(submitted: submitted));
          await pumpHome(tester, _teacher, textScale: 2, size: const Size(320, 4000));
          expect(tester.takeException(), isNull);
          expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
          await tester.pumpWidget(const SizedBox());
        }
        homeAnswers(withClass(submitted: true));
        await pumpHome(tester, _teacher, textScale: 2, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        expect(
          tester.getRect(find.byKey(const Key('home.class.bar'))).top,
          greaterThan(tester.getRect(find.byKey(const Key('home.class.figure'))).bottom),
          reason: 'the bar goes under the figure',
        );
        expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
        await tester.pumpWidget(const SizedBox());
        await pumpHome(tester, _teacher, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
      });
    });

    testWidgets('draws no attendance card for a teacher who leads no section', (tester) async {
      homeAnswers(HomeOverview(todayTimetable: teacherHome.todayTimetable));
      await pumpHome(tester, _teacher);
      expect(find.byKey(const Key('home.attendance')), findsNothing);
      expect(find.byKey(const Key('home.missing')), findsNothing);
    });

    testWidgets('shows the diary entries last written and the results last published', (tester) async {
      await pumpHome(tester, _teacher);
      expect(find.text('Diary entries'), findsOneWidget);
      expect(find.text('Exercise 4.2, questions 1 to 6'), findsOneWidget);
      expect(find.text('Recent exam results'), findsOneWidget);
      expect(find.text('Half yearly'), findsOneWidget);
      expect(find.text('7th A · 38/40 passed'), findsOneWidget);
      expect(find.text('72.5%'), findsOneWidget);
      expect(find.text('class avg'), findsOneWidget);
    });

    group('the diary and results cards', () {
      final second = HomeDiaryEntry(
        id: 'd2',
        day: DateTime(2026, 12, 11),
        subjectName: 'Science',
        description: 'Revise chapter 3 for the quiz',
        sectionName: 'B',
        className: '8th',
      );

      testWidgets(
        'put the entries in one card, a subject tag with who and when, and the words, a tap opens the diary',
        (
          tester,
        ) async {
          homeAnswers(HomeOverview(recentDiaryEntries: [diaryEntry, second]));
          await pumpHome(tester, _teacher);
          final card = find.descendant(of: find.byKey(const Key('home.diary')), matching: find.byType(RowCard));
          expect(card, findsOneWidget);
          expect(find.descendant(of: card, matching: find.byType(AppTag)), findsNWidgets(2));
          expect(find.text('Mathematics'), findsOneWidget);
          expect(find.text('7th A · 12-12-2026 · Meera Iyer'), findsOneWidget);
          expect(find.text('8th B · 11-12-2026'), findsOneWidget);
          expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
          await tester.tap(find.text('Revise chapter 3 for the quiz'));
          await tester.pumpAndSettle();
          expect(find.text('opened ${AppRoutes.diary}'), findsOneWidget);
        },
      );

      testWidgets('cut a long entry short at three lines, with the whole of it said to a screen reader', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        final long = List.filled(60, 'Revise the whole chapter and finish every exercise').join(' ');
        homeAnswers(
          HomeOverview(
            recentDiaryEntries: [
              HomeDiaryEntry(
                id: 'd9',
                day: DateTime(2026, 12, 12),
                subjectName: 'Science',
                description: long,
              ),
            ],
          ),
        );
        await pumpHome(tester, _teacher);
        final words = tester.widget<Text>(find.text(long));
        expect(words.maxLines, 3);
        expect(words.overflow, TextOverflow.ellipsis);
        expect(tester.getSize(find.byKey(const Key('home.diary.d9'))).height, lessThan(200));
        expect(find.bySemanticsLabel(RegExp('Revise the whole chapter')), findsOneWidget);
        handle.dispose();
      });

      testWidgets('draw each result as a bar of those who passed, with the class average beside it', (tester) async {
        homeAnswers(
          const HomeOverview(
            recentResults: [
              HomeResult(
                publicationId: 'p1',
                examName: 'Half yearly',
                sectionName: 'A',
                className: '7th',
                totalStudents: 40,
                passedStudents: 30,
                classAveragePercentage: '64.00',
              ),
              HomeResult(
                publicationId: 'p2',
                examName: 'Unit test',
                sectionName: 'B',
                className: '8th',
                totalStudents: 0,
                passedStudents: 0,
              ),
              HomeResult(
                publicationId: 'p3',
                examName: 'Quarterly',
                sectionName: 'C',
                className: '9th',
                totalStudents: 40,
                passedStudents: 20,
                classAveragePercentage: '72.57',
              ),
            ],
          ),
        );
        await pumpHome(tester, _teacher);
        expect(
          find.descendant(of: find.byKey(const Key('home.results')), matching: find.byType(RowCard)),
          findsOneWidget,
        );
        final bars = tester
            .widgetList<AppProgressBar>(
              find.descendant(of: find.byKey(const Key('home.results')), matching: find.byType(AppProgressBar)),
            )
            .toList();
        expect([for (final bar in bars) bar.value], [0.75, 0.0, 0.5]);
        expect(find.text('64.0%'), findsOneWidget, reason: 'one decimal, as the board shows');
        expect(find.text('72.6%'), findsOneWidget, reason: 'rounded to one decimal, never cut');
        expect(
          find.text('class avg'),
          findsNWidgets(2),
          reason: 'one for each result with an average, none for the one without',
        );
        expect(find.text('8th B · 0/0 passed'), findsOneWidget);
      });

      testWidgets('speak the class average in words, once', (tester) async {
        final handle = tester.ensureSemantics();
        await pumpHome(tester, _teacher);
        expect(find.bySemanticsLabel('Class average: 72.5%'), findsOneWidget);
        handle.dispose();
      });

      testWidgets('put the average under the bar at a large text size, and cut nothing on the smallest phone', (
        tester,
      ) async {
        await pumpHome(tester, _teacher, textScale: 2, size: const Size(320, 4000));
        expect(tester.takeException(), isNull);
        final bar = tester.getRect(
          find.descendant(of: find.byKey(const Key('home.results')), matching: find.byType(AppProgressBar)),
        );
        expect(tester.getRect(find.textContaining('72.5%')).top, greaterThan(bar.bottom));
        expect(find.text('class avg'), findsNothing, reason: 'the words share one line with the figure');
        expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16, ellipsisOk: true), isEmpty);
      });
    });

    testWidgets('says so when there is no period, no entry and no result', (tester) async {
      homeAnswers(
        const HomeOverview(
          todayTimetable: [],
          recentDiaryEntries: [],
          recentResults: [],
        ),
      );
      await pumpHome(tester, _teacher);
      expect(find.text('No periods today.'), findsOneWidget);
      expect(find.text('Nothing written yet.'), findsOneWidget);
      expect(find.text('No results are published yet.'), findsOneWidget);
    });

    testWidgets('a teacher with no home Institution has Quick Access and no cards to read', (tester) async {
      await pumpHome(tester, const AuthContext(role: RoleCode.teacherStaff, societyId: 's1'));
      verifyNever(() => home.overview(any()));
      expect(find.byKey(const Key('home.quick.timetable')), findsOneWidget);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pumpHome(tester, _teacher, textScale: 2, size: const Size(320, 4000));
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16, ellipsisOk: true), isEmpty);
    });
  });

  group('a parent', () {
    setUp(() => homeAnswers(parentHome));

    Future<void> pumpParent(WidgetTester tester, {LinkedChild child = _diya, double textScale = 1, Size? size}) =>
        pumpHome(
          tester,
          _parent,
          child: ActiveChildReady(children: [child], selected: child),
          textScale: textScale,
          size: size ?? const Size(400, 4000),
        );

    testWidgets('reads the cards of the child chosen', (tester) async {
      await pumpParent(tester);
      verify(() => home.overview(const ChildHome('s1'))).called(1);
    });

    testWidgets('keeps the month figure on one line at three times the text size on a small phone', (tester) async {
      await pumpParent(tester, textScale: 3, size: const Size(320, 9000));
      final figure = find.byKey(const Key('home.child.percent'));
      final words = tester.renderObject<RenderParagraph>(find.descendant(of: figure, matching: find.byType(RichText)));
      expect(words.size.width, greaterThanOrEqualTo(words.getMaxIntrinsicWidth(double.infinity)));
      final card = tester.getRect(find.ancestor(of: figure, matching: find.byType(AppCard)));
      expect(tester.getRect(figure).right, lessThanOrEqualTo(card.right - AppSpacing.md));
    });

    testWidgets("shows the child's day in words, the month as a figure and the last days as dots", (tester) async {
      final handle = tester.ensureSemantics();
      await pumpParent(tester);
      expect(find.text('Diya today'), findsOneWidget);
      expect(find.text('Present today'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('home.child.percent'))).textSpan?.toPlainText(), '92.5%');
      expect(find.bySemanticsLabel('92.5% attended this month'), findsOneWidget);
      expect(find.text('This month'), findsOneWidget);
      expect(find.text('Last 3 days marked'), findsOneWidget);
      BoxDecoration dot(String day) =>
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byKey(ValueKey('home.child.day.$day')),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;
      expect(dot('2026-12-11').color, AppColors.present);
      expect(dot('2026-12-13').color, AppColors.holiday);
      // An absence is a ring, not a filled dot, so red and green differ by more than colour.
      expect(dot('2026-12-12').color, isNull);
      expect(dot('2026-12-12').border?.top.color, AppColors.absent);
      final first = tester.getRect(find.byKey(const Key('home.child.day.2026-12-11')));
      expect(first.left, lessThan(tester.getRect(find.byKey(const Key('home.child.day.2026-12-12'))).left));
      expect(first.width, 14, reason: 'a few days are not drawn larger to fill the row');
      expect(find.bySemanticsLabel('Last 3 days marked: 1 Present, 1 Absent, 1 Holiday'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('names in the legend, with how many days, the statuses the strip has and no others', (tester) async {
      homeAnswers(
        const HomeOverview(
          childAttendance: HomeChildAttendance(
            todayStatus: DayStatus.present,
            recentDays: [
              HomeChildDay(day: '2026-12-08', status: DayStatus.present),
              HomeChildDay(day: '2026-12-09', status: DayStatus.present),
              HomeChildDay(day: '2026-12-10', status: DayStatus.absent),
              HomeChildDay(day: '2026-12-11', status: DayStatus.holiday),
              HomeChildDay(day: '2026-12-12', status: DayStatus.holiday),
            ],
          ),
        ),
      );
      await pumpParent(tester);
      final card = find.byKey(const Key('home.attendance'));
      for (final words in ['2 Present', '1 Absent', '2 Holiday']) {
        expect(
          find.descendant(of: card, matching: find.text(words)),
          findsOneWidget,
          reason: words,
        );
      }
      expect(find.descendant(of: card, matching: find.textContaining('Late')), findsNothing);
    });

    testWidgets('keeps all fourteen dots on one row on the smallest phone', (tester) async {
      homeAnswers(
        HomeOverview(
          childAttendance: HomeChildAttendance(
            todayStatus: DayStatus.late,
            monthPercentage: 90,
            recentDays: [
              for (var day = 1; day <= 14; day++)
                HomeChildDay(day: '2026-12-${day.toString().padLeft(2, '0')}', status: DayStatus.values[day % 5]),
            ],
          ),
        ),
      );
      await pumpParent(tester, size: const Size(320, 4000));
      expect(tester.takeException(), isNull);
      final dots = [
        for (var day = 1; day <= 14; day++)
          tester.getRect(find.byKey(ValueKey('home.child.day.2026-12-${day.toString().padLeft(2, '0')}'))),
      ];
      expect({for (final dot in dots) dot.top}.length, 1, reason: 'one row');
      expect(dots.every((dot) => dot.width >= 8), isTrue);
      expect(find.text('Late today'), findsOneWidget);
      expect(find.text('Last 14 days marked'), findsOneWidget);
    });

    testWidgets("the attendance card opens the child's calendar", (tester) async {
      await pumpParent(tester);
      await tester.tap(find.text('Diya today'));
      await tester.pumpAndSettle();
      expect(find.text('opened ${AppRoutes.attendanceCalendar}'), findsOneWidget);
    });

    testWidgets('names a holiday today, and a day not marked yet with no strip and no figure', (tester) async {
      homeAnswers(
        const HomeOverview(
          childAttendance: HomeChildAttendance(todayStatus: DayStatus.holiday, holidayTitle: 'Christmas'),
        ),
      );
      await pumpParent(tester);
      expect(find.text('Holiday today'), findsOneWidget);
      expect(find.text('Christmas'), findsOneWidget);
      expect(find.text('No day is marked this month yet.'), findsOneWidget);
      expect(find.byKey(const Key('home.child.dots')), findsNothing);
      expect(find.textContaining('days marked'), findsNothing);
      await tester.pumpWidget(const SizedBox());
      homeAnswers(const HomeOverview(childAttendance: HomeChildAttendance(todayStatus: DayStatus.notMarked)));
      await pumpParent(tester);
      expect(find.text('Not marked yet'), findsOneWidget);
    });

    testWidgets("shows the child's timetable, marks and diary notes", (tester) async {
      final handle = tester.ensureSemantics();
      await pumpParent(tester);
      expect(find.text('Mathematics'), findsWidgets);
      expect(find.text('Recent marks'), findsOneWidget);
      expect(find.text('412/500'), findsOneWidget);
      expect(find.text('82.4% · Grade A'), findsOneWidget);
      expect(find.bySemanticsLabel('412 / 500 · 82.4%, Grade A'), findsOneWidget, reason: 'the grade is spoken too');
      expect(find.text('Failed'), findsNothing, reason: 'a pass is the usual, and says nothing');
      final bar = tester.widget<AppProgressBar>(
        find.descendant(of: find.byKey(const Key('home.marks')), matching: find.byType(AppProgressBar)),
      );
      expect(bar.value, closeTo(0.824, 0.0001));
      expect(find.text('Diary & homework'), findsOneWidget);
      expect(find.text('By Meera Iyer'), findsOneWidget);
      expect(find.textContaining('12-12-2026'), findsNothing, reason: 'the day is today, and known');
      handle.dispose();
    });

    testWidgets("See all on the marks opens the child's results", (tester) async {
      await pumpParent(tester);
      await tester.ensureVisible(find.byKey(const Key('home.marks')));
      await tester.tap(find.descendant(of: find.byKey(const Key('home.marks')), matching: find.text('See all')));
      await tester.pumpAndSettle();
      expect(find.text('opened ${AppRoutes.childResults}'), findsOneWidget);
    });

    testWidgets('shows a failed result in red words and a day with no marks as nothing marked', (tester) async {
      homeAnswers(
        const HomeOverview(
          childAttendance: HomeChildAttendance(todayStatus: DayStatus.notMarked),
          recentMarks: [
            HomeMarks(examName: 'Unit test', totalObtained: 12.5, totalMax: 50, percentage: 25, isPassed: false),
          ],
        ),
      );
      await pumpParent(tester);
      expect(find.text('Failed'), findsOneWidget);
      expect(find.text('12.5/50'), findsOneWidget);
      expect(find.text('25%'), findsOneWidget);
      expect(
        tester
            .widget<AppProgressBar>(
              find.descendant(of: find.byKey(const Key('home.marks')), matching: find.byType(AppProgressBar)),
            )
            .color,
        AppColors.error,
      );
      expect(find.textContaining('attended this month'), findsNothing);
    });

    testWidgets('reads nothing for a child whose data is blocked, and the tiles stay', (tester) async {
      const blocked = LinkedChild(studentId: 's2', firstName: 'Meera', institutionName: 'Lake View', isBlocked: true);
      await pumpParent(tester, child: blocked);
      verifyNever(() => home.overview(any()));
      expect(find.byKey(const Key('home.quick.fees')), findsOneWidget);
    });

    testWidgets('reads nothing for a child who has left and owes, whose only screen is Fees', (tester) async {
      const left = LinkedChild(
        studentId: 's3',
        firstName: 'Ravi',
        institutionName: 'Lake View',
        isBlocked: false,
        feesOnly: true,
      );
      await pumpParent(tester, child: left);
      verifyNever(() => home.overview(any()));
    });

    testWidgets('says the child could not be found for a 404', (tester) async {
      when(() => home.overview(any())).thenThrow(
        const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'),
      );
      await pumpParent(tester);
      expect(find.text('This child could not be found. Their access may have changed.'), findsOneWidget);
    });

    testWidgets('keeps every word readable at a large text scale', (tester) async {
      await pumpParent(tester, textScale: 2, size: const Size(320, 4000));
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16, ellipsisOk: true), isEmpty);
    });
  });

  // Loads the app's typeface for the rest of this file, so it stays last: the other tests draw in the test font.
  group('in the app typeface', () {
    setUp(() => homeAnswers(adminHome));

    testWidgets('fees tiles stand side by side at 360 px and at 412 px', (tester) async {
      await loadAppFont();
      for (final width in [360.0, 412.0]) {
        await pumpHome(tester, _admin, size: Size(width, 4000));
        final collected = tester.getRect(find.byKey(const Key('home.fees.collected')));
        final dues = tester.getRect(find.byKey(const Key('home.fees.dues')));
        expect(collected.right, lessThan(dues.left), reason: 'at $width px');
        await tester.pumpWidget(const SizedBox());
      }
    });

    testWidgets('a result keeps its average beside the bar at 360 px, with nothing cut', (tester) async {
      await loadAppFont();
      homeAnswers(teacherHome);
      await pumpHome(tester, _teacher, size: const Size(360, 4000));
      final result = tester.getRect(find.byKey(const Key('home.result.pub1')));
      final bar = tester.getRect(
        find.descendant(of: find.byKey(const Key('home.result.pub1')), matching: find.byType(AppProgressBar)),
      );
      expect(tester.getRect(find.text('72.5%')).left, greaterThan(bar.right), reason: 'beside, not under');
      expect(tester.getRect(find.text('72.5%')).right, lessThanOrEqualTo(result.right));
      expect(clippedParagraphs(tester, unbreakable: 360 - 4 * 16), isEmpty);
    });
  });
}
