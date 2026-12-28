import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const two = {'en': 'English', 'kn': 'ಕನ್ನಡ'};

  test('offers the languages the app has texts in, each by the name it gives itself', () {
    expect(AppLanguage().offered, {'en': 'English', 'hi': 'हिन्दी', 'kn': 'ಕನ್ನಡ', 'te': 'తెలుగు'});
  });

  test('starts in the given language when the app offers it, else in English', () {
    expect(AppLanguage(initial: 'kn', offered: two).value, 'kn');
    expect(AppLanguage(initial: 'ta', offered: two).value, 'en');
  });

  test('takes a language it offers, and shows English for one it does not', () {
    final language = AppLanguage(initial: 'en', offered: two)..use('kn');
    expect(language.value, 'kn');
    language.use('mr');
    expect(language.value, 'en');
  });
}
