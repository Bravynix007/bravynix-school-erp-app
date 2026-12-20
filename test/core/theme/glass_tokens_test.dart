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

  test('lerp at the middle moves every field halfway', () {
    final a = GlassTokens.forAccent(AppAccent.teal);
    final b = GlassTokens(
      fillStart: Colors.black,
      fillEnd: Colors.black,
      blurFill: Colors.black,
      rimBright: Colors.black,
      rimClear: Colors.black,
      rimMid: Colors.black,
      rimEdge: Colors.black,
      highlight: Colors.black,
      shadow: [
        BoxShadow(blurRadius: a.shadow.first.blurRadius + 10),
        ...a.shadow.skip(1),
      ],
    );
    final mid = a.lerp(b, 0.5);
    expect(mid.fillStart, Color.lerp(a.fillStart, b.fillStart, 0.5));
    expect(mid.fillEnd, Color.lerp(a.fillEnd, b.fillEnd, 0.5));
    expect(mid.rimBright, Color.lerp(a.rimBright, b.rimBright, 0.5));
    expect(mid.rimClear, Color.lerp(a.rimClear, b.rimClear, 0.5));
    expect(mid.rimMid, Color.lerp(a.rimMid, b.rimMid, 0.5));
    expect(mid.rimEdge, Color.lerp(a.rimEdge, b.rimEdge, 0.5));
    expect(mid.highlight, Color.lerp(a.highlight, b.highlight, 0.5));
    expect(mid.blurFill, Color.lerp(a.blurFill, b.blurFill, 0.5));
    expect(mid.shadow.first.blurRadius, a.shadow.first.blurRadius + 5);
  });

  test('the blur fill is the one that floats over a dimmed page, and lerps and copies like the rest', () {
    final a = GlassTokens.forAccent(AppAccent.teal);
    final b = a.copyWith(blurFill: Colors.black);
    expect(a.blurFill.a, closeTo(0.92, 1e-9));
    expect(b.fillStart, a.fillStart);
    expect(a.lerp(b, 1).blurFill, Colors.black);
    expect(a.lerp(b, 0).blurFill, a.blurFill);
    expect(a.copyWith().blurFill, a.blurFill);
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
