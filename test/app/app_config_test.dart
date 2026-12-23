import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the API must use HTTPS', () {
    expect(const AppConfig(apiBaseUrl: 'http://api.bravynix.in/v1').validate, throwsStateError);
  });

  test('the base URL must end in /v1', () {
    expect(const AppConfig(apiBaseUrl: 'https://api.bravynix.in').validate, throwsStateError);
  });

  group('resolve (review A8)', () {
    test('a build without a config file refuses to start', () {
      expect(() => AppConfig.resolve(''), throwsStateError);
    });

    test('a plain HTTP URL refuses to start', () {
      expect(() => AppConfig.resolve('http://api.bravynix.in/v1'), throwsStateError);
    });

    test('a valid URL resolves', () {
      expect(
        AppConfig.resolve('https://api.bravynix.in/v1'),
        const AppConfig(apiBaseUrl: 'https://api.bravynix.in/v1'),
      );
    });
  });
}
