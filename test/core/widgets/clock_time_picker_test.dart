import 'package:bravynix_school_erp/core/widgets/clock_time_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_app.dart';

void main() {
  // The dial is painted, so no check of the texts on screen can see its numbers run into each other.
  for (final (phone, shown) in [(2.0, 1.3), (1.1, 1.1)]) {
    testWidgets('the clock shows text ×$shown, on 24 hours, on a phone set to ×$phone', (tester) async {
      String? picked;
      await tester.pumpAppScaled(
        Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => picked = await pickClockTime(context, current: '22:10'),
              child: const Text('open'),
            ),
          ),
        ),
        textScale: phone,
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      final dialog = tester.element(find.byType(TimePickerDialog));
      expect(MediaQuery.textScalerOf(dialog).scale(10), closeTo(10 * shown, 0.001));
      expect(MediaQuery.alwaysUse24HourFormatOf(dialog), isTrue);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(picked, '22:10');
    });
  }
}
