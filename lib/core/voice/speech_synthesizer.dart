import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud on the phone.
abstract interface class SpeechSynthesizer {
  /// Reads [text] aloud; it ends when the reading has ended or has been stopped. A phone with no speech engine reads
  /// nothing and says nothing.
  Future<void> speak(String text);

  Future<void> stop();
}

/// The speech engine of the phone, in an Indian English voice at a slow pace (PRD 7.15: en-IN, rate 0.5).
class DeviceSpeechSynthesizer implements SpeechSynthesizer {
  new([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  static const language = 'en-IN';
  static const rate = 0.5;

  final FlutterTts _tts;
  Future<void>? _ready;

  /// The set-up is done once; one that failed is tried again with the next answer.
  Future<void> _prepare() async {
    try {
      await (_ready ??= _setUp());
    } on Object {
      _ready = null;
      rethrow;
    }
  }

  Future<void> _setUp() async {
    await _tts.setLanguage(language);
    await _tts.setSpeechRate(rate);
    await _tts.awaitSpeakCompletion(true);
  }

  @override
  Future<void> speak(String text) async {
    try {
      await _prepare();
      await _tts.speak(text);
    } on PlatformException {
      // No engine, or the engine failed: the answer is on the screen anyway.
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _tts.stop();
    } on PlatformException {
      // Nothing to stop.
    }
  }
}
