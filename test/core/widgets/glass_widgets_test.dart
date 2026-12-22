import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/icon_blob.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/press_scale.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

double _scaleOf(WidgetTester tester) => tester.widget<AnimatedScale>(find.byType(AnimatedScale)).scale;

void main() {
  group('GlassSurface', () {
    testWidgets('has the corners of a card, or those it is given for a small tile', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Column(
            children: [
              GlassSurface(radius: 24, child: SizedBox(width: 68, height: 68)),
              GlassSurface(child: SizedBox(width: 68, height: 68)),
            ],
          ),
        ),
      );
      final radii = [
        for (final box in tester.widgetList<DecoratedBox>(
          find.descendant(of: find.byType(GlassSurface), matching: find.byType(DecoratedBox)),
        ))
          if (box.decoration is BoxDecoration && (box.decoration as BoxDecoration).gradient != null)
            (box.decoration as BoxDecoration).borderRadius,
      ];
      expect(radii, [BorderRadius.circular(24), BorderRadius.circular(AppRadius.card)]);
    });

    testWidgets('draws the diagonal glass fill, and the two shadows outside it, from the theme tokens', (tester) async {
      await tester.pumpApp(const Scaffold(body: GlassSurface(child: Text('Hello'))));
      final tokens = GlassTokens.of(tester.element(find.byType(GlassSurface)));
      final box = tester.widget<DecoratedBox>(
        find.descendant(of: find.byType(GlassSurface), matching: find.byType(DecoratedBox)).first,
      );
      final decoration = box.decoration as BoxDecoration;
      expect((decoration.gradient! as LinearGradient).colors, [tokens.fillStart, tokens.fillEnd]);
      expect(decoration.boxShadow, isNull);
      expect(decoration.borderRadius, BorderRadius.circular(AppRadius.card));
    });

    testWidgets('is never darker inside than the page it lies on: the shadows stay outside the glass', (tester) async {
      const key = Key('page');
      await tester.pumpApp(
        const Scaffold(
          backgroundColor: AppColors.canvas,
          body: Center(
            child: RepaintBoundary(
              key: key,
              child: ColoredBox(
                color: AppColors.canvas,
                child: Padding(
                  padding: EdgeInsets.all(48),
                  child: SizedBox(width: 200, height: 120, child: GlassSurface(child: SizedBox.expand())),
                ),
              ),
            ),
          ),
        ),
      );
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
      final (width, height, bytes) = (await tester.runAsync(() async {
        final image = await boundary.toImage();
        final data = (await image.toByteData())!;
        return (image.width, image.height, data.buffer.asUint8List());
      }))!;
      var darker = 0;
      // Every pixel well inside the card (past its rounded corners and rim).
      for (var y = 48 + 28; y < height - 48 - 28; y++) {
        for (var x = 48 + 28; x < width - 48 - 28; x++) {
          final at = (y * width + x) * 4;
          for (var channel = 0; channel < 3; channel++) {
            final page = [0xF1, 0xF3, 0xF1][channel];
            if (bytes[at + channel] < page - 1) darker += 1;
          }
        }
      }
      expect(darker, 0);
    });

    testWidgets('paints both shadows under the card, cut out of its shape', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: Center(child: GlassSurface(child: SizedBox(width: 200, height: 120))),
        ),
      );
      final tokens = GlassTokens.of(tester.element(find.byType(GlassSurface)));
      final shadowLayer = find
          .descendant(
            of: find.byType(GlassSurface),
            matching: find.byWidgetPredicate((widget) => widget is CustomPaint && widget.painter != null),
          )
          .first;
      // The test renderer draws no blur (debugDisableShadows), so what is checked is what is asked of the canvas: a
      // clip that leaves the card out, then one rounded rectangle per shadow, in the shadow's own colour.
      expect(
        tester.renderObject(shadowLayer),
        paints
          ..clipPath()
          ..rrect(color: tokens.shadow.first.color)
          ..rrect(color: tokens.shadow.last.color),
      );
    });

    testWidgets('paints the rim in front of the child and keeps the child inside the corners', (tester) async {
      await tester.pumpApp(const Scaffold(body: GlassSurface(child: Text('Hello'))));
      final paint = tester
          .widgetList<CustomPaint>(
            find.descendant(
              of: find.byType(GlassSurface),
              matching: find.byWidgetPredicate((widget) => widget is CustomPaint && widget.foregroundPainter != null),
            ),
          )
          .first;
      expect(paint.foregroundPainter, isNotNull);
      expect(find.descendant(of: find.byType(GlassSurface), matching: find.byType(ClipRRect)), findsOneWidget);
    });

    testWidgets('lets ink and buttons inside work: the child sits on a transparent Material', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          body: GlassSurface(
            child: ListTile(title: const Text('Row'), onTap: () => taps += 1),
          ),
        ),
      );
      await tester.tap(find.text('Row'));
      expect(taps, 1);
      expect(tester.takeException(), isNull);
    });
  });

  group('SliverGlassCard', () {
    Future<void> pumpCard(WidgetTester tester, {int rows = 10}) => tester.pumpApp(
      Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverGlassCard(
              sliver: SliverList.builder(
                itemCount: rows,
                itemBuilder: (_, i) => SizedBox(height: 100, child: Text('Row $i')),
              ),
            ),
          ],
        ),
      ),
    );

    testWidgets('wears the diagonal glass fill and the corners of a card, from the theme tokens', (tester) async {
      await pumpCard(tester);
      final tokens = GlassTokens.of(tester.element(find.byType(SliverGlassCard)));
      final fills = [
        for (final sliver in tester.widgetList<DecoratedSliver>(find.byType(DecoratedSliver)))
          if (sliver.decoration is BoxDecoration) sliver.decoration as BoxDecoration,
      ];
      expect(fills, hasLength(1));
      expect((fills.single.gradient! as LinearGradient).colors, [tokens.fillStart, tokens.fillEnd]);
      expect(fills.single.borderRadius, BorderRadius.circular(AppRadius.card));
    });

    testWidgets('paints both shadows outside its shape, and the rim in front of the rows', (tester) async {
      await pumpCard(tester);
      final tokens = GlassTokens.of(tester.element(find.byType(SliverGlassCard)));
      final slivers = tester.widgetList<DecoratedSliver>(find.byType(DecoratedSliver)).toList();
      // Outermost first: the shadows, the fill, then the rim, which is painted in front.
      expect(slivers.first.position, DecorationPosition.background);
      expect(slivers.last.position, DecorationPosition.foreground);
      expect(
        tester.renderObject(find.byType(DecoratedSliver).first),
        paints
          ..clipPath()
          ..rrect(color: tokens.shadow.first.color)
          ..rrect(color: tokens.shadow.last.color),
      );
    });

    testWidgets('paints its shadows and rim where the card is, not at the top of the view', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(child: SizedBox(height: 200)),
              SliverGlassCard(
                sliver: SliverList.builder(
                  itemCount: 3,
                  itemBuilder: (_, i) => SizedBox(height: 100, child: Text('Row $i')),
                ),
              ),
            ],
          ),
        ),
      );
      // Each layer is drawn from the card's own top-left corner, 200 px down: the shadow and the rim both translate.
      var translates = 0;
      expect(
        tester.renderObject(find.byType(Viewport)),
        paints..something((method, arguments) {
          if (method == #translate && arguments[0] == 0.0 && arguments[1] == 200.0) translates += 1;
          return translates == 2;
        }),
      );
    });

    testWidgets('builds only the rows that are near the screen', (tester) async {
      await pumpCard(tester, rows: 200);
      expect(find.text('Row 0'), findsOneWidget);
      expect(find.text('Row 199'), findsNothing);
      expect(find.byType(Text).evaluate().length, lessThan(20));
    });
  });

  group('PressScale', () {
    Future<void> pumpPressable(WidgetTester tester, {bool reduce = false}) => tester.pumpApp(
      MediaQuery(
        data: MediaQueryData(disableAnimations: reduce),
        child: const Scaffold(
          body: Center(
            child: PressScale(
              child: ColoredBox(key: Key('target'), color: Colors.blue, child: SizedBox(width: 100, height: 100)),
            ),
          ),
        ),
      ),
    );

    testWidgets('presses in to 97% under a finger and returns to full size when it lets go', (tester) async {
      await pumpPressable(tester);
      expect(_scaleOf(tester), 1);
      final gesture = await tester.startGesture(tester.getCenter(find.byKey(const Key('target'))));
      await tester.pump();
      expect(_scaleOf(tester), 0.97);
      await gesture.up();
      await tester.pump();
      expect(_scaleOf(tester), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('lets go as soon as a drag takes over, so a scroll that starts on a card does not keep it pressed', (
      tester,
    ) async {
      await tester.pumpApp(
        Scaffold(
          body: ListView(
            children: [
              for (var i = 0; i < 30; i += 1)
                PressScale(
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {},
                    child: SizedBox(key: Key('card$i'), height: 80, child: Text('Card $i')),
                  ),
                ),
            ],
          ),
        ),
      );
      final gesture = await tester.startGesture(tester.getCenter(find.byKey(const Key('card1'))));
      await tester.pump(const Duration(milliseconds: 150));
      expect(
        tester
            .widget<AnimatedScale>(
              find.ancestor(of: find.byKey(const Key('card1')), matching: find.byType(AnimatedScale)).first,
            )
            .scale,
        0.97,
      );
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump();
      await gesture.moveBy(const Offset(0, -120));
      await tester.pump();
      final scale = tester
          .widget<AnimatedScale>(
            find.ancestor(of: find.byKey(const Key('card1')), matching: find.byType(AnimatedScale)).first,
          )
          .scale;
      expect(scale, 1, reason: 'a drag is not a press');
      await gesture.up();
      await tester.pumpAndSettle();
    });

    testWidgets('returns to full size when the touch is cancelled', (tester) async {
      await pumpPressable(tester);
      final gesture = await tester.startGesture(tester.getCenter(find.byKey(const Key('target'))));
      await tester.pump();
      await gesture.cancel();
      await tester.pump();
      expect(_scaleOf(tester), 1);
      await tester.pumpAndSettle();
    });

    testWidgets('does not move at all when the phone asks for reduced motion', (tester) async {
      await pumpPressable(tester, reduce: true);
      final gesture = await tester.startGesture(tester.getCenter(find.byKey(const Key('target'))));
      await tester.pump();
      expect(_scaleOf(tester), 1);
      expect(tester.widget<AnimatedScale>(find.byType(AnimatedScale)).duration, Duration.zero);
      await gesture.up();
    });

    testWidgets('does not take the tap from the child', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          body: Center(
            child: PressScale(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => taps += 1,
                child: const SizedBox(key: Key('t'), width: 80, height: 80),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.byKey(const Key('t')));
      expect(taps, 1);
    });

    testWidgets('adds no tap action of its own for a screen reader', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpApp(
        const Scaffold(
          body: Center(
            child: PressScale(child: SizedBox(key: Key('t'), width: 80, height: 80)),
          ),
        ),
      );
      final node = tester.getSemantics(find.byKey(const Key('t')));
      expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });
  });

  group('AppCard on the glass surface', () {
    testWidgets('is a glass surface; a tappable one presses in and is one button', (tester) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              const AppCard(child: Text('Plain')),
              AppCard(onTap: () => taps += 1, child: const Text('Tap me')),
            ],
          ),
        ),
      );
      expect(find.byType(GlassSurface), findsNWidgets(2));
      expect(find.byType(PressScale), findsOneWidget, reason: 'only the tappable card presses in');
      await tester.tap(find.text('Tap me'));
      expect(taps, 1);
    });
  });

  group('IconBlob', () {
    testWidgets('tints the blob and the icon from the accent, and hides itself from screen readers', (tester) async {
      await tester.pumpApp(const Scaffold(body: IconBlob(icon: Icons.school_outlined)));
      final scheme = Theme.of(tester.element(find.byType(IconBlob))).colorScheme;
      expect(tester.widget<Icon>(find.byIcon(Icons.school_outlined)).color, scheme.onPrimaryContainer);
      final shape = tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration as ShapeDecoration;
      expect(shape.color, scheme.primaryContainer);
      expect(find.descendant(of: find.byType(IconBlob), matching: find.byType(ExcludeSemantics)), findsWidgets);
      expect(tester.getSize(find.byType(IconBlob)), const Size.square(44));
    });

    testWidgets('a status colour tints the icon and, lightly, the blob', (tester) async {
      await tester.pumpApp(
        const Scaffold(
          body: IconBlob(icon: Icons.error_outline, size: 72, foreground: AppColors.error),
        ),
      );
      expect(tester.widget<Icon>(find.byIcon(Icons.error_outline)).color, AppColors.error);
      expect(tester.widget<Icon>(find.byIcon(Icons.error_outline)).size, closeTo(72 * 0.55, 0.01));
      final shape = tester.widget<DecoratedBox>(find.byType(DecoratedBox)).decoration as ShapeDecoration;
      expect(shape.color, AppColors.error.withValues(alpha: 0.12));
    });

    testWidgets('an error panel tints its icon with the error colour', (tester) async {
      await tester.pumpApp(const Scaffold(body: StatePanel.error(title: 'Could not load')));
      expect(tester.widget<IconBlob>(find.byType(IconBlob)).foreground, AppColors.error);
      expect(tester.widget<Icon>(find.byIcon(Icons.error_outline)).color, AppColors.error);
    });

    testWidgets('state panels and menu rows use it', (tester) async {
      await tester.pumpApp(
        Scaffold(
          body: Column(
            children: [
              const StatePanel.empty(title: 'Nothing yet'),
              MenuListTile(icon: Icons.logout, title: 'Log out', destructive: true, onTap: () {}),
            ],
          ),
        ),
      );
      expect(find.byType(IconBlob), findsNWidgets(2));
      final logout = tester.widgetList<IconBlob>(find.byType(IconBlob)).last;
      expect(logout.foreground, AppColors.error);
      expect(tester.widgetList<IconBlob>(find.byType(IconBlob)).first.foreground, isNull);
    });
  });
}
