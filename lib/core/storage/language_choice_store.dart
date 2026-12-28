import 'dart:developer';

import 'package:shared_preferences/shared_preferences.dart';

/// The language the app was last shown in by choice, so the app opens in it (PRD 11.3). It is only a preference: the
/// account's language wins once signed in, except over one picked on the sign-in screen for that sign-in.
abstract class LanguageChoiceStore {
  Future<String?> read();

  /// Whether the language remembered was picked on the sign-in screen and nobody has signed in since.
  Future<bool> picked();

  Future<void> write(String language, {bool picked = false});
}

/// The choice in the phone's preferences. It is read before the first screen, so a phone that cannot read or keep it
/// must not stop the app: it then opens in the phone's own language and remembers nothing.
class PreferencesLanguageChoiceStore implements LanguageChoiceStore {
  new([SharedPreferencesAsync? preferences]) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'app.language';
  static const _pickedKey = 'app.language.picked';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _tried(() => _preferences.getString(_key));

  @override
  Future<bool> picked() async => await _tried(() => _preferences.getBool(_pickedKey)) ?? false;

  @override
  Future<void> write(String language, {bool picked = false}) => _tried(() async {
    await _preferences.setString(_key, language);
    await _preferences.setBool(_pickedKey, picked);
  });

  /// The answer of [work], or null where the preferences fail.
  Future<T?> _tried<T>(Future<T?> Function() work) async {
    try {
      return await work();
    } on Object catch (error, stackTrace) {
      log('The language choice could not be read or kept', name: 'language', error: error, stackTrace: stackTrace);
      return null;
    }
  }
}

/// For tests and previews.
class InMemoryLanguageChoiceStore implements LanguageChoiceStore {
  new([this._language]);

  String? _language;
  bool _picked = false;

  @override
  Future<String?> read() async => _language;

  @override
  Future<bool> picked() async => _picked;

  @override
  Future<void> write(String language, {bool picked = false}) async {
    _language = language;
    _picked = picked;
  }
}
