import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

/// Text drawn shorter than its lines need (cut), on one line but wider than its
/// box, cut by maxLines, or with a word broken across lines. A word wider than
/// [unbreakable] cannot fit any box on the phone and is left out of the
/// mid-word check. With [ellipsisOk], text that ends in an ellipsis by design (a long entry cut to three lines) is
/// not counted as cut by maxLines.
List<String> clippedParagraphs(
  WidgetTester tester, {
  Finder? within,
  double unbreakable = double.infinity,
  bool ellipsisOk = false,
}) {
  final clipped = <String>[];
  final texts = within == null ? find.byType(RichText) : find.descendant(of: within, matching: find.byType(RichText));
  for (final element in texts.evaluate()) {
    final paragraph = element.renderObject! as RenderParagraph;
    if (!paragraph.hasSize) continue;
    final text = paragraph.text.toPlainText();
    final cutOnPurpose = ellipsisOk && paragraph.overflow == TextOverflow.ellipsis;
    if (paragraph.didExceedMaxLines && !cutOnPurpose) clipped.add('"$text" exceeds maxLines');
    final needed = paragraph.getDryLayout(BoxConstraints(maxWidth: paragraph.size.width)).height;
    if (needed > paragraph.size.height + 0.5) {
      clipped.add(
        '"$text" needs ${needed.toStringAsFixed(1)} px of height but has ${paragraph.size.height.toStringAsFixed(1)}',
      );
    }
    final noWrap = !paragraph.softWrap || paragraph.maxLines == 1;
    if (noWrap && paragraph.getMaxIntrinsicWidth(double.infinity) > paragraph.size.width + 0.5) {
      clipped.add('"$text" is wider than its box');
    }
    final span = paragraph.text;
    if (span is TextSpan && (span.children?.isNotEmpty ?? false)) {
      // Words in several styles: a word's width cannot be told from one style, so the longest unbreakable run is read
      // from the laid-out paragraph itself.
      final widest = paragraph.getMinIntrinsicWidth(double.infinity);
      if (widest > paragraph.size.width + 0.5 && widest <= unbreakable) {
        clipped.add(
          '"$text" is broken mid-word (${widest.toStringAsFixed(1)} in ${paragraph.size.width.toStringAsFixed(1)})',
        );
      }
      continue;
    }
    for (final word in text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty)) {
      final painter = TextPainter(
        text: TextSpan(text: word, style: paragraph.text.style),
        textDirection: TextDirection.ltr,
        textScaler: paragraph.textScaler,
      )..layout();
      final wordWidth = painter.width;
      painter.dispose();
      if (wordWidth > paragraph.size.width + 0.5 && wordWidth <= unbreakable) {
        clipped.add(
          '"$word" in "$text" is broken mid-word (${wordWidth.toStringAsFixed(1)} in ${paragraph.size.width.toStringAsFixed(1)})',
        );
      }
    }
  }
  return clipped;
}

/// How large [text] is drawn against how large it was laid out: under 1 where a parent has shrunk it to fit.
double drawnScale(WidgetTester tester, Finder text) => tester.getRect(text).width / tester.getSize(text).width;
