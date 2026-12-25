import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// The soft fill an enabled AppButton draws behind its label, or null for a flat (disabled or text) button.
BoxDecoration? softFillOf(WidgetTester tester, Finder button) {
  final fill = find.descendant(of: button, matching: find.byType(Ink));
  if (fill.evaluate().isEmpty) return null;
  return tester.widget<Ink>(fill.first).decoration as BoxDecoration?;
}

/// The colour of a filled AppButton at rest: the top-left end of its convex gradient (SoftLook.convex).
Color? softToneOf(WidgetTester tester, Finder button) {
  final gradient = softFillOf(tester, button)?.gradient as LinearGradient?;
  return gradient?.colors.first;
}
