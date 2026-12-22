import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_tag.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/contrast.dart';
import '../../helpers/photo_links.dart';
import '../../helpers/pump_app.dart';

void main() {
  group('StatusChip', () {
    test('every tone is readable on its own background', () {
      for (final tone in StatusTone.values) {
        expect(contrast(tone.foreground, tone.background), greaterThanOrEqualTo(4.5), reason: tone.name);
      }
    });

    testWidgets('says the width it takes, at any text size, so a layout can tell where it fits beside words', (
      tester,
    ) async {
      late BuildContext context;
      for (final scale in [1.0, 2.0]) {
        await tester.pumpAppScaled(
          Builder(
            builder: (c) {
              context = c;
              return const Scaffold(
                body: Align(
                  alignment: Alignment.topLeft,
                  child: StatusChip(label: 'Not submitted'),
                ),
              );
            },
          ),
          textScale: scale,
          size: const Size(800, 640),
        );
        expect(
          tester.getSize(find.byType(StatusChip)).width,
          closeTo(StatusChip.widthOf(context, 'Not submitted'), 0.5),
        );
      }
    });

    testWidgets('shows a dot of the status colour with the word, so colour is never the only cue', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: StatusChip(label: 'Overdue', tone: StatusTone.error),
        ),
      );
      expect(find.text('Overdue'), findsOneWidget);
      final dot = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(StatusChip),
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && (w.decoration as BoxDecoration).shape == BoxShape.circle,
          ),
        ),
      );
      expect((dot.decoration as BoxDecoration).color, StatusTone.error.foreground);
      expect(find.byType(Icon), findsNothing);
    });

    testWidgets('shrinks a label that does not fit instead of breaking a word', (tester) async {
      await tester.pumpAppScaled(
        const Scaffold(
          body: Center(
            child: SizedBox(
              width: 110,
              child: StatusChip(label: 'Cancelled', tone: StatusTone.error),
            ),
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester), isEmpty);
    });
  });

  testWidgets('AppTag is accent text on the accent wash, and follows the accent', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(accent: AppAccent.steelBlue),
        home: const Scaffold(body: AppTag('Class 7-B')),
      ),
    );
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(AppTag), matching: find.byType(DecoratedBox)),
    );
    expect((box.decoration as BoxDecoration).color, AppAccent.steelBlue.tint);
    expect(tester.widget<Text>(find.text('Class 7-B')).style?.color, AppAccent.steelBlue.text);
  });

  group('AppAvatar', () {
    test('the initial is the first letter of the name, however long; blank gives ?', () {
      expect(AppAvatar.initialOf('Asha Rao'), 'A');
      expect(AppAvatar.initialOf('  vikram  kumar shah '), 'V');
      expect(AppAvatar.initialOf('Meera'), 'M');
      expect(AppAvatar.initialOf('   '), '?');
      expect(AppAvatar.initialOf(''), '?');
      expect(AppAvatar.initialOf('Raghavendra Venkata Subramaniam Iyer-Krishnamurthy'), 'R');
      // A letter with a mark, and an Indian script, are one character each, not cut in two.
      expect(AppAvatar.initialOf('éla'), 'É');
      expect(AppAvatar.initialOf('कविता'), 'क');
      expect(AppAvatar.initialOf('👩‍🏫 Teacher'), '👩‍🏫');
    });

    testWidgets('speaks the name once, not the initials', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(const Scaffold(body: AppAvatar(name: 'Asha Rao')));
      expect(find.bySemanticsLabel('Asha Rao'), findsOneWidget);
      expect(find.bySemanticsLabel('A'), findsNothing);
      handle.dispose();
    });

    testWidgets('sizes are 32, 40 and 56 px', (tester) async {
      for (final size in AvatarSize.values) {
        await tester.pumpApp(
          Scaffold(
            body: Center(
              child: AppAvatar(key: ValueKey(size), name: 'Asha Rao', size: size),
            ),
          ),
        );
        expect(tester.getSize(find.byType(CircleAvatar)), Size.square(size.dimension));
      }
    });
  });

  testWidgets('AppCard is a button only when it has onTap', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      Scaffold(
        body: Column(
          children: [
            const AppCard(child: Text('Plain')),
            AppCard(onTap: () => taps += 1, child: const Text('Tappable')),
          ],
        ),
      ),
    );
    expect(find.descendant(of: find.widgetWithText(AppCard, 'Plain'), matching: find.byType(InkWell)), findsNothing);
    await tester.tap(find.text('Tappable'));
    expect(taps, 1);
  });

  testWidgets('SectionHeader is a heading, with an optional action', (tester) async {
    final handle = tester.ensureSemantics();
    var tapped = false;
    await tester.pumpApp(
      Scaffold(
        body: SectionHeader(title: 'Today', actionLabel: 'See all', onAction: () => tapped = true),
      ),
    );
    expect(tester.getSemantics(find.text('Today')), matchesSemantics(label: 'Today', isHeader: true));
    await tester.tap(find.text('See all'));
    expect(tapped, isTrue);
    handle.dispose();
  });

  group('lists', () {
    testWidgets('PersonListTile shows name, detail and trailing, and taps', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          body: PersonListTile(
            name: 'Asha Rao',
            subtitle: 'Class 7-B',
            trailing: const StatusChip(label: 'Paid', tone: StatusTone.success),
            onTap: () => taps += 1,
          ),
        ),
      );
      expect(find.text('Asha Rao'), findsOneWidget);
      expect(find.text('Class 7-B'), findsOneWidget);
      expect(find.text('Paid'), findsOneWidget);
      await tester.tap(find.text('Asha Rao'));
      expect(taps, 1);
      expect(tester.getSize(find.byType(PersonListTile)).height, greaterThanOrEqualTo(56));
    });

    testWidgets('PersonListTile is one stop for a screen reader: a button named by the name, detail and trailing', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          body: PersonListTile(
            name: 'Asha Rao',
            subtitle: 'Class 7-B',
            trailing: const StatusChip(label: 'Paid', tone: StatusTone.success),
            onTap: () {},
          ),
        ),
      );
      final node = tester.getSemantics(find.text('Asha Rao'));
      expect(node.flagsCollection.isButton, isTrue);
      // The name comes first: the avatar's initial is left out, or the reader would say "A" before it.
      expect(node.label, 'Asha Rao\nClass 7-B\nPaid');
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });

    testWidgets('PersonListTile ends in a chevron when it opens the person, beside a trailing chip too', (
      tester,
    ) async {
      Future<void> pump({VoidCallback? onTap, Widget? trailing}) => tester.pumpApp(
        Scaffold(
          body: PersonListTile(name: 'Asha Rao', subtitle: 'Class 7-B', trailing: trailing, onTap: onTap),
        ),
      );
      const chip = StatusChip(label: 'Paid', tone: StatusTone.success);
      await pump(onTap: () {});
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      await pump(onTap: () {}, trailing: chip);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
      expect(
        tester.getTopLeft(find.byIcon(Icons.chevron_right)).dx,
        greaterThan(tester.getTopRight(find.text('Paid')).dx),
        reason: 'after the chip, at the end of the row',
      );
      await pump(trailing: chip);
      expect(find.byIcon(Icons.chevron_right), findsNothing, reason: 'a row that opens nothing has no chevron');
      await pump();
      expect(find.byIcon(Icons.chevron_right), findsNothing);
    });

    testWidgets('PersonListTile draws the photo of the file it is given, or the initial when it has none', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(
          body: Column(
            children: [
              PersonListTile(name: 'Asha Rao', photoFileId: 'f1'),
              PersonListTile(name: 'Bala'),
            ],
          ),
        ),
      );
      expect(avatarOf('Asha Rao', photoFileId: 'f1'), findsOneWidget);
      expect(avatarOf('Bala'), findsOneWidget);
    });

    testWidgets('PersonListTile leaves the avatar out at 200% text, where the name needs the width', (tester) async {
      await tester.pumpAppScaled(
        const Scaffold(
          body: PersonListTile(name: 'Asha Rao', photoFileId: 'f1'),
        ),
        textScale: 2,
      );
      expect(find.byType(UserAvatar), findsNothing);
      expect(find.text('Asha Rao'), findsOneWidget);
    });

    testWidgets('MenuListTile destructive is red and has no chevron', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              MenuListTile(icon: Icons.person, title: 'Profile', onTap: () {}),
              MenuListTile(icon: Icons.logout, title: 'Log out', destructive: true, onTap: () {}),
            ],
          ),
        ),
      );
      expect(tester.widget<Text>(find.text('Log out')).style?.color, AppColors.error);
      expect(tester.widget<Text>(find.text('Profile')).style?.color, AppColors.ink);
      expect(find.byIcon(Icons.chevron_right), findsOneWidget);
    });

    testWidgets('a person row reads as one item, with the name once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          body: PersonListTile(
            name: 'Asha Rao',
            subtitle: 'Class 7-B',
            trailing: const StatusChip(label: 'Paid', tone: StatusTone.success),
            onTap: () {},
          ),
        ),
      );
      expect(find.bySemanticsLabel(RegExp('Asha Rao')), findsOneWidget);
      expect(
        tester.getSemantics(find.bySemanticsLabel(RegExp('Asha Rao'))).label,
        allOf(contains('Class 7-B'), contains('Paid')),
      );
      handle.dispose();
    });

    testWidgets('at 200% text a person row is drawn at 200%, keeps its name wide, and puts the chip under it', (
      tester,
    ) async {
      Future<void> pump(double scale) => tester.pumpAppScaled(
        Scaffold(
          body: ListView(
            children: const [
              PersonListTile(
                name: 'Venkata Satya Rao',
                subtitle: 'Class 7-B · Roll 14',
                trailing: StatusChip(label: 'Partly paid', tone: StatusTone.warning),
              ),
            ],
          ),
        ),
        textScale: scale,
      );
      await pump(1);
      final nameAt1 = tester.textHeight('Venkata Satya Rao');
      final chip = tester.getRect(find.text('Partly paid'));
      final name = tester.getRect(find.text('Venkata Satya Rao'));
      expect(chip.top, lessThan(name.bottom), reason: 'beside the name at 1x');
      expect(chip.left, greaterThan(name.left));
      await pump(2);
      expect(tester.takeException(), isNull);
      expect(tester.textHeight('Venkata Satya Rao'), greaterThanOrEqualTo(nameAt1 * 1.9));
      expect(tester.getSize(find.text('Venkata Satya Rao')).width, greaterThan(120), reason: 'the name is not crushed');
      expect(
        tester.getTopLeft(find.text('Partly paid')).dy,
        greaterThanOrEqualTo(tester.getBottomLeft(find.text('Class 7-B · Roll 14')).dy),
        reason: 'under the detail line at 200%',
      );
    });

    testWidgets('menu rows, stat tiles and footers lay out at 200% on a narrow phone', (tester) async {
      await tester.pumpAppScaled(
        Scaffold(
          body: ListView(
            children: [
              MenuListTile(icon: Icons.person, title: 'Profile and language', subtitle: 'Name, phone', onTap: () {}),
              const StatTile(label: 'Fees due this term', value: '₹1,24,500', note: '18 students'),
            ],
          ),
        ),
        textScale: 2,
      );
      expect(tester.takeException(), isNull);
      expect(
        tester.textHeight('₹1,24,500'),
        greaterThan(40),
        reason: 'headlineMedium 20 px at 200% is 28 px lines scaled',
      );
    });

    testWidgets('tappable menu rows and cards speak as buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              MenuListTile(icon: Icons.person, title: 'Profile', onTap: () {}),
              AppCard(onTap: () {}, child: const Text('Card')),
            ],
          ),
        ),
      );
      expect(tester.getSemantics(find.bySemanticsLabel('Profile')).flagsCollection.isButton, isTrue);
      expect(tester.getSemantics(find.bySemanticsLabel('Card')).flagsCollection.isButton, isTrue);
      handle.dispose();
    });
  });

  testWidgets('a focused tappable AppCard draws the ring inside the rounded corners', (tester) async {
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    await tester.pumpApp(
      Scaffold(
        body: AppCard(onTap: () {}, child: const Text('Card')),
      ),
    );
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    final ring = tester
        .widgetList<DecoratedBox>(find.descendant(of: find.byType(AppCard), matching: find.byType(DecoratedBox)))
        .map((box) => box.decoration)
        .whereType<BoxDecoration>()
        .singleWhere((d) => d.border != null);
    expect(ring.borderRadius, BorderRadius.circular(AppRadius.card));
    expect((ring.border! as Border).top.color, AppColors.focusRing);
    expect((ring.border! as Border).top.width, 2);
  });

  testWidgets('StatTile shows label, figure and note, with tabular figures', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: StatTile(label: 'Present today', value: '412', note: '96% of 429'),
      ),
    );
    expect(find.text('Present today'), findsOneWidget);
    expect(find.text('96% of 429'), findsOneWidget);
    expect(tester.widget<Text>(find.text('412')).style?.fontFeatures, contains(const FontFeature.tabularFigures()));
  });
}
