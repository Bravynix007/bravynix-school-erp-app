import 'package:shared_preferences/shared_preferences.dart';

/// Whether Chat Buddy reads its answers aloud. The phone remembers the person's choice (PRD 7.15); the first time the
/// voice is on.
abstract class SpeakerChoiceStore {
  Future<bool> read();
  Future<void> write({required bool on});
}

class PreferencesSpeakerChoiceStore implements SpeakerChoiceStore {
  new([SharedPreferencesAsync? preferences]) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'chat.speaker_on';

  final SharedPreferencesAsync _preferences;

  @override
  Future<bool> read() async => await _preferences.getBool(_key) ?? true;

  @override
  Future<void> write({required bool on}) => _preferences.setBool(_key, on);
}

/// For tests and previews.
class InMemorySpeakerChoiceStore implements SpeakerChoiceStore {
  bool _on = true;

  @override
  Future<bool> read() async => _on;

  @override
  Future<void> write({required bool on}) async => _on = on;
}
