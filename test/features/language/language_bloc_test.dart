import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/l10n/app_language.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/language_choice_store.dart';
import 'package:bravynix_school_erp/features/language/domain/language_repository.dart';
import 'package:bravynix_school_erp/features/language/presentation/bloc/language_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockRepository extends Mock implements LanguageRepository;

const _offered = {'en': 'English', 'kn': 'ಕನ್ನಡ', 'hi': 'हिन्दी'};
const _offline = ApiFailure.offline();

/// A phone whose memory answers only when told to.
class _SlowStore extends InMemoryLanguageChoiceStore {
  new([super._language]);

  final _answered = Completer<void>();

  void answer() => _answered.complete();

  @override
  Future<String?> read() async {
    final held = await super.read();
    await _answered.future;
    return held;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockRepository repository;
  late InMemoryLanguageChoiceStore choice;
  late AppLanguage language;

  setUp(() {
    repository = _MockRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
    choice = InMemoryLanguageChoiceStore();
    language = AppLanguage(initial: 'en', offered: _offered);
  });

  LanguageBloc build() => LanguageBloc(language, choice, repository);

  /// Adds [events] one after another, letting each finish, and gives the bloc back.
  Future<LanguageBloc> run(List<LanguageEvent> events) async {
    final bloc = build();
    addTearDown(bloc.close);
    for (final event in events) {
      bloc.add(event);
      await pumpEventQueue();
    }
    return bloc;
  }

  test('starts with what the app is showing and offers', () {
    final bloc = build();
    expect(bloc.state.language, 'en');
    expect(bloc.state.offered, _offered);
    expect(bloc.state.offersChoice, isTrue);
  });

  test('opens in the language shown last', () async {
    choice = InMemoryLanguageChoiceStore('kn');
    final bloc = await run(const [LanguageStarted()]);
    expect(bloc.state.language, 'kn');
    expect(language.value, 'kn');
  });

  group('while the phone’s memory is still being read', () {
    late _SlowStore slow;

    setUp(() => slow = _SlowStore('kn'));

    /// The bloc as the app makes it, with [event] heard before the memory has answered.
    Future<LanguageBloc> during(LanguageEvent event) async {
      choice = slow;
      final bloc = build()
        ..add(const LanguageStarted())
        ..add(event);
      addTearDown(bloc.close);
      await pumpEventQueue();
      slow.answer();
      await pumpEventQueue();
      return bloc;
    }

    test('a language picked keeps its place, and is what the account is given', () async {
      final bloc = await during(const LanguagePicked('hi'));
      bloc.add(const LanguageSignedIn('en'));
      await pumpEventQueue();
      expect(bloc.state.language, 'hi');
      verify(() => repository.save('hi')).called(1);
    });

    test('an account’s language is not undone by the one remembered', () async {
      final bloc = await during(const LanguageRestored('hi'));
      expect(bloc.state.language, 'hi');
      expect(await choice.read(), 'hi');
    });
  });

  test('shows and remembers a language picked on the sign-in screen, saving nothing yet', () async {
    final bloc = await run(const [LanguagePicked('kn')]);
    expect(bloc.state.language, 'kn');
    expect(await choice.read(), 'kn');
    verifyNever(() => repository.save(any()));
  });

  group('signing in', () {
    test('gives an account that holds English the language shown while signing in', () async {
      language.use('kn');
      final bloc = await run(const [LanguageSignedIn('en')]);
      verify(() => repository.save('kn')).called(1);
      expect(bloc.state.language, 'kn');
      expect(await choice.read(), 'kn');
    });

    test('follows the language an account has chosen', () async {
      final bloc = await run(const [LanguageSignedIn('hi')]);
      verifyNever(() => repository.save(any()));
      expect(bloc.state.language, 'hi');
      expect(await choice.read(), 'hi');
    });

    test('gives the account the language picked on this sign-in screen', () async {
      final bloc = await run(const [LanguagePicked('kn'), LanguagePicked('en'), LanguageSignedIn('hi')]);
      verify(() => repository.save('en')).called(1);
      expect(bloc.state.language, 'en');
    });

    test('forgets the pick once signed in, so the next person’s account is followed', () async {
      final bloc = await run(const [LanguagePicked('kn'), LanguageSignedIn('en'), LanguageSignedIn('hi')]);
      verify(() => repository.save('kn')).called(1);
      verifyNoMoreInteractions(repository);
      expect(bloc.state.language, 'hi');
    });

    test('saves nothing when the account already holds the language shown', () async {
      language.use('kn');
      await run(const [LanguageSignedIn('kn')]);
      verifyNever(() => repository.save(any()));
    });

    test('shows that the account is being told, and takes a choice made meanwhile after it', () async {
      final first = Completer<void>();
      when(() => repository.save('kn')).thenAnswer((_) => first.future);
      language.use('kn');
      final bloc = build();
      addTearDown(bloc.close);
      bloc.add(const LanguageSignedIn('en'));
      await pumpEventQueue();
      expect(bloc.state.saving, isTrue);

      bloc.add(const LanguageChosen('hi'));
      await pumpEventQueue();
      verifyNever(() => repository.save('hi'));
      first.complete();
      await pumpEventQueue();

      verifyInOrder([() => repository.save('kn'), () => repository.save('hi')]);
      expect(bloc.state.language, 'hi');
      expect(bloc.state.saving, isFalse);
      expect(await choice.read(), 'hi');
    });

    test('saves the language on screen when it is chosen after the account could not be told', () async {
      when(() => repository.save(any())).thenThrow(_offline);
      language.use('kn');
      final bloc = await run(const [LanguageSignedIn('en')]);
      when(() => repository.save(any())).thenAnswer((_) async {});
      clearInteractions(repository);

      bloc.add(const LanguageChosen('kn'));
      await pumpEventQueue();

      verify(() => repository.save('kn')).called(1);
      expect(await choice.read(), 'kn');
    });

    test('keeps the language on screen when the account cannot be told', () async {
      when(() => repository.save(any())).thenThrow(_offline);
      language.use('kn');
      final bloc = await run(const [LanguageSignedIn('en')]);
      expect(bloc.state.language, 'kn');
      expect(bloc.state.failure, isNull);
      expect(bloc.state.saving, isFalse);
    });
  });

  group('a restored session', () {
    test('follows the account', () async {
      language.use('kn');
      final bloc = await run(const [LanguageRestored('en')]);
      expect(bloc.state.language, 'en');
      verifyNever(() => repository.save(any()));
    });

    test('shows English for a language the app has no texts in, and remembers what it had', () async {
      choice = InMemoryLanguageChoiceStore('kn');
      final bloc = await run(const [LanguageRestored('ta')]);
      expect(bloc.state.language, 'en');
      expect(await choice.read(), 'kn');
    });
  });

  group('choosing on Profile', () {
    blocTest<LanguageBloc, LanguageState>(
      'saves the language, then shows it',
      build: build,
      act: (bloc) => bloc.add(const LanguageChosen('kn')),
      expect: () => const [
        LanguageState(language: 'en', offered: _offered, saving: true),
        LanguageState(language: 'kn', offered: _offered),
      ],
      verify: (_) async {
        verify(() => repository.save('kn')).called(1);
        expect(await choice.read(), 'kn');
      },
    );

    blocTest<LanguageBloc, LanguageState>(
      'keeps the old language and says why when it cannot be saved',
      setUp: () => when(() => repository.save(any())).thenThrow(_offline),
      build: build,
      act: (bloc) => bloc.add(const LanguageChosen('kn')),
      expect: () => const [
        LanguageState(language: 'en', offered: _offered, saving: true),
        LanguageState(language: 'en', offered: _offered, failure: _offline),
      ],
      verify: (_) => expect(language.value, 'en'),
    );

    blocTest<LanguageBloc, LanguageState>(
      'does nothing for the language the account holds and the app shows',
      build: build,
      act: (bloc) => bloc
        ..add(const LanguageRestored('en'))
        ..add(const LanguageChosen('en')),
      expect: () => const [LanguageState(language: 'en', offered: _offered)],
      verify: (_) => verifyNever(() => repository.save(any())),
    );

    test('saves each change back and forth, comparing with what the account holds now', () async {
      await run(const [LanguageRestored('en'), LanguageChosen('kn'), LanguageChosen('en')]);
      verifyInOrder([() => repository.save('kn'), () => repository.save('en')]);
    });

    test('compares with the account signed in now, not the one before', () async {
      await run(const [LanguageRestored('hi'), LanguageSignedIn('kn'), LanguageChosen('hi')]);
      verify(() => repository.save('hi')).called(1);
      verifyNoMoreInteractions(repository);
    });

    test('saves English for an account whose language the app has no texts in', () async {
      await run(const [LanguageRestored('ta'), LanguageChosen('en')]);
      verify(() => repository.save('en')).called(1);
    });

    test('takes a second choice after the first is saved, and ends on it', () async {
      final first = Completer<void>();
      when(() => repository.save('kn')).thenAnswer((_) => first.future);
      final bloc = build();
      addTearDown(bloc.close);
      bloc
        ..add(const LanguageChosen('kn'))
        ..add(const LanguageChosen('hi'));
      await pumpEventQueue();
      first.complete();
      await pumpEventQueue();

      verifyInOrder([() => repository.save('kn'), () => repository.save('hi')]);
      expect(bloc.state.language, 'hi');
    });
  });
}
