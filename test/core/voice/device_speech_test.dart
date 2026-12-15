import 'dart:async';

import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/core/voice/speech_synthesizer.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

class _MockSpeechToText extends Mock implements SpeechToText;

class _MockFlutterTts extends Mock implements FlutterTts;

SpeechRecognitionResult _heard(String words, {bool isFinal = false}) => SpeechRecognitionResult.init([
  SpeechRecognitionWords(words, null, 0.9),
], isFinal ? ResultType.finalResult : ResultType.partial);

void main() {
  group('the recogniser of the phone', () {
    late _MockSpeechToText speech;
    late DeviceSpeechRecognizer recognizer;
    late SpeechErrorListener onError;
    late SpeechStatusListener onStatus;
    late SpeechResultListener onResult;
    late List<LocaleName> locales;
    SpeechListenOptions? options;
    var listens = 0;
    Completer<bool>? initialize;

    setUp(() {
      speech = _MockSpeechToText();
      recognizer = DeviceSpeechRecognizer(speech);
      locales = [LocaleName('en_US', 'English'), LocaleName('en_IN', 'English (India)')];
      options = null;
      listens = 0;
      initialize = null;
      when(
        () => speech.initialize(
          onError: any(named: 'onError'),
          onStatus: any(named: 'onStatus'),
        ),
      ).thenAnswer((invocation) {
        onError = invocation.namedArguments[#onError] as SpeechErrorListener;
        onStatus = invocation.namedArguments[#onStatus] as SpeechStatusListener;
        return initialize?.future ?? Future.value(true);
      });
      when(() => speech.hasPermission).thenAnswer((_) async => true);
      when(() => speech.locales()).thenAnswer((_) async => locales);
      when(
        () => speech.listen(
          onResult: any(named: 'onResult'),
          listenOptions: any(named: 'listenOptions'),
        ),
      ).thenAnswer(
        (invocation) async {
          listens += 1;
          onResult = invocation.namedArguments[#onResult] as SpeechResultListener;
          options = invocation.namedArguments[#listenOptions] as SpeechListenOptions?;
        },
      );
      when(() => speech.stop()).thenAnswer((_) async {});
    });

    Future<void> settle() => Future<void>.delayed(Duration.zero);

    test('gives the words as they grow, and ends when the phone says it is done', () async {
      final heard = <String>[];
      final done = Completer<void>();
      recognizer.listen().listen((speech) => heard.add(speech.text), onDone: done.complete);
      await settle();
      onResult(_heard('how is'));
      onResult(_heard('how is my attendance', isFinal: true));
      onStatus(SpeechToText.doneStatus);
      await done.future;
      expect(heard, ['how is', 'how is my attendance']);
    });

    test('takes words and then quiet as the end of the phrase, not as a failure', () async {
      final heard = <String>[];
      final done = Completer<void>();
      recognizer.listen().listen((speech) => heard.add(speech.text), onDone: done.complete);
      await settle();
      onResult(_heard('what is a noun'));
      onError(SpeechRecognitionError('error_no_match', true));
      onStatus(SpeechToText.doneStatus);
      await done.future;
      expect(heard, ['what is a noun']);
    });

    test('fails with no speech when the phone is done and nothing was heard', () async {
      final stream = recognizer.listen();
      final result = expectLater(
        stream,
        emitsError(isA<VoiceInputException>().having((e) => e.problem, 'problem', VoiceInputProblem.noSpeech)),
      );
      await settle();
      onStatus(SpeechToText.doneStatus);
      await result;
    });

    test('asks for Indian English when the phone has it, and for its own default when it has not', () async {
      final first = recognizer.listen().listen((_) {});
      await settle();
      expect(options?.localeId, 'en_IN');
      expect(options?.cancelOnError, isTrue);
      await first.cancel();

      locales = [LocaleName('en_US', 'English')];
      final second = recognizer.listen().listen((_) {});
      await settle();
      expect(options?.localeId, isNull);
      await second.cancel();
    });

    for (final (permission, problem) in [
      (false, VoiceInputProblem.permissionDenied),
      (true, VoiceInputProblem.unavailable),
    ]) {
      test('fails as $problem when the phone refuses to start and the microphone permission is $permission', () async {
        when(
          () => speech.initialize(
            onError: any(named: 'onError'),
            onStatus: any(named: 'onStatus'),
          ),
        ).thenAnswer((_) async => false);
        when(() => speech.hasPermission).thenAnswer((_) async => permission);
        await expectLater(
          recognizer.listen(),
          emitsError(isA<VoiceInputException>().having((e) => e.problem, 'problem', problem)),
        );
        verifyNever(
          () => speech.listen(
            onResult: any(named: 'onResult'),
            listenOptions: any(named: 'listenOptions'),
          ),
        );
      });
    }

    test('fails as unavailable when the phone cannot start listening', () async {
      when(
        () => speech.listen(
          onResult: any(named: 'onResult'),
          listenOptions: any(named: 'listenOptions'),
        ),
      ).thenThrow(ListenFailedException('no'));
      await expectLater(
        recognizer.listen(),
        emitsError(isA<VoiceInputException>().having((e) => e.problem, 'problem', VoiceInputProblem.unavailable)),
      );
    });

    test('stop while the phone is still starting up stops it: it never listens, and ends with no failure', () async {
      initialize = Completer<bool>();
      final stream = recognizer.listen();
      final ended = expectLater(stream, emitsDone);
      await settle();
      await recognizer.stop();
      initialize!.complete(true);
      await ended;
      expect(listens, 0);
    });

    test('stop while the phone is fetching its languages also stops it before it listens', () async {
      final slowLocales = Completer<List<LocaleName>>();
      when(() => speech.locales()).thenAnswer((_) => slowLocales.future);
      final ended = expectLater(recognizer.listen(), emitsDone);
      await settle();
      await recognizer.stop();
      slowLocales.complete(locales);
      await ended;
      expect(listens, 0);
    });

    test('stop while the phone is starting to listen stops it once it listens', () async {
      final started = Completer<void>();
      when(
        () => speech.listen(
          onResult: any(named: 'onResult'),
          listenOptions: any(named: 'listenOptions'),
        ),
      ).thenAnswer(
        (_) => started.future,
      );
      recognizer.listen().listen((_) {});
      await settle();
      await recognizer.stop();
      clearInteractions(speech);
      started.complete();
      await settle();
      verify(() => speech.stop()).called(1);
    });

    test('a stop before anything is said ends quietly: no "No speech detected"', () async {
      final result = expectLater(recognizer.listen(), emitsDone);
      await settle();
      await recognizer.stop();
      onError(SpeechRecognitionError('error_no_match', true));
      onStatus(SpeechToText.doneStatus);
      await result;
    });

    test('a stop does not carry over: the next listening that hears nothing fails with no speech', () async {
      final first = expectLater(recognizer.listen(), emitsDone);
      await settle();
      await recognizer.stop();
      onStatus(SpeechToText.doneStatus);
      await first;

      final second = expectLater(
        recognizer.listen(),
        emitsError(isA<VoiceInputException>().having((e) => e.problem, 'problem', VoiceInputProblem.noSpeech)),
      );
      await settle();
      onStatus(SpeechToText.doneStatus);
      await second;
    });
  });

  group('the speaker of the phone', () {
    late _MockFlutterTts tts;
    late DeviceSpeechSynthesizer synthesizer;

    setUp(() {
      tts = _MockFlutterTts();
      synthesizer = DeviceSpeechSynthesizer(tts);
      when(() => tts.setLanguage(any())).thenAnswer((_) async => 1);
      when(() => tts.setSpeechRate(any())).thenAnswer((_) async => 1);
      when(() => tts.awaitSpeakCompletion(any())).thenAnswer((_) async => 1);
      when(() => tts.speak(any())).thenAnswer((_) async => 1);
      when(() => tts.stop()).thenAnswer((_) async => 1);
    });

    test('reads in Indian English at the slow pace, and waits for the reading to end (PRD 7.15)', () async {
      await synthesizer.speak('Plants make food.');
      verify(() => tts.setLanguage('en-IN')).called(1);
      verify(() => tts.setSpeechRate(0.5)).called(1);
      verify(() => tts.awaitSpeakCompletion(true)).called(1);
      verify(() => tts.speak('Plants make food.')).called(1);
    });

    test('sets itself up once for many answers', () async {
      await synthesizer.speak('One');
      await synthesizer.speak('Two');
      verify(() => tts.setLanguage('en-IN')).called(1);
      verify(() => tts.speak(any())).called(2);
    });

    test('says nothing when the phone has no speech engine, and tries to set up again with the next answer', () async {
      var failures = 1;
      when(() => tts.setLanguage(any())).thenAnswer((_) async {
        if (failures-- > 0) throw PlatformException(code: 'no engine');
        return 1;
      });
      await synthesizer.speak('Lost');
      verifyNever(() => tts.speak(any()));
      await synthesizer.speak('Read');
      verify(() => tts.speak('Read')).called(1);
    });

    test('stops the reading, and has nothing to say about an engine that cannot', () async {
      await synthesizer.stop();
      verify(() => tts.stop()).called(1);
      when(() => tts.stop()).thenThrow(PlatformException(code: 'none'));
      await synthesizer.stop();
    });
  });
}
