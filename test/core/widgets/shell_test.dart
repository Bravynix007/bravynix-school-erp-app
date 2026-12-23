import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_fab.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/glass_back_button.dart';
import 'package:bravynix_school_erp/core/widgets/glass_blur.dart';
import 'package:bravynix_school_erp/core/widgets/glass_dock_nav.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/notification_bell.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/contrast.dart';
import '../../helpers/pump_app.dart';

const _items = [
  DockNavItem.icon(icon: Icons.home_outlined, selectedIcon: Icons.home, label: 'Home'),
  DockNavItem.avatar(avatarName: 'Kavya Iyer', label: 'Profile'),
];

const _fiveItems = [
  DockNavItem.icon(icon: Icons.home_outlined, label: 'Home'),
  DockNavItem.icon(icon: Icons.event_available_outlined, selectedIcon: Icons.event_available, label: 'Attendance'),
  DockNavItem.icon(icon: Icons.school_outlined, label: 'Students'),
  DockNavItem.icon(icon: Icons.payments_outlined, label: 'Fees'),
  DockNavItem.avatar(avatarName: 'Kavya Iyer', label: 'Profile'),
];

Future<void> _pumpAccent(WidgetTester tester, AppAccent accent, Widget home) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light(accent: accent),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: home,
  ),
);

void main() {
  group('NotificationBell', () {
    Future<void> pump(WidgetTester tester, int count) => tester.pumpApp(
      Scaffold(
        body: NotificationBell(tooltip: 'Notifications', unreadLabel: '$count unread', count: count, onPressed: () {}),
      ),
    );

    double badgeScale(WidgetTester tester) =>
        tester.widget<ScaleTransition>(find.byKey(const Key('notificationBell.badge'))).scale.value;

    testWidgets('pops its badge when the count goes up: swells to 130% and settles within 240 ms', (tester) async {
      await pump(tester, 3);
      expect(badgeScale(tester), 1, reason: 'not when first drawn');
      await pump(tester, 4);
      await tester.pump(const Duration(milliseconds: 96));
      expect(badgeScale(tester), moreOrLessEquals(1.3, epsilon: 0.01), reason: '40% of the way is the top of the pop');
      await tester.pump(const Duration(milliseconds: 150));
      expect(badgeScale(tester), 1);
    });

    testWidgets('does not pop when the count goes down or stays', (tester) async {
      await pump(tester, 3);
      await pump(tester, 3);
      await tester.pump(const Duration(milliseconds: 96));
      expect(badgeScale(tester), 1);
      await pump(tester, 2);
      await tester.pump(const Duration(milliseconds: 96));
      expect(badgeScale(tester), 1);
    });

    testWidgets('pops when the first unread one comes', (tester) async {
      await pump(tester, 0);
      await pump(tester, 1);
      await tester.pump(const Duration(milliseconds: 96));
      expect(badgeScale(tester), moreOrLessEquals(1.3, epsilon: 0.01));
      await tester.pumpAndSettle();
    });

    testWidgets('does not pop for the first count it is given after "not read yet"', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: NotificationBell(tooltip: 'Notifications', count: null, onPressed: () {}),
        ),
      );
      expect(find.byKey(const Key('notificationBell.badge')), findsNothing);
      await pump(tester, 5);
      await tester.pump(const Duration(milliseconds: 96));
      expect(badgeScale(tester), 1);
    });

    testWidgets('does not pop under Reduce motion', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(reduceMotion: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pump(tester, 3);
      await pump(tester, 4);
      await tester.pump(const Duration(milliseconds: 96));
      expect(badgeScale(tester), 1);
    });

    testWidgets('shows the count, and 9+ above nine, and nothing at zero', (tester) async {
      await pump(tester, 3);
      expect(find.text('3'), findsOneWidget);
      await pump(tester, 9);
      expect(find.text('9'), findsOneWidget);
      await pump(tester, 10);
      expect(find.text('9+'), findsOneWidget);
      await pump(tester, 0);
      expect(find.text('0'), findsNothing);
    });

    testWidgets('speaks its name and the unread count as one button', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, 3);
      // The IconButton carries the name, so the node stays focusable for a screen reader (QA D2).
      expect(
        tester.getSemantics(find.byType(IconButton)),
        isSemantics(
          label: 'Notifications, 3 unread',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      expect(find.bySemanticsLabel('3'), findsNothing, reason: 'the badge is not read on its own');
      await pump(tester, 0);
      expect(
        tester.getSemantics(find.byType(IconButton)),
        isSemantics(
          label: 'Notifications',
          isButton: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('the badge is white on red and the touch target is 48 px', (tester) async {
      await pump(tester, 3);
      expect(contrast(Colors.white, AppColors.error), greaterThanOrEqualTo(4.5));
      final size = tester.getSize(find.byType(IconButton));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    });
  });

  group('AppTopBar', () {
    testWidgets('shows the label, the title and the actions, and is 64 px tall', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              AppTopBar(
                overline: 'Good afternoon',
                title: 'Kavya',
                leading: const SizedBox.square(dimension: 40),
                actions: [NotificationBell(tooltip: 'Notifications', onPressed: () {})],
              ),
            ],
          ),
        ),
      );
      expect(find.text('Good afternoon'), findsOneWidget);
      expect(find.text('Kavya'), findsOneWidget);
      expect(tester.getSize(find.byType(AppTopBar)).height, 64);
    });

    testWidgets('the back variant has a named back button that reports the tap', (tester) async {
      var backs = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [AppTopBar(title: 'Fee receipt', onBack: () => backs += 1, backTooltip: 'Back')],
          ),
        ),
      );
      expect(find.byTooltip('Back'), findsOneWidget);
      expect(
        tester.getSemantics(find.byTooltip('Back')),
        isSemantics(tooltip: 'Back', isButton: true, hasTapAction: true),
      );
      await tester.tap(find.byTooltip('Back'));
      expect(backs, 1);
      expect(tester.getSize(find.byTooltip('Back')).width, greaterThanOrEqualTo(48));
      handle.dispose();
    });

    testWidgets('the back button is an arrow, or a cross for a screen that is closed', (tester) async {
      Future<void> pump({IconData? icon}) => tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              if (icon == null)
                AppTopBar(title: 'Fee receipt', onBack: () {}, backTooltip: 'Back')
              else
                AppTopBar(title: 'Fee receipt', onBack: () {}, backTooltip: 'Close', backIcon: icon),
            ],
          ),
        ),
      );
      await pump();
      expect(find.byIcon(Icons.arrow_back), findsOneWidget);
      await pump(icon: Icons.close);
      expect(find.byIcon(Icons.arrow_back), findsNothing);
      expect(find.widgetWithIcon(IconButton, Icons.close), findsOneWidget);
      expect(find.byTooltip('Close'), findsOneWidget);
    });

    testWidgets('is clear over the page, with the soft glow behind it that reaches down under the page', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(
          body: Column(children: [AppTopBar(title: 'Students')]),
        ),
      );
      final glow = find.descendant(of: find.byType(AppTopBar), matching: find.byType(TopGlow));
      expect(glow, findsOneWidget);
      expect(tester.getSize(glow).height, greaterThan(tester.getSize(find.byType(AppTopBar)).height));
      expect(tester.getTopLeft(glow).dy, tester.getTopLeft(find.byType(AppTopBar)).dy, reason: 'from the very top');
      final bar = tester.widget<Material>(
        find.descendant(of: find.byType(AppTopBar), matching: find.byType(Material)).first,
      );
      expect(bar.type, MaterialType.transparency, reason: 'no white panel over the page');
    });

    testWidgets('the glow is behind the page below it: a card there is drawn over the light, and takes its taps', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              const AppTopBar(title: 'Students'),
              TextButton(onPressed: () => taps += 1, child: const Text('Below the bar')),
            ],
          ),
        ),
      );
      await tester.tap(find.text('Below the bar'));
      expect(taps, 1);
    });

    testWidgets('nothing cuts the glow off at the bottom of the bar: it paints on down under the page', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Column(children: [AppTopBar(title: 'Students')]),
        ),
      );
      final stack = tester.widget<Stack>(
        find.ancestor(of: find.byType(TopGlow), matching: find.byType(Stack)).first,
      );
      expect(stack.clipBehavior, Clip.none);
      final glow = tester.getRect(find.byType(TopGlow));
      final bar = tester.getRect(find.byType(AppTopBar));
      expect(glow.bottom, greaterThan(bar.bottom + 100), reason: 'most of the light is below the bar');
      expect(
        find.ancestor(of: find.byType(TopGlow), matching: find.byType(ClipRect)),
        findsNothing,
      );
    });

    testWidgets('the back button is the glass disc', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [AppTopBar(title: 'Fee receipt', onBack: () {}, backTooltip: 'Back')],
          ),
        ),
      );
      expect(find.descendant(of: find.byType(AppTopBar), matching: find.byType(GlassBackButton)), findsOneWidget);
    });

    testWidgets('the title is a heading', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        const Scaffold(
          body: Column(children: [AppTopBar(title: 'Fee receipt')]),
        ),
      );
      expect(
        tester.getSemantics(find.text('Fee receipt')),
        isSemantics(label: 'Fee receipt', isHeader: true),
      );
      handle.dispose();
    });

    testWidgets('at 300% text a long title wraps and the bar grows instead of cutting it', (tester) async {
      await tester.pumpAppScaled(
        const Scaffold(
          body: Column(
            children: [AppTopBar(overline: 'Good afternoon', title: 'Kavya Iyer-Subramaniam')],
          ),
        ),
        textScale: 3,
      );
      expect(tester.takeException(), isNull);
      final title = tester.renderObject<RenderParagraph>(find.text('Kavya Iyer-Subramaniam'));
      final needed = title.getDryLayout(BoxConstraints(maxWidth: title.size.width)).height;
      expect(title.size.height, greaterThanOrEqualTo(needed - 0.5));
      expect(tester.getSize(find.byType(AppTopBar)).height, greaterThan(64));
    });
  });

  group('GlassDockNav', () {
    Future<void> pump(
      WidgetTester tester, {
      List<DockNavItem> items = _items,
      int current = 0,
      ValueChanged<int>? onSelected,
      DockAction? action,
      AppAccent accent = AppAccent.teal,
    }) => _pumpAccent(
      tester,
      accent,
      Scaffold(
        bottomNavigationBar: GlassDockNav(
          items: items,
          currentIndex: current,
          onSelected: onSelected ?? (_) {},
          action: action,
        ),
      ),
    );

    /// A dock whose chosen tab follows the taps, as the shell's does.
    Future<ValueGetter<int>> pumpFollowing(WidgetTester tester, {DockAction? action}) async {
      var current = 0;
      await _pumpAccent(
        tester,
        AppAccent.teal,
        Scaffold(
          bottomNavigationBar: StatefulBuilder(
            builder: (context, setState) => GlassDockNav(
              items: _items,
              currentIndex: current,
              onSelected: (i) => setState(() => current = i),
              action: action,
            ),
          ),
        ),
      );
      return () => current;
    }

    double scaleOf(WidgetTester tester, Finder mark) => tester
        .widget<Transform>(find.ancestor(of: mark, matching: find.byType(Transform)).first)
        .transform
        // The x scale: the z axis keeps 1, so the largest scale would never show the pop's start.
        .storage[0];

    testWidgets('is a dock of frosted glass with every tab named, the chosen one in the accent', (tester) async {
      await pump(tester);
      final glass = tester.widget<GlassBlur>(find.byType(GlassBlur));
      expect(glass.borderRadius, BorderRadius.circular(AppRadius.card));
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget, reason: 'every tab shows its name, not only the chosen one');
      expect(find.byIcon(Icons.home), findsOneWidget, reason: 'the chosen tab is filled');
      expect(tester.widget<Icon>(find.byIcon(Icons.home)).color, AppAccent.teal.text);
      expect(tester.widget<Text>(find.text('Home')).style?.color, AppAccent.teal.text);
      expect(tester.widget<Text>(find.text('Home')).style?.fontWeight, FontWeight.w700);
      expect(tester.widget<Text>(find.text('Profile')).style?.color, AppColors.inkSecondary);
    });

    testWidgets("the avatar tab shows the person's initial, ringed in the accent only while it is chosen", (
      tester,
    ) async {
      Color ring() =>
          (tester
                      .widget<DecoratedBox>(
                        find.ancestor(of: find.byType(AppAvatar), matching: find.byType(DecoratedBox)).first,
                      )
                      .decoration
                  as BoxDecoration)
              .border!
              .top
              .color;
      await pump(tester);
      expect(find.text('K'), findsOneWidget);
      expect(ring(), Colors.transparent);
      await pump(tester, current: 1);
      expect(ring(), AppAccent.teal.text);
    });

    testWidgets('the initial keeps its size at a large text size, as an icon does (CircleAvatar holds it)', (
      tester,
    ) async {
      Future<double> initialHeight(double scale) async {
        await tester.pumpAppScaled(
          const Scaffold(
            bottomNavigationBar: GlassDockNav(items: _items, currentIndex: 0, onSelected: _ignore),
          ),
          textScale: scale,
        );
        expect(tester.getSize(find.byType(AppAvatar)), const Size.square(32));
        final initial = tester.renderObject<RenderParagraph>(find.text('K'));
        expect(initial.textScaler, TextScaler.noScaling);
        return initial.getMaxIntrinsicHeight(double.infinity);
      }

      final regular = await initialHeight(1);
      expect(await initialHeight(2), regular);
    });

    testWidgets('the dock sits above the home indicator', (tester) async {
      await tester.pumpAppScaled(
        const Scaffold(
          bottomNavigationBar: GlassDockNav(items: _items, currentIndex: 0, onSelected: _ignore),
        ),
        bottomPadding: 34,
      );
      expect(tester.getRect(find.byType(GlassBlur)).bottom, lessThanOrEqualTo(640 - 34 - AppSpacing.sm));
    });

    testWidgets('tapping a tab reports its index, and the dock follows the chosen one', (tester) async {
      final current = await pumpFollowing(tester);
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(current(), 1);
      expect(find.byIcon(Icons.home_outlined), findsOneWidget);
      expect(tester.widget<Text>(find.text('Profile')).style?.color, AppAccent.teal.text);
    });

    testWidgets('the chosen mark pops in with the spring: from 80% past full size, settled by 400 ms', (tester) async {
      await pumpFollowing(tester);
      final home = find.byIcon(Icons.home);
      expect(scaleOf(tester, home), 1, reason: 'not when the dock is first drawn');
      await tester.tap(find.text('Profile'));
      await tester.pump();
      final avatar = find.byType(AppAvatar);
      final left = find.byIcon(Icons.home_outlined);
      final scales = [scaleOf(tester, avatar)];
      final leftScales = [scaleOf(tester, left)];
      for (var ms = 0; ms < 400; ms += 10) {
        await tester.pump(const Duration(milliseconds: 10));
        scales.add(scaleOf(tester, avatar));
        leftScales.add(scaleOf(tester, left));
      }
      expect(scales.first, moreOrLessEquals(0.8, epsilon: 0.01), reason: 'it starts small');
      final largest = scales.reduce((a, b) => a > b ? a : b);
      expect(largest, greaterThan(1), reason: 'it runs past full size');
      expect(largest, lessThan(1.03), reason: 'by a little, not a bounce');
      expect(scales.last, moreOrLessEquals(1, epsilon: 0.002), reason: 'and is there at 400 ms');
      expect(leftScales, everyElement(1.0), reason: 'the tab left does not move, in any frame');
    });

    testWidgets('with reduced motion the chosen mark does not pop', (tester) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(
        disableAnimations: true,
      );
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await pumpFollowing(tester);
      await tester.tap(find.text('Profile'));
      for (var ms = 0; ms < 100; ms += 20) {
        await tester.pump(const Duration(milliseconds: 20));
        expect(scaleOf(tester, find.byType(AppAvatar)), 1);
      }
    });

    testWidgets('each tab is a named, selected-or-not tab in a group, 48 px at least', (tester) async {
      final handle = tester.ensureSemantics();
      await pump(tester, items: _fiveItems, current: 1);
      expect(
        tester.getSemantics(find.text('Attendance')),
        isSemantics(
          label: 'Attendance',
          hint: 'Tab 2 of 5',
          isSelected: true,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
          isFocusable: true,
        ),
      );
      expect(
        tester.getSemantics(find.text('Profile')),
        isSemantics(
          label: 'Profile',
          hint: 'Tab 5 of 5',
          isSelected: false,
          isInMutuallyExclusiveGroup: true,
          hasTapAction: true,
          isFocusable: true,
        ),
        reason: 'the avatar is not read out as a picture of a name',
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    group('with an action', () {
      DockAction chat(VoidCallback onPressed) =>
          DockAction(icon: Icons.auto_awesome, label: 'Chat Buddy', onPressed: onPressed);

      testWidgets('it rises from the middle, between the tabs, and its name lines up with theirs', (tester) async {
        await pump(tester, action: chat(() {}));
        final glass = tester.getRect(find.byType(GlassBlur));
        final button = tester.getRect(find.byIcon(Icons.auto_awesome));
        expect(button.center.dx, moreOrLessEquals(glass.center.dx, epsilon: 1), reason: 'in the middle');
        // The ring of glass light around the button: the widest box around its icon, inside the dock.
        final circle = tester
            .widgetList<DecoratedBox>(
              find.ancestor(of: find.byIcon(Icons.auto_awesome), matching: find.byType(DecoratedBox)),
            )
            .map((box) => tester.getRect(find.byWidget(box)))
            .where((rect) => rect.width < glass.width)
            .reduce((a, b) => a.width > b.width ? a : b);
        expect(circle.size, const Size.square(64));
        expect(circle.top, lessThan(glass.top), reason: 'it rises above the dock');
        expect(circle.top, moreOrLessEquals(glass.top - GlassDockNav.actionRise, epsilon: 0.5));
        expect(circle.bottom, moreOrLessEquals(tester.getRect(find.byIcon(Icons.home)).center.dy + 20, epsilon: 0.5));
        expect(tester.getRect(find.text('Chat Buddy')).top, tester.getRect(find.text('Home')).top);
        expect(tester.getRect(find.text('Profile')).top, tester.getRect(find.text('Home')).top);
      });

      testWidgets('a tap on its rising part, above the glass, presses it', (tester) async {
        var pressed = 0;
        await pump(tester, action: chat(() => pressed++));
        final glass = tester.getRect(find.byType(GlassBlur));
        final button = tester.getRect(find.byIcon(Icons.auto_awesome));
        await tester.tapAt(Offset(button.center.dx, glass.top - 6));
        expect(pressed, 1);
        await tester.tap(find.text('Chat Buddy'));
        expect(pressed, 1, reason: 'its name is a caption, the round button is what is pressed');
      });

      testWidgets('it is a named button, outside the tabs, and the tabs count only themselves', (tester) async {
        final handle = tester.ensureSemantics();
        await pump(tester, action: chat(() {}));
        expect(
          tester.getSemantics(find.byIcon(Icons.auto_awesome)),
          isSemantics(label: 'Chat Buddy', isButton: true, hasTapAction: true, isFocusable: true),
        );
        expect(tester.getSemantics(find.text('Profile')), isSemantics(label: 'Profile', hint: 'Tab 2 of 2'));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        handle.dispose();
      });

      testWidgets('keyboard focus rings it in white on the accent', (tester) async {
        FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
        addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
        await pump(tester, action: chat(() {}));
        Iterable<Color> ringColours() => tester
            .widgetList<DecoratedBox>(find.byType(DecoratedBox))
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .where((d) => d.border is Border && (d.border! as Border).top.width == 2)
            .map((d) => (d.border! as Border).top.color)
            .where((colour) => colour != Colors.transparent);
        final colours = <Color>{};
        for (var i = 0; i < 3; i++) {
          await tester.sendKeyEvent(LogicalKeyboardKey.tab);
          await tester.pump();
          colours.addAll(ringColours());
        }
        expect(colours, containsAll([AppColors.focusRing, Colors.white]));
      });
    });

    testWidgets('lets taps through the fade above it, and pads a list clear of the dock, the action and the fade', (
      tester,
    ) async {
      var tapped = 0;
      late double bottomPadding;
      await _pumpAccent(
        tester,
        AppAccent.teal,
        Scaffold(
          extendBody: true,
          body: Builder(
            builder: (context) {
              bottomPadding = MediaQuery.paddingOf(context).bottom;
              return GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => tapped++);
            },
          ),
          bottomNavigationBar: GlassDockNav(
            items: _items,
            currentIndex: 0,
            onSelected: _ignore,
            action: DockAction(icon: Icons.auto_awesome, label: 'Chat Buddy', onPressed: () {}),
          ),
        ),
      );
      final dock = tester.getRect(find.byType(GlassDockNav));
      final glass = tester.getRect(find.byType(GlassBlur));
      expect(bottomPadding, dock.height);
      expect(dock.top, lessThan(glass.top - GlassDockNav.actionRise - GlassDockNav.fadeHeight + 0.5));
      await tester.tapAt(Offset(glass.left + 4, dock.top + 4));
      // Beside the rising button.
      await tester.tapAt(Offset(glass.left + 4, glass.top - 4));
      expect(tapped, 2);
    });

    for (final accent in AppAccent.values) {
      testWidgets('${accent.label}: the chosen tab and the action are readable', (tester) async {
        await pump(tester, accent: accent);
        expect(contrast(accent.text, AppColors.surface), greaterThanOrEqualTo(4.5), reason: 'chosen name on glass');
        expect(contrast(AppColors.inkSecondary, AppColors.surface), greaterThanOrEqualTo(4.5), reason: 'other tabs');
        expect(contrast(Colors.white, accent.primary), greaterThanOrEqualTo(3), reason: 'icon on the action');
      });
    }

    for (final scale in [1.0, 1.3, 2.0, 3.0]) {
      testWidgets('at ${scale * 100}% text with five tabs and an action on 320 px nothing is cut or breaks a word', (
        tester,
      ) async {
        await tester.pumpAppScaled(
          Scaffold(
            bottomNavigationBar: GlassDockNav(
              items: _fiveItems,
              currentIndex: 1,
              onSelected: _ignore,
              action: DockAction(icon: Icons.auto_awesome, label: 'Chat Buddy', onPressed: () {}),
            ),
          ),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester), isEmpty);
        final glass = tester.getRect(find.byType(GlassBlur));
        for (final icon in [Icons.home_outlined, Icons.school_outlined, Icons.auto_awesome]) {
          final rect = tester.getRect(find.byIcon(icon));
          expect(rect.left, greaterThanOrEqualTo(glass.left));
          expect(rect.right, lessThanOrEqualTo(glass.right));
        }
      });
    }

    testWidgets('when a name cannot fit its column the names go, and each tab is spoken and has a tooltip', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpAppScaled(
        const Scaffold(
          bottomNavigationBar: GlassDockNav(items: _fiveItems, currentIndex: 1, onSelected: _ignore),
        ),
        textScale: 3,
      );
      expect(find.text('Attendance'), findsNothing);
      expect(find.text('Home'), findsNothing, reason: 'all names go together, so the tabs stay level');
      expect(
        tester.getSemantics(find.byIcon(Icons.event_available)),
        isSemantics(label: 'Attendance', hint: 'Tab 2 of 5', isSelected: true),
      );
      expect(find.byTooltip('Attendance'), findsOneWidget, reason: 'long-press shows the name');
      handle.dispose();
    });

    testWidgets('two tabs on a 320 px phone at the default size show their names', (tester) async {
      await tester.pumpAppScaled(
        const Scaffold(
          bottomNavigationBar: GlassDockNav(items: _items, currentIndex: 0, onSelected: _ignore),
        ),
      );
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
    });

    testWidgets('has two to five tabs', (tester) async {
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: GlassDockNav(items: _items.take(1).toList(), currentIndex: 0, onSelected: _ignore),
        ),
      );
      expect(tester.takeException(), isAssertionError);
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: GlassDockNav(
            items: [..._fiveItems, _fiveItems.first],
            currentIndex: 0,
            onSelected: _ignore,
          ),
        ),
      );
      expect(tester.takeException(), isAssertionError);
    });
  });

  group('AppFab', () {
    testWidgets('is an accent pill with an icon and a label, 56 px tall, that reports the tap', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          floatingActionButton: AppFab(icon: Icons.add, label: 'Add student', onPressed: () => taps += 1),
        ),
      );
      expect(find.text('Add student'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      expect(tester.getSize(find.byType(AppFab)).height, 56);
      final fill = tester.widget<Material>(
        find.ancestor(of: find.text('Add student'), matching: find.byType(Material)).first,
      );
      expect(fill.color, AppAccent.teal.primary);
      await tester.tap(find.text('Add student'));
      expect(taps, 1);
    });

    testWidgets('speaks as a button with its label', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          floatingActionButton: AppFab(icon: Icons.add, label: 'Add student', onPressed: () {}),
        ),
      );
      expect(
        tester.getSemantics(find.text('Add student')),
        isSemantics(label: 'Add student', isButton: true, hasTapAction: true, isFocusable: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    for (final accent in AppAccent.values) {
      testWidgets('${accent.label}: white label and ring are readable on the pill', (tester) async {
        await _pumpAccent(
          tester,
          accent,
          Scaffold(
            floatingActionButton: AppFab(icon: Icons.add, label: 'Add', onPressed: () {}),
          ),
        );
        expect(contrast(Colors.white, accent.primary), greaterThanOrEqualTo(4.5));
        final label = tester.widget<Text>(find.text('Add'));
        expect(label.style?.color, Colors.white);
      });
    }

    testWidgets('at 300% text the label no longer fits, so it is the icon alone and the label is its name', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpAppScaled(
        Scaffold(
          floatingActionButton: AppFab(icon: Icons.add, label: 'Add institution', onPressed: () {}),
        ),
        textScale: 3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Add institution'), findsNothing);
      expect(tester.getSize(find.byType(AppFab)), const Size(56, 56));
      expect(
        tester.getSemantics(find.byIcon(Icons.add)),
        isSemantics(label: 'Add institution', isButton: true, hasTapAction: true, isFocusable: true),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('keeps its label while the whole label fits on one line', (tester) async {
      await tester.pumpAppScaled(
        Scaffold(
          floatingActionButton: AppFab(icon: Icons.add, label: 'Add student', onPressed: () {}),
        ),
        textScale: 1.3,
      );
      expect(find.text('Add student'), findsOneWidget);
      expect(tester.getSize(find.byType(AppFab)).width, greaterThan(56));
    });

    for (final scale in [1.0, 3.0]) {
      testWidgets('listClearance counts the home indicator when there is no bottom bar, at ${scale * 100}%', (
        tester,
      ) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpAppScaled(
          Scaffold(
            body: Builder(
              builder: (context) => ListView.builder(
                controller: controller,
                padding: EdgeInsets.only(bottom: AppFab.listClearance(context, 'Add student')),
                itemCount: 12,
                itemBuilder: (_, i) => SizedBox(height: 56, child: Text('Row $i')),
              ),
            ),
            floatingActionButton: AppFab(icon: Icons.add, label: 'Add student', onPressed: () {}),
          ),
          textScale: scale,
          bottomPadding: 34,
        );
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();
        final row = tester.getRect(find.text('Row 11'));
        final fab = tester.getRect(find.byType(AppFab));
        expect(row.bottom, lessThanOrEqualTo(fab.top));
      });
    }

    for (final scale in [1.0, 1.3, 2.0, 3.0]) {
      testWidgets('listClearance lets the last row scroll clear of the button at ${scale * 100}%', (tester) async {
        final controller = ScrollController();
        addTearDown(controller.dispose);
        await tester.pumpAppScaled(
          Builder(
            builder: (context) => Scaffold(
              body: ListView.builder(
                controller: controller,
                padding: EdgeInsets.only(bottom: AppFab.listClearance(context, 'Add student')),
                itemCount: 12,
                itemBuilder: (_, i) => SizedBox(height: 56, child: Text('Row $i')),
              ),
              floatingActionButton: AppFab(icon: Icons.add, label: 'Add student', onPressed: () {}),
            ),
          ),
          textScale: scale,
        );
        controller.jumpTo(controller.position.maxScrollExtent);
        await tester.pump();
        final row = tester.getRect(find.text('Row 11'));
        final fab = tester.getRect(find.byType(AppFab));
        expect(row.bottom, lessThanOrEqualTo(fab.top), reason: 'the last row ends above the button');
      });
    }
  });

  group('StickyBottomActions', () {
    testWidgets('one primary button fills the width and reports the tap', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(primaryLabel: 'Add teacher', onPrimary: () => taps += 1),
        ),
      );
      expect(find.byType(OutlinedButton), findsNothing);
      final button = tester.getRect(find.byType(FilledButton));
      expect(button.height, 52);
      expect(
        button.width,
        tester.getSize(find.byType(StickyBottomActions)).width - 2 * (AppSpacing.screenMargin + AppSpacing.md),
      );
      await tester.tap(find.text('Add teacher'));
      expect(taps, 1);
    });

    testWidgets('puts the icon of the primary button on it', (tester) async {
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(primaryLabel: 'Save', onPrimary: () {}, primaryIcon: Icons.check),
        ),
      );
      expect(find.descendant(of: find.byType(FilledButton), matching: find.byIcon(Icons.check)), findsOneWidget);
    });

    testWidgets('the bar is a glass card inset from the page edges, and the notice above it keeps the page width', (
      tester,
    ) async {
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: 'Save',
            onPrimary: () {},
            notice: const InlineMessage.error('Enter a name'),
          ),
        ),
      );
      final page = tester.view.physicalSize.width / tester.view.devicePixelRatio;
      final card = tester.getRect(find.byType(GlassSurface));
      expect(card.left, AppSpacing.screenMargin);
      expect(card.right, page - AppSpacing.screenMargin);
      final notice = tester.getRect(find.byType(InlineMessage));
      expect(notice.left, AppSpacing.screenMargin);
      expect(notice.right, page - AppSpacing.screenMargin);
      expect(notice.bottom, lessThanOrEqualTo(card.top), reason: 'the notice floats above the card');
    });

    testWidgets('Cancel and primary sit side by side when they fit, Cancel on the left', (tester) async {
      var cancels = 0;
      var saves = 0;
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: 'Save',
            onPrimary: () => saves += 1,
            secondaryLabel: 'Cancel',
            onSecondary: () => cancels += 1,
          ),
        ),
      );
      final cancel = tester.getRect(find.widgetWithText(OutlinedButton, 'Cancel'));
      final save = tester.getRect(find.widgetWithText(FilledButton, 'Save'));
      expect(cancel.top, save.top);
      expect(cancel.right, lessThan(save.left));
      expect(cancel.width, save.width);
      await tester.tap(find.text('Cancel'));
      await tester.tap(find.text('Save'));
      expect((cancels, saves), (1, 1));
    });

    testWidgets('when the labels do not fit side by side they stack with the primary on top', (tester) async {
      await tester.pumpAppScaled(
        StickyBottomActions(
          primaryLabel: 'Confirm and submit',
          onPrimary: () {},
          secondaryLabel: 'Cancel',
          onSecondary: () {},
        ),
        textScale: 2,
      );
      final cancel = tester.getRect(find.widgetWithText(OutlinedButton, 'Cancel'));
      final submit = tester.getRect(find.widgetWithText(FilledButton, 'Confirm and submit'));
      expect(submit.bottom, lessThanOrEqualTo(cancel.top));
      expect(submit.width, cancel.width);
    });

    testWidgets('a notice sits above the buttons, inside the bar', (tester) async {
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: 'Save',
            onPrimary: () {},
            secondaryLabel: 'Cancel',
            onSecondary: () {},
            notice: const InlineMessage.error('That Admission ID is taken.'),
          ),
        ),
      );
      final notice = tester.getRect(find.text('That Admission ID is taken.'));
      final save = tester.getRect(find.widgetWithText(FilledButton, 'Save'));
      expect(notice.bottom, lessThanOrEqualTo(save.top));
      expect(
        find.descendant(of: find.byType(StickyBottomActions), matching: find.byType(InlineMessage)),
        findsOneWidget,
      );
    });

    testWidgets('a notice at 300% text on a 320 px phone scrolls and keeps the buttons on screen', (tester) async {
      await tester.pumpAppScaled(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: 'Save',
            onPrimary: () {},
            secondaryLabel: 'Cancel',
            onSecondary: () {},
            notice: const InlineMessage.error('That Admission ID is taken. Choose another one.'),
          ),
        ),
        textScale: 3,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('That Admission ID is taken. Choose another one.'), findsOneWidget);
      // The message scrolls inside a quarter of the screen, so both buttons stay on it.
      expect(tester.getRect(find.widgetWithText(OutlinedButton, 'Cancel')).bottom, lessThanOrEqualTo(640));
      expect(tester.getRect(find.widgetWithText(FilledButton, 'Save')).top, greaterThan(0));
    });

    testWidgets('a long label in another script is measured, so it stacks instead of overflowing', (tester) async {
      await tester.pumpAppScaled(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: 'उपस्थिति जमा करें और पुष्टि करें',
            onPrimary: () {},
            secondaryLabel: 'रद्द करें',
            onSecondary: () {},
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps clear of the home indicator', (tester) async {
      await tester.pumpAppScaled(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(primaryLabel: 'Save', onPrimary: () {}),
        ),
        bottomPadding: 34,
      );
      final bar = tester.getRect(find.byType(StickyBottomActions));
      final button = tester.getRect(find.byType(FilledButton));
      expect(bar.bottom - button.bottom, greaterThanOrEqualTo(34 + AppSpacing.md));
    });

    testWidgets('a loading primary does nothing on tap and keeps its name', (tester) async {
      var taps = 0;
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: 'Saving',
            primaryLoading: true,
            onPrimary: () => taps += 1,
          ),
        ),
      );
      await tester.tap(find.byType(FilledButton));
      expect(taps, 0);
      expect(
        tester.getSemantics(find.byType(FilledButton)),
        isSemantics(
          label: 'Saving',
          isButton: true,
          hasTapAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    test('needs both secondary parts or neither', () {
      expect(
        () => StickyBottomActions(primaryLabel: 'Save', onPrimary: () {}, secondaryLabel: 'Cancel'),
        throwsAssertionError,
      );
    });
  });

  group('large text on a 320 px phone: nothing is cut or broken mid-word', () {
    for (final scale in [1.0, 1.3, 2.0, 3.0]) {
      testWidgets('at ${scale * 100}%', (tester) async {
        await tester.pumpAppScaled(
          Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: AppTopBar(
                    title: 'Attendance',
                    onBack: () {},
                    backTooltip: 'Back',
                    actions: [NotificationBell(tooltip: 'Notifications', onPressed: () {})],
                  ),
                ),
                SliverToBoxAdapter(
                  child: AppTopBar(
                    leading: const SizedBox.square(dimension: 40),
                    overline: 'Good afternoon',
                    title: 'Kavya',
                    actions: [
                      NotificationBell(tooltip: 'Notifications', unreadLabel: '12 unread', count: 12, onPressed: () {}),
                      const Padding(padding: EdgeInsets.all(8), child: SizedBox.square(dimension: 32)),
                    ],
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 600)),
              ],
            ),
            floatingActionButton: AppFab(icon: Icons.add, label: 'Add student', onPressed: () {}),
            bottomNavigationBar: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                StickyBottomActions(
                  primaryLabel: 'Confirm and submit',
                  onPrimary: () {},
                  secondaryLabel: 'Cancel',
                  onSecondary: () {},
                ),
                const GlassDockNav(items: _fiveItems, currentIndex: 1, onSelected: _ignore),
              ],
            ),
          ),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester), isEmpty);
      });
    }
  });

  // Last in the file: loadAppFont keeps the real font for every test after it.
  group("a parent's dock with the real font", () {
    setUpAll(loadAppFont);

    // Just before the names go: the chosen and the action's names are bold, which is wider than the regular weight.
    for (final (width, scale, chosen) in [(320.0, 2.09, 0), (390.0, 2.695, 1), (390.0, 2.7, 0)]) {
      testWidgets('on $width px at ${scale * 100}% text no bold name breaks mid-word (tab $chosen chosen)', (
        tester,
      ) async {
        await tester.pumpAppScaled(
          Scaffold(
            bottomNavigationBar: GlassDockNav(
              items: _items,
              currentIndex: chosen,
              onSelected: _ignore,
              action: DockAction(icon: Icons.auto_awesome, label: 'Chat Buddy', onPressed: () {}),
            ),
          ),
          textScale: scale,
          size: Size(width, 900),
        );
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester), isEmpty);
      });
    }

    for (final scale in [1.0, 1.3, 2.0, 3.0]) {
      testWidgets("at ${scale * 100}% text a parent's dock on 320 px grows to hold the action's name", (tester) async {
        await tester.pumpAppScaled(
          Scaffold(
            bottomNavigationBar: GlassDockNav(
              items: _items,
              currentIndex: 0,
              onSelected: _ignore,
              action: DockAction(icon: Icons.auto_awesome, label: 'Chat Buddy', onPressed: () {}),
            ),
          ),
          textScale: scale,
        );
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester), isEmpty);
        final name = find.text('Chat Buddy');
        if (scale < 2) expect(name, findsOneWidget, reason: 'the names fit at this size');
        if (name.evaluate().isNotEmpty) {
          expect(tester.getRect(name).bottom, lessThanOrEqualTo(tester.getRect(find.byType(GlassBlur)).bottom));
        }
      });
    }
  });
}

void _ignore(int _) {}
