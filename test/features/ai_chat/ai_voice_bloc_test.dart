import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/storage/speaker_choice_store.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_voice_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/voice.dart';

void main() {
  late FakeSpeechRecognizer recognizer;
  late FakeSpeechSynthesizer synthesizer;
  late InMemorySpeakerChoiceStore choice;

  setUp(() {
    recognizer = FakeSpeechRecognizer();
    synthesizer = FakeSpeechSynthesizer();
    choice = InMemorySpeakerChoiceStore();
  });

  AiVoiceBloc bloc() => AiVoiceBloc(recognizer, synthesizer, choice);

  Future<void> settle() => Future<void>.delayed(Duration.zero);

  group('the speaker', () {
    blocTest<AiVoiceBloc, AiVoiceState>(
      'reads the phone’s memory of it when the screen opens',
      setUp: () => choice.write(on: false),
      build: bloc,
      act: (b) => b.add(const AiVoiceStarted()),
      expect: () => [const AiVoiceState(speakerOn: false)],
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'is on the first time, and the answers are read aloud',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceStarted());
        await settle();
        b.add(const AiVoiceAnswered('Plants make food.'));
      },
      expect: () => [const AiVoiceState()],
      verify: (_) => expect(synthesizer.spoken, ['Plants make food.']),
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'turned off, stops the reading, keeps quiet and is remembered',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceSpeakerToggled());
        await settle();
        b.add(const AiVoiceAnswered('Not read'));
      },
      expect: () => [const AiVoiceState(speakerOn: false)],
      verify: (_) async {
        // Once for turning the voice off, and once more as the test closes the screen.
        expect(synthesizer.stops, 2);
        expect(synthesizer.spoken, isEmpty);
        expect(await choice.read(), isFalse);
      },
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'turned on again, is remembered and reads the next answer',
      setUp: () => choice.write(on: false),
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceStarted());
        await settle();
        b.add(const AiVoiceSpeakerToggled());
        await settle();
        b.add(const AiVoiceAnswered('Read'));
      },
      verify: (_) async {
        expect(await choice.read(), isTrue);
        expect(synthesizer.spoken, ['Read']);
      },
    );
  });

  group('a new question', () {
    blocTest<AiVoiceBloc, AiVoiceState>(
      'cuts short the reading of the answer before it',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceAnswered('Long answer.'));
        await settle();
        b.add(const AiVoiceQuestionSent());
        await settle();
      },
      verify: (_) {
        // Once for the question, and once more as the test closes the screen.
        expect(synthesizer.stops, 2);
        expect(synthesizer.spoken, ['Long answer.']);
      },
    );
  });

  group('the mic', () {
    blocTest<AiVoiceBloc, AiVoiceState>(
      'one tap starts listening, the words come as they are said, and one tap stops it',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceMicToggled());
        await settle();
        recognizer
          ..say('How is')
          ..say('How is my attendance', isFinal: true);
        await settle();
        b.add(const AiVoiceMicToggled());
        await settle();
      },
      expect: () => [
        const AiVoiceState(listening: true),
        const AiVoiceState(listening: true, heard: 'How is'),
        const AiVoiceState(listening: true, heard: 'How is my attendance'),
        const AiVoiceState(heard: 'How is my attendance'),
      ],
      verify: (_) {
        expect(recognizer.listens, 1);
        // Once for the tap, and once more as the test closes the screen.
        expect(recognizer.stops, 2);
      },
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'stops the reading before it listens, so the mic does not hear the answer',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceMicToggled());
        await settle();
      },
      // Once before listening, and once more as the test closes the screen.
      verify: (_) => expect(synthesizer.stops, 2),
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'a stop that comes while the reading is still being stopped never starts the listening',
      setUp: () => synthesizer.holdStop = Completer<void>(),
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceMicToggled());
        await settle();
        b.add(const AiVoiceMicToggled());
        await settle();
        synthesizer.holdStop!.complete();
        await settle();
      },
      expect: () => [const AiVoiceState(listening: true), const AiVoiceState()],
      verify: (_) => expect(recognizer.listens, 0),
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'an answer that comes while the mic is on is not read',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceMicToggled());
        await settle();
        b.add(const AiVoiceAnswered('Not now'));
        await settle();
      },
      verify: (_) => expect(synthesizer.spoken, isEmpty),
    );

    for (final problem in VoiceInputProblem.values) {
      blocTest<AiVoiceBloc, AiVoiceState>(
        'says $problem and stops listening',
        build: bloc,
        act: (b) async {
          b.add(const AiVoiceMicToggled());
          await settle();
          await recognizer.fail(problem);
          await settle();
        },
        expect: () => [const AiVoiceState(listening: true), AiVoiceState(problem: problem)],
      );
    }

    blocTest<AiVoiceBloc, AiVoiceState>(
      'forgets the problem when the mic is tapped again',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceMicToggled());
        await settle();
        await recognizer.fail(VoiceInputProblem.noSpeech);
        await settle();
        b.add(const AiVoiceMicToggled());
        await settle();
        await recognizer.finish();
        await settle();
      },
      expect: () => [
        const AiVoiceState(listening: true),
        const AiVoiceState(problem: VoiceInputProblem.noSpeech),
        const AiVoiceState(listening: true),
        const AiVoiceState(),
      ],
    );

    blocTest<AiVoiceBloc, AiVoiceState>(
      'a recogniser that stops by itself after the words ends the listening and keeps them',
      build: bloc,
      act: (b) async {
        b.add(const AiVoiceMicToggled());
        await settle();
        recognizer.say('When is the next exam', isFinal: true);
        await settle();
        await recognizer.finish();
        await settle();
      },
      expect: () => [
        const AiVoiceState(listening: true),
        const AiVoiceState(listening: true, heard: 'When is the next exam'),
        const AiVoiceState(heard: 'When is the next exam'),
      ],
    );
  });

  test('closing the screen stops the listening and the reading', () async {
    final b = bloc();
    await b.close();
    expect(recognizer.stops, 1);
    expect(synthesizer.stops, 1);
  });
}
