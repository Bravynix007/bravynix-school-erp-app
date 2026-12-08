import 'package:bravynix_school_erp/app/router/app_router.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notice_page.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/notifications.dart';
import '../../helpers/pump_app.dart';

void main() {
  testWidgets('reads a notice in full, with who sent it and when', (tester) async {
    await tester.pumpApp(
      NoticePage(
        item: inboxItem(title: 'Holiday on Friday', body: 'The school is closed.'),
      ),
    );
    expect(find.text('Notification'), findsOneWidget);
    expect(find.text('Holiday on Friday'), findsOneWidget);
    expect(find.text('The school is closed.'), findsOneWidget);
    expect(find.text('From: Green Valley School · 17-11-2026 10:15'), findsOneWidget);
  });

  testWidgets('a notice without a sender or a text shows only what it has', (tester) async {
    await tester.pumpApp(NoticePage(item: inboxItem(body: '', sender: null)));
    expect(find.text('17-11-2026 10:15'), findsOneWidget);
    expect(find.text('Notification'), findsOneWidget);
  });

  testWidgets('keeps a long text readable at a large text scale', (tester) async {
    await tester.pumpAppScaled(
      NoticePage(item: inboxItem(body: 'The annual day rehearsal for every class is moved to the school hall. ' * 4)),
      textScale: 2,
    );
    expect(clippedParagraphs(tester, unbreakable: 320 - 4 * 16), isEmpty);
  });

  test('a notice opened any way but from the inbox goes back to the inbox', () {
    expect(noticeRedirect(null), AppRoutes.inbox);
    expect(noticeRedirect(inboxItem()), isNull);
  });
}
