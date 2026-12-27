import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

void main() {
  setUpAll(loadAppFont);

  for (final language in ['en', 'kn']) {
    testWidgets('the calendar reads whole in "$language" on a small phone at double text', (tester) async {
      // The dialog opens above the whole app, so the language is the phone's and not one set around the button.
      tester.platformDispatcher.localesTestValue = [Locale(language)];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      await tester.pumpAppScaled(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => pickSchoolDay(
                context,
                day: '2026-11-16',
                firstDay: DateTime(2026, 6),
                lastDay: DateTime(2027, 3, 31),
              ),
              child: const Text('open'),
            ),
          ),
        ),
        textScale: 2,
        size: const Size(320, 640),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, within: find.byType(CalendarDatePicker), ellipsisOk: true), isEmpty);
    });
  }
}
