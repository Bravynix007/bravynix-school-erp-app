import 'dart:io';

import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:flutter/services.dart';

/// Loads the app's own typeface into the test, which otherwise draws every glyph a full em wide (Ahem): for a test of
/// where a layout breaks, which depends on how wide the real words are.
Future<void> loadAppFont() async {
  final loader = FontLoader(AppTextStyles.family);
  for (final weight in [400, 500, 600, 700]) {
    final bytes = File('assets/fonts/plus_jakarta_sans/PlusJakartaSans-$weight.ttf').readAsBytesSync();
    loader.addFont(Future.value(ByteData.view(bytes.buffer)));
  }
  await loader.load();
}
