import 'package:bravynix_school_erp/core/storage/language_choice_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  test('remembers the language in the preferences, and reads nothing before one was chosen', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final preferences = SharedPreferencesAsync();
    final store = PreferencesLanguageChoiceStore(preferences);
    expect(await store.read(), isNull);
    await store.write('kn');
    expect(await PreferencesLanguageChoiceStore(SharedPreferencesAsync()).read(), 'kn');
    // The name it is kept under: changing it would forget every phone's language.
    expect(await preferences.getString('app.language'), 'kn');
  });

  test('remembers a pick until the next write that is not one', () async {
    SharedPreferencesAsyncPlatform.instance = InMemorySharedPreferencesAsync.empty();
    final store = PreferencesLanguageChoiceStore();
    expect(await store.picked(), isFalse);
    await store.write('kn', picked: true);
    expect(await PreferencesLanguageChoiceStore().picked(), isTrue);
    await store.write('kn');
    expect(await store.picked(), isFalse);
  });

  test('the in-memory store remembers the last language written', () async {
    final store = InMemoryLanguageChoiceStore();
    expect(await store.read(), isNull);
    await store.write('hi', picked: true);
    expect(await store.picked(), isTrue);
    await store.write('kn');
    expect(await store.read(), 'kn');
    expect(await store.picked(), isFalse);
  });
}
