import 'package:shared_preferences/shared_preferences.dart';

/// The language the app was last shown in by choice, so the sign-in screen opens in it (PRD 11.3). It is only a
/// preference: the account's language wins once signed in.
abstract class LanguageChoiceStore {
  Future<String?> read();
  Future<void> write(String language);
}

class PreferencesLanguageChoiceStore implements LanguageChoiceStore {
  new([SharedPreferencesAsync? preferences]) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'app.language';

  final SharedPreferencesAsync _preferences;

  @override
  Future<String?> read() => _preferences.getString(_key);

  @override
  Future<void> write(String language) => _preferences.setString(_key, language);
}

/// For tests and previews.
class InMemoryLanguageChoiceStore implements LanguageChoiceStore {
  new([this._language]);

  String? _language;

  @override
  Future<String?> read() async => _language;

  @override
  Future<void> write(String language) async => _language = language;
}
