import 'dart:async';

import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/core/voice/speech_synthesizer.dart';

/// A recogniser that the test speaks into: [say] gives words, [finish] ends the listening, [fail] ends it with a problem.
class FakeSpeechRecognizer implements SpeechRecognizer {
  StreamController<SpeechHeard>? _controller;
  int listens = 0;
  int stops = 0;

  bool get isListening => _controller != null && !_controller!.isClosed;

  @override
  Stream<SpeechHeard> listen() {
    listens += 1;
    return (_controller = StreamController<SpeechHeard>()).stream;
  }

  void say(String text, {bool isFinal = false}) => _controller!.add(SpeechHeard(text, isFinal: isFinal));

  Future<void> finish() => _controller!.close();

  Future<void> fail(VoiceInputProblem problem) async {
    _controller!.addError(VoiceInputException(problem));
    await _controller!.close();
  }

  /// The person taps the mic again: what was heard stands and the listening ends.
  @override
  Future<void> stop() async {
    stops += 1;
    if (isListening) await _controller!.close();
  }
}

/// A speaker that writes down what it was asked to read.
class FakeSpeechSynthesizer implements SpeechSynthesizer {
  final List<String> spoken = [];
  int stops = 0;

  /// When set, a stop does not end until it is completed: the phone is slow to stop reading.
  Completer<void>? holdStop;

  @override
  Future<void> speak(String text) async => spoken.add(text);

  @override
  Future<void> stop() async {
    stops += 1;
    await holdStop?.future;
  }
}
