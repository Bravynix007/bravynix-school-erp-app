import 'package:shared_preferences/shared_preferences.dart';

/// The language the app was last shown in by choice, so the app opens in it (PRD 11.3). It is only a preference: the
/// account's language wins once signed in, except over one picked on the sign-in screen for that sign-in.
abstract class LanguageChoiceStore {
  Future<String?> read();

  /// Whether the language remembered was picked on the sign-in screen and nobody has signed in since.
  Future<bool> picked();

  Future<void> write(String language, {bool picked = false});
}

class PreferencesLanguageChoiceStore implements LanguageChoiceStore {
  new([SharedPreferencesAsync? preferences]) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'app.language';
  static const _pickedKey = 'app.language.picked';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<bool> picked() async => await _preferences.getBool(_pickedKey) ?? false;

  @override
  Future<void> write(String language, {bool picked = false}) async {
    await _preferences.setString(_key, language);
    await _preferences.setBool(_pickedKey, picked);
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
