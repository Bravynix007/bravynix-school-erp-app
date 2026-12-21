import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/icon_blob.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart' show StatusTone;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/contrast.dart';
import '../../helpers/pump_app.dart';

/// Whether some part of [tile] speaks as a button.
bool isButton(WidgetTester tester, Finder tile) => tester
    .widgetList<Semantics>(find.descendant(of: tile, matching: find.byType(Semantics)))
    .any((semantics) => semantics.properties.button ?? false);

void main() {
  group('StatTileRow', () {
    testWidgets('makes a short tile as tall as the tall one beside it', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Padding(
            padding: EdgeInsets.all(16),
            child: StatTileRow(
              tiles: [
                StatTile(key: Key('short'), label: 'Dues', value: '₹3'),
                StatTile(
                  key: Key('tall'),
                  label: 'Collected',
                  value: '₹9',
                  note: 'of ₹12',
                  chart: SizedBox(height: 60),
                ),
              ],
            ),
          ),
        ),
      );
      final short = tester.getSize(find.byKey(const Key('short')));
      final tall = tester.getSize(find.byKey(const Key('tall')));
      expect(short.height, tall.height);
      expect(tall.height, greaterThan(100), reason: 'the tall tile really is taller on its own');
      expect(
        tester.getRect(find.byKey(const Key('short'))).right,
        lessThan(tester.getRect(find.byKey(const Key('tall'))).left),
      );
    });

    testWidgets('draws the icon of a toned tile in the tone, not the accent', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: StatTile(label: 'Dues', value: '₹3', icon: Icons.warning_amber_outlined, tone: StatusTone.error),
        ),
      );
      expect(tester.widget<IconBlob>(find.byType(IconBlob)).foreground, AppColors.error);
    });
  });

  Widget bento({VoidCallback? onHero, VoidCallback? onTop}) => Scaffold(
    body: Padding(
      padding: const EdgeInsets.all(16),
      child: StatBento(
        hero: StatTile.hero(
          key: const Key('hero'),
          label: 'Total students',
          value: '1,240',
          icon: Icons.school_outlined,
          onTap: onHero,
        ),
        top: StatTile(
          key: const Key('top'),
          label: 'Teachers & staff',
          value: '86',
          icon: Icons.badge_outlined,
          onTap: onTop,
        ),
        bottom: const StatTile(key: Key('bottom'), label: 'Pending Admissions', value: '12', icon: Icons.how_to_reg),
      ),
    ),
  );

  group('StatTile', () {
    testWidgets('is a glass card with its icon on a blob, and a hero is filled with the accent instead', (
      tester,
    ) async {
      await tester.pumpApp(bento());
      expect(find.descendant(of: find.byKey(const Key('top')), matching: find.byType(AppCard)), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('hero')), matching: find.byType(AppCard)), findsNothing);
      final fill = tester
          .widgetList<DecoratedBox>(
            find.descendant(of: find.byKey(const Key('hero')), matching: find.byType(DecoratedBox)),
          )
          .map((box) => box.decoration)
          .whereType<BoxDecoration>()
          .firstWhere((decoration) => decoration.gradient != null);
      expect((fill.gradient! as LinearGradient).colors.last, AppTheme.light().colorScheme.primary);
    });

    testWidgets('the hero shows its figure larger than the others, in white', (tester) async {
      await tester.pumpApp(bento());
      final hero = tester.widget<Text>(find.text('1,240'));
      final other = tester.widget<Text>(find.text('86'));
      expect(hero.style!.fontSize, greaterThan(other.style!.fontSize!));
      expect(hero.style!.color, Colors.white);
      expect(hero.style!.fontFeatures, contains(const FontFeature.tabularFigures()));
    });

    for (final accent in AppAccent.values) {
      testWidgets('${accent.label}: white on the whole hero fill reads at 4.5:1', (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(accent: accent),
            home: bento(),
          ),
        );
        final fill = tester
            .widgetList<DecoratedBox>(
              find.descendant(of: find.byKey(const Key('hero')), matching: find.byType(DecoratedBox)),
            )
            .map((box) => box.decoration)
            .whereType<BoxDecoration>()
            .firstWhere((decoration) => decoration.gradient != null);
        for (final colour in (fill.gradient! as LinearGradient).colors) {
          expect(contrast(accent.onPrimary, colour), greaterThanOrEqualTo(4.5));
        }
      });
    }

    testWidgets('the hero and the others each report their tap, and speak as buttons', (tester) async {
      final handle = tester.ensureSemantics();
      var hero = 0;
      var top = 0;
      await tester.pumpApp(bento(onHero: () => hero++, onTop: () => top++));
      await tester.tap(find.byKey(const Key('hero')));
      await tester.tap(find.byKey(const Key('top')));
      expect((hero, top), (1, 1));
      expect(isButton(tester, find.byKey(const Key('hero'))), isTrue);
      expect(isButton(tester, find.byKey(const Key('top'))), isTrue);
      expect(isButton(tester, find.byKey(const Key('bottom'))), isFalse);
      handle.dispose();
    });

    testWidgets('a hero with no tap is no button', (tester) async {
      await tester.pumpApp(bento());
      expect(isButton(tester, find.byKey(const Key('hero'))), isFalse);
    });
  });

  group('StatTile badge, note and chart', () {
    testWidgets('puts the badge beside the icon, the note under the label and the chart last', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: StatTile.hero(
            key: Key('hero'),
            label: 'Total students',
            value: '1,240',
            icon: Icons.school_outlined,
            badge: '▲ 18',
            badgeLabel: '18 more than a week ago',
            note: 'Last 8 weeks 1,150 → 1,240',
            chart: SizedBox(key: Key('chart'), width: double.infinity, height: 48),
          ),
        ),
      );
      final icon = tester.getRect(find.byIcon(Icons.school_outlined));
      final badge = tester.getRect(find.text('▲ 18'));
      expect(badge.left, greaterThan(icon.right));
      expect(badge.center.dy, closeTo(icon.center.dy, 1));
      expect(
        tester.getTopLeft(find.text('Total students')).dy,
        lessThan(tester.getTopLeft(find.text('Last 8 weeks 1,150 → 1,240')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Last 8 weeks 1,150 → 1,240')).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('chart'))).dy),
      );
      expect(
        tester.getSize(find.byKey(const Key('chart'))).width,
        greaterThan(100),
        reason: 'the chart takes the width',
      );
    });

    testWidgets('says the badge in words, not the arrow', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        const Scaffold(
          body: StatTile(label: 'Students', value: '1', badge: '▲ 18', badgeLabel: '18 more than a week ago'),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('18 more than a week ago')), findsOneWidget);
      expect(find.bySemanticsLabel(RegExp('▲')), findsNothing);
      handle.dispose();
    });

    test('a badge needs its words', () {
      expect(() => StatTile(label: 'a', value: '1', badge: '▲ 1'), throwsAssertionError);
    });

    test('a filled tile takes no status colour, its words being white', () {
      expect(() => StatTile(label: 'a', value: '1', tone: StatusTone.error, filled: true), throwsAssertionError);
      expect(() => const StatTile(label: 'a', value: '1', tone: StatusTone.error), returnsNormally);
    });

    testWidgets('a badge that has no room beside the icon makes the bento stack, so it is never cut', (tester) async {
      Widget bentoWith(String badge) => Scaffold(
        body: StatBento(
          hero: StatTile.hero(
            key: const Key('hero'),
            label: 'Students',
            value: '9',
            icon: Icons.school_outlined,
            badge: badge,
            badgeLabel: 'change',
          ),
          top: const StatTile(key: Key('top'), label: 'Staff', value: '1'),
          bottom: const StatTile(key: Key('bottom'), label: 'Pending', value: '2'),
        ),
      );
      await tester.pumpAppScaled(bentoWith('▲ 1'), size: const Size(400, 640));
      expect(
        tester.getRect(find.byKey(const Key('hero'))).right,
        lessThan(tester.getRect(find.byKey(const Key('top'))).left),
      );
      await tester.pumpAppScaled(bentoWith('▲ 1,23,45,678'), size: const Size(400, 640));
      expect(
        tester.getRect(find.byKey(const Key('hero'))).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(const Key('top'))).top),
      );
    });

    testWidgets('counts the icon with the badge: a badge that fits alone but not beside the icon stacks', (
      tester,
    ) async {
      await tester.pumpAppScaled(
        const Scaffold(
          body: StatBento(
            hero: StatTile.hero(
              key: Key('hero'),
              label: 'Students',
              value: '9',
              icon: Icons.school_outlined,
              badge: '▲ 1,23,456',
              badgeLabel: 'change',
            ),
            top: StatTile(key: Key('top'), label: 'Staff', value: '1'),
            bottom: StatTile(key: Key('bottom'), label: 'Pending', value: '2'),
          ),
        ),
        size: const Size(400, 640),
      );
      expect(
        tester.getRect(find.byKey(const Key('hero'))).bottom,
        lessThanOrEqualTo(tester.getRect(find.byKey(const Key('top'))).top),
      );
    });
  });

  group('StatBento', () {
    testWidgets('puts the hero beside the other two, as tall as both together', (tester) async {
      await tester.pumpApp(bento());
      final hero = tester.getRect(find.byKey(const Key('hero')));
      final top = tester.getRect(find.byKey(const Key('top')));
      final bottom = tester.getRect(find.byKey(const Key('bottom')));
      expect(hero.right, lessThan(top.left));
      expect(top.left, bottom.left);
      expect(bottom.top, greaterThan(top.bottom));
      expect(top.width, bottom.width);
      expect(top.right, 800 - 16, reason: 'the others fill their column');
      expect(hero.top, top.top);
      expect(hero.bottom, bottom.bottom);
    });

    testWidgets('stacks the hero and then the others when they have no room, with nothing cut', (tester) async {
      await tester.pumpAppScaled(SingleChildScrollView(child: SizedBox(height: 900, child: bento())), textScale: 2);
      expect(tester.takeException(), isNull);
      final hero = tester.getRect(find.byKey(const Key('hero')));
      final top = tester.getRect(find.byKey(const Key('top')));
      final bottom = tester.getRect(find.byKey(const Key('bottom')));
      expect(hero.bottom, lessThanOrEqualTo(top.top));
      expect(top.bottom, lessThanOrEqualTo(bottom.top));
      expect(top.width, hero.width);
      expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
    });
  });
}
