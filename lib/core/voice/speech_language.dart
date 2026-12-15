/// The language a text is written in, told from the letters it is written with, for the voice that reads it aloud. An
/// answer comes in the language of the question (PRD 7.15), so the voice has to follow the answer, not the phone.
/// The script says the language only for the Indian scripts that are used for one language each in school (Marathi,
/// written in the Devanagari letters of Hindi, is read in a Hindi voice); text in English letters is Indian English, which
/// also reads Hindi written in English letters well enough.
String speechLocaleOfText(String text) {
  final letters = <String, int>{};
  for (final rune in text.runes) {
    final locale = _localeOfRune(rune);
    if (locale != null) letters.update(locale, (count) => count + 1, ifAbsent: () => 1);
  }
  if (letters.isEmpty) return _englishIndia;
  return letters.entries.reduce((best, next) => next.value > best.value ? next : best).key;
}

const _englishIndia = 'en-IN';

String? _localeOfRune(int rune) {
  if (rune >= 0x0900 && rune <= 0x097F) return 'hi-IN'; // Devanagari
  if (rune >= 0x0980 && rune <= 0x09FF) return 'bn-IN'; // Bengali
  if (rune >= 0x0A00 && rune <= 0x0A7F) return 'pa-IN'; // Gurmukhi
  if (rune >= 0x0A80 && rune <= 0x0AFF) return 'gu-IN'; // Gujarati
  if (rune >= 0x0B80 && rune <= 0x0BFF) return 'ta-IN'; // Tamil
  if (rune >= 0x0C00 && rune <= 0x0C7F) return 'te-IN'; // Telugu
  if (rune >= 0x0C80 && rune <= 0x0CFF) return 'kn-IN'; // Kannada
  if (rune >= 0x0D00 && rune <= 0x0D7F) return 'ml-IN'; // Malayalam
  if (rune >= 0x0600 && rune <= 0x06FF) return 'ur-IN'; // Arabic letters, as Urdu is written
  if ((rune >= 0x41 && rune <= 0x5A) || (rune >= 0x61 && rune <= 0x7A)) return _englishIndia;
  return null;
}

/// The language the phone's recogniser is asked to listen in. A phone cannot tell which language a person is about to
/// speak, so it is the language the person chose for the app (a code such as `hi`) in its Indian form, or any other
/// region of it, when the recogniser has it, and Indian English otherwise (also for English, which is how a student in India usually speaks to
/// it). Null leaves the choice to the recogniser.
String? speechLocaleFor({required String language, required Iterable<String> available}) {
  String normal(String id) => id.replaceAll('_', '-').toLowerCase();
  final chosen = normal(language);
  final code = chosen.split('-').first;
  final ids = available.toList();
  String? find(bool Function(String normalId) test) {
    for (final id in ids) {
      if (test(normal(id))) return id;
    }
    return null;
  }

  if (code != 'en') {
    // Indian first: a phone lists Tamil as ta-IN, ta-LK, ta-SG and ta-MY in no promised order, and a student in India is
    // not to be heard as Sri Lankan.
    final indian = find((id) => id == '$code-in');
    if (indian != null) return indian;
    final sameLanguage = find((id) => id.split('-').first == code);
    if (sameLanguage != null) return sameLanguage;
  }
  return find((id) => id == 'en-in');
}
