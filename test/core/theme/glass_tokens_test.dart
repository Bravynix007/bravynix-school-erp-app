import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the theme carries the glass tokens of its accent', () {
    for (final accent in AppAccent.values) {
      final tokens = AppTheme.light(accent: accent).extension<GlassTokens>();
      expect(tokens, isNotNull, reason: accent.label);
      expect(tokens!.shadow.length, 2, reason: 'a contact shadow and a soft lift');
      expect(tokens.flatShadow, [tokens.shadow.first]);
    }
  });

  test('the lift shadow takes a little of the accent, so each theme colour has its own', () {
    final teal = GlassTokens.forAccent(AppAccent.teal).shadow.last.color;
    final pink = GlassTokens.forAccent(AppAccent.rosePink).shadow.last.color;
    expect(teal, isNot(pink));
  });

  test('the fill is white and fades from 80% to 50%', () {
    final tokens = GlassTokens.forAccent(AppAccent.teal);
    expect(tokens.fillStart.a, closeTo(0.8, 0.01));
    expect(tokens.fillEnd.a, closeTo(0.5, 0.01));
  });

  test('lerp moves between two tokens and copyWith changes one field', () {
    final a = GlassTokens.forAccent(AppAccent.teal);
    final b = a.copyWith(highlight: Colors.black);
    expect(b.fillStart, a.fillStart);
    expect(a.lerp(b, 1).highlight, Colors.black);
    expect(a.lerp(b, 0).highlight, a.highlight);
    expect(a.lerp(null, 0.5), a);
  });

  testWidgets('GlassTokens.of falls back to the default accent without a theme extension', (tester) async {
    late GlassTokens found;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            found = GlassTokens.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(found.shadow.length, GlassTokens.forAccent(AppAccent.defaultAccent).shadow.length);
  });
}
