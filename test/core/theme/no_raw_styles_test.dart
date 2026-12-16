import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Colours, font sizes and text styles are written in lib/core/theme only; a
/// screen asks the theme for them. This keeps every screen on the tokens, so a
/// change to a token reaches all of them.
void main() {
  test('no raw colours or font sizes outside the theme folder', () {
    final raw = RegExp(
      r'Color\(0[xX]|Color\.from(ARGB|RGBO)|(?<![A-Za-z])Colors\.(?!transparent|white|black\b)\w|CupertinoColors\.'
      r'|Colors\.(black|white)(\d+|Accent)|fontSize:|letterSpacing:|(?<![A-Za-z_])TextStyle\(',
    );
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll(r'\', '/');
      if (!path.endsWith('.dart') || path.startsWith('lib/core/theme/') || path.startsWith('lib/l10n/gen/')) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i += 1) {
        if (raw.hasMatch(lines[i]) && !lines[i].contains('// token-ok')) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty, reason: 'Use AppColors, AppTextStyles or the theme (or mark the line // token-ok).');
  });

  test('no blur or hand-drawn shadow outside the theme and the shared widgets', () {
    // Glass look, blur and shadows are written once, in core/widgets, so every card and bar looks the same.
    final raw = RegExp(r'BackdropFilter|ImageFilter\.blur|BoxShadow\(');
    final offenders = <String>[];
    for (final file in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = file.path.replaceAll(r'\', '/');
      final shared = path.startsWith('lib/core/theme/') || path.startsWith('lib/core/widgets/');
      if (!path.endsWith('.dart') || shared) continue;
      final lines = file.readAsLinesSync();
      for (var i = 0; i < lines.length; i += 1) {
        if (raw.hasMatch(lines[i]) && !lines[i].contains('// glass-ok')) offenders.add('$path:${i + 1}');
      }
    }
    expect(offenders, isEmpty, reason: 'Use GlassSurface, GlassBlur or AppShadows (or mark the line // glass-ok).');
  });
}
