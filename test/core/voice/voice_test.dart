import 'package:bravynix_school_erp/core/storage/speaker_choice_store.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  group('the problem an error of the recogniser stands for', () {
    for (final (message, problem) in [
      ('error_no_match', VoiceInputProblem.noSpeech),
      ('error_speech_timeout', VoiceInputProblem.noSpeech),
      ('error_permission', VoiceInputProblem.permissionDenied),
      ('error_insufficient_permissions', VoiceInputProblem.permissionDenied),
      ('error_network', VoiceInputProblem.unavailable),
      ('error_client', VoiceInputProblem.unavailable),
      ('something new', VoiceInputProblem.unavailable),
    ]) {
      test('$message is $problem', () => expect(voiceProblemOf(message), problem));
    }
  });

  group('the speaker choice', () {
    setUp(() => SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty());

    test('is on until the person turns it off, and the phone remembers it', () async {
      final store = PreferencesSpeakerChoiceStore();
      expect(await store.read(), isTrue);
      await store.write(on: false);
      expect(await PreferencesSpeakerChoiceStore().read(), isFalse);
      await store.write(on: true);
      expect(await PreferencesSpeakerChoiceStore().read(), isTrue);
    });
  });
}
