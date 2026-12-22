import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/whole_word_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/widgets/auth_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/pump_app.dart';

void main() {
  Widget page(Widget child) => Scaffold(
    body: ListView(padding: const EdgeInsets.all(16), children: [child]),
  );

  final titles = <String, Widget>{
    'a section title': const SectionHeader(title: 'Attendance'),
    'a menu row title': MenuListTile(icon: Icons.event, title: 'Attendance', onTap: () {}),
    'a sign-in heading': const AuthHeading(title: 'Welcome back'),
  };
  for (final MapEntry(key: what, value: title) in titles.entries) {
    testWidgets('$what keeps its words whole on a small phone at three times the text size', (tester) async {
      await tester.pumpAppScaled(page(title), textScale: 3);
      expect(clippedParagraphs(tester), isEmpty);
    });
  }

  testWidgets('a title that has the room is drawn at the size the person chose', (tester) async {
    await tester.pumpAppScaled(page(const WholeWordText('Fees')), textScale: 2);
    expect(tester.renderObject<RenderParagraph>(find.text('Fees')).textScaler.scale(10), 20);
  });
}
