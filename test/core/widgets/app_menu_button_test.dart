import 'package:bravynix_school_erp/core/widgets/app_menu_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

void main() {
  final picked = <String>[];
  setUp(picked.clear);

  Future<void> pump(WidgetTester tester, {double textScale = 1, Size size = const Size(400, 800)}) =>
      tester.pumpAppScaled(
        Scaffold(
          body: Align(
            alignment: Alignment.topRight,
            child: AppMenuButton(
              tooltip: 'More',
              items: [
                AppMenuItem(
                  icon: Icons.trending_up,
                  label: 'Promote a class',
                  itemKey: const Key('menu.promote'),
                  onSelected: () => picked.add('promote'),
                ),
                AppMenuItem(
                  icon: Icons.upload_file,
                  label: 'Import from a file',
                  onSelected: () => picked.add('import'),
                ),
              ],
            ),
          ),
        ),
        textScale: textScale,
        size: size,
      );

  testWidgets('is a 48 px button named by its tooltip, with the menu shut', (tester) async {
    final handle = tester.ensureSemantics();
    await pump(tester);
    final size = tester.getSize(find.byTooltip('More'));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
    expect(
      tester.getSemantics(find.byTooltip('More')),
      isSemantics(tooltip: 'More', isButton: true, hasTapAction: true),
    );
    expect(find.text('Promote a class'), findsNothing);
    handle.dispose();
  });

  testWidgets('opens a choice for each item, with its words, and does the one picked', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.text('Promote a class'), findsOneWidget);
    expect(find.text('Import from a file'), findsOneWidget);
    expect(find.byIcon(Icons.trending_up), findsOneWidget);
    await tester.tap(find.text('Import from a file'));
    await tester.pumpAndSettle();
    expect(picked, ['import']);
    expect(find.text('Import from a file'), findsNothing, reason: 'the menu closes');
  });

  testWidgets('a choice can be found by its key, and closing the menu picks nothing', (tester) async {
    await pump(tester);
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('menu.promote')), findsOneWidget);
    await tester.tapAt(const Offset(5, 700));
    await tester.pumpAndSettle();
    expect(picked, isEmpty);
    expect(find.text('Promote a class'), findsNothing);
  });

  test('a menu with nothing in it is a programming error', () {
    expect(() => AppMenuButton(tooltip: 'More', items: const []), throwsAssertionError);
  });

  // Keep last: the app font stays loaded for the rest of the file.
  testWidgets('at 300% text on a small phone the choices wrap and nothing is cut', (tester) async {
    await loadAppFont();
    await pump(tester, textScale: 3, size: const Size(320, 800));
    await tester.tap(find.byTooltip('More'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester, unbreakable: 320 - 6 * 16), isEmpty);
  });
}
