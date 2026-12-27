import 'dart:io';

import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/app_font.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

/// The Indian scripts' letters for the test, as a phone's own fonts would draw them.
const _scripts = ['devanagari', 'kannada', 'telugu'];

Future<void> _loadScriptFonts() async {
  for (final script in _scripts) {
    final bytes = File('test/fixtures/fonts/noto/NotoSans-$script.ttf').readAsBytesSync();
    await (FontLoader(script)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

/// The app's theme with those letters behind every style the calendar draws with.
ThemeData _withScripts(ThemeData theme) {
  const fallback = _scripts;
  final picker = theme.datePickerTheme;
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamilyFallback: fallback),
    datePickerTheme: picker.copyWith(
      headerHeadlineStyle: picker.headerHeadlineStyle?.copyWith(fontFamilyFallback: fallback),
      weekdayStyle: picker.weekdayStyle?.copyWith(fontFamilyFallback: fallback),
    ),
  );
}

void main() {
  setUpAll(() async {
    await loadAppFont();
    await _loadScriptFonts();
  });

  for (final language in ['en', 'hi', 'kn', 'te']) {
    for (final width in [320.0, 360.0]) {
      testWidgets('the calendar reads whole in "$language" on a $width px phone at double text', (tester) async {
        // The dialog opens above the whole app, so the language is the phone's and not one set around the button.
        tester.platformDispatcher.localesTestValue = [Locale(language)];
        addTearDown(tester.platformDispatcher.clearLocalesTestValue);
        await tester.pumpAppScaled(
          Scaffold(
            body: Builder(
              builder: (context) => Theme(
                data: _withScripts(Theme.of(context)),
                child: Builder(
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
            ),
          ),
          textScale: 2,
          size: Size(width, 640),
        );
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        // The month above the days is the platform's own button, which ends a long month in an ellipsis.
        final cut = clippedParagraphs(
          tester,
          within: find.byType(Dialog),
        ).where((found) => !found.startsWith('"November 2026"'));
        expect(cut, isEmpty);
      });
    }
  }
}
