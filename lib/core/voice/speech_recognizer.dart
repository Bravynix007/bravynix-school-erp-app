import 'dart:async';

import 'package:bravynix_school_erp/core/voice/speech_language.dart';
import 'package:speech_to_text/speech_recognition_error.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Why the phone could not turn speech into text (PRD 7.15, "Voice errors").
enum VoiceInputProblem {
  /// The person has not allowed the microphone.
  permissionDenied,

  /// The phone has no speech recogniser, or it stopped working.
  unavailable,

  /// The mic was on and nothing was said.
  noSpeech,
}

class VoiceInputException implements Exception {
  const new(this.problem);

  final VoiceInputProblem problem;

  @override
  String toString() => 'VoiceInputException($problem)';
}

/// What has been heard so far: the words of the whole phrase, which grow while the person speaks.
class SpeechHeard {
  const new(this.text, {this.isFinal = false});

  final String text;
  final bool isFinal;
}

/// Turns speech into text on the phone. The phone's own recogniser does the work; nothing is sent to BravyNix until the
/// person sends the written question.
abstract interface class SpeechRecognizer {
  /// Starts listening. The stream gives what is heard, ends when listening ends (the person stopped it, or went quiet)
  /// and fails with a [VoiceInputException] when it cannot listen or heard nothing.
  Stream<SpeechHeard> listen();

  /// Ends listening; the stream gives the last words and closes.
  Future<void> stop();
}

/// The problem an error of the Android or iOS recogniser stands for.
VoiceInputProblem voiceProblemOf(String errorMessage) => switch (errorMessage) {
  'error_no_match' || 'error_speech_timeout' => VoiceInputProblem.noSpeech,
  'error_permission' || 'error_insufficient_permissions' => VoiceInputProblem.permissionDenied,
  _ => VoiceInputProblem.unavailable,
};

/// The recogniser of the phone, through the `speech_to_text` plugin. It listens in the language the person chose for the
/// app when the recogniser has it, and in Indian English otherwise (PRD 7.15).
class DeviceSpeechRecognizer implements SpeechRecognizer {
  new(this._appLanguage, [SpeechToText? speech]) : _speech = speech ?? SpeechToText();

  final SpeechToText _speech;

  /// The language code of the app, read each time the mic is turned on: it follows what the person chose (ME-02).
  final String Function() _appLanguage;
  StreamController<SpeechHeard>? _controller;
  bool _heard = false;

  /// The person tapped stop. It can come before the phone has begun to listen, when there is nothing to stop yet.
  bool _stopAsked = false;

  @override
  Stream<SpeechHeard> listen() {
    final controller = _controller = StreamController<SpeechHeard>();
    _heard = false;
    _stopAsked = false;
    unawaited(_start(controller));
    return controller.stream;
  }

  Future<void> _start(StreamController<SpeechHeard> controller) async {
    try {
      final ready = await _speech.initialize(onError: _onError, onStatus: _onStatus);
      if (!ready) {
        // `false` is a refused microphone, or a phone with no recogniser.
        final allowed = await _speech.hasPermission;
        throw VoiceInputException(allowed ? VoiceInputProblem.unavailable : VoiceInputProblem.permissionDenied);
      }
      final locales = await _speech.locales();
      if (_stopAsked) return _end(controller);
      final locale = speechLocaleFor(language: _appLanguage(), available: locales.map((l) => l.localeId));
      await _speech.listen(
        onResult: _onResult,
        listenOptions: SpeechListenOptions(cancelOnError: true, localeId: locale),
      );
      // Stop came while the phone was starting to listen: it is listening now, so it is stopped now.
      if (_stopAsked) await _speech.stop();
    } on VoiceInputException catch (problem) {
      _fail(controller, problem);
    } on ListenFailedException {
      _fail(controller, const VoiceInputException(VoiceInputProblem.unavailable));
    } on SpeechToTextNotInitializedException {
      _fail(controller, const VoiceInputException(VoiceInputProblem.unavailable));
    }
  }

  void _onResult(SpeechRecognitionResult result) {
    _heard = result.recognizedWords.isNotEmpty;
    _controller?.add(SpeechHeard(result.recognizedWords, isFinal: result.finalResult));
  }

  void _onError(SpeechRecognitionError error) {
    final controller = _controller;
    if (controller == null) return;
    // Going quiet after words is the end of the phrase, and so is a stop with nothing said: neither is a failure.
    if ((_heard || _stopAsked) && voiceProblemOf(error.errorMsg) == VoiceInputProblem.noSpeech) return;
    _fail(controller, VoiceInputException(voiceProblemOf(error.errorMsg)));
  }

  void _onStatus(String status) {
    final controller = _controller;
    if (controller == null || status != SpeechToText.doneStatus) return;
    if (!_heard && !_stopAsked) {
      _fail(controller, const VoiceInputException(VoiceInputProblem.noSpeech));
    } else {
      _end(controller);
    }
  }

  void _fail(StreamController<SpeechHeard> controller, VoiceInputException problem) {
    if (controller.isClosed) return;
    controller.addError(problem);
    _end(controller);
  }

  void _end(StreamController<SpeechHeard> controller) {
    if (_controller == controller) _controller = null;
    if (!controller.isClosed) unawaited(controller.close());
  }

  @override
  Future<void> stop() {
    _stopAsked = true;
    return _speech.stop();
  }
}
