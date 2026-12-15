import 'package:bravynix_school_erp/core/voice/speech_language.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Reads text aloud on the phone.
abstract interface class SpeechSynthesizer {
  /// Reads [text] aloud; it ends when the reading has ended or has been stopped. A phone with no speech engine reads
  /// nothing and says nothing.
  Future<void> speak(String text);

  Future<void> stop();
}

/// The speech engine of the phone, in the language of the text at a slow pace (PRD 7.15: rate 0.5), in a female voice.
/// An iPhone says which of its voices are female; an Android phone does not, so there a voice is taken only when its
/// name says so, and the phone's own voice for the language is used otherwise. A language the phone has no voice for
/// is read in the phone's default way, and nothing is said about it.
class DeviceSpeechSynthesizer implements SpeechSynthesizer {
  new([FlutterTts? tts]) : _tts = tts ?? FlutterTts();

  static const rate = 0.5;

  final FlutterTts _tts;
  Future<void>? _ready;
  List<Map<String, String>>? _voices;

  /// The language the engine is set to now, so it is set again only when the language of the text changes.
  String? _selected;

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
    await _tts.setSpeechRate(rate);
    await _tts.awaitSpeakCompletion(true);
  }

  Future<void> _select(String locale) async {
    if (_selected == locale) return;
    final voice = await _femaleVoice(locale);
    if (voice != null) {
      try {
        await _tts.setVoice(voice);
        _selected = locale;
        return;
      } on PlatformException {
        // The voice cannot be set: the language alone is.
      }
    }
    await _tts.setLanguage(locale);
    _selected = locale;
  }

  Future<Map<String, String>?> _femaleVoice(String locale) async {
    final voices = _voices ??= await _readVoices();
    final wanted = locale.toLowerCase();
    for (final voice in voices) {
      if ((voice['locale'] ?? '').replaceAll('_', '-').toLowerCase() != wanted) continue;
      final said = '${voice['gender']} ${voice['name']}'.toLowerCase();
      // "male" is part of "female": a voice that says male and not female is not taken.
      if (said.contains('female')) return {'name': voice['name']!, 'locale': voice['locale']!};
    }
    return null;
  }

  Future<List<Map<String, String>>> _readVoices() async {
    try {
      final raw = await _tts.getVoices;
      if (raw is! List) return const [];
      return [
        for (final voice in raw)
          if (voice is Map && voice['name'] != null && voice['locale'] != null)
            {for (final entry in voice.entries) '${entry.key}': '${entry.value}'},
      ];
    } on PlatformException {
      return const [];
    }
  }

  @override
  Future<void> speak(String text) async {
    try {
      await _prepare();
      await _select(speechLocaleOfText(text));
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
