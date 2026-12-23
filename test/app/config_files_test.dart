import 'dart:convert';
import 'dart:io';

import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

/// The config file every build uses (re-review R-A5).
void main() {
  test('config/prod.json is a valid release config', () {
    final config = jsonDecode(File('config/prod.json').readAsStringSync()) as Map<String, dynamic>;
    expect(config.keys, ['API_BASE_URL']);
    expect(AppConfig.resolve(config['API_BASE_URL'] as String), isA<AppConfig>());
  });
}
