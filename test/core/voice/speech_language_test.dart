import 'package:bravynix_school_erp/core/voice/speech_language.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('the language an answer is read in', () {
    for (final (text, locale) in [
      ('Plants make food from sunlight.', 'en-IN'),
      ('Paudhe dhoop se khana banate hain.', 'en-IN'),
      ('पौधे धूप से भोजन बनाते हैं।', 'hi-IN'),
      ('গাছ সূর্যের আলো থেকে খাবার তৈরি করে।', 'bn-IN'),
      ('ਪੌਦੇ ਧੁੱਪ ਤੋਂ ਭੋਜਨ ਬਣਾਉਂਦੇ ਹਨ।', 'pa-IN'),
      ('છોડ સૂર્યપ્રકાશમાંથી ખોરાક બનાવે છે.', 'gu-IN'),
      ('செடிகள் சூரிய ஒளியிலிருந்து உணவை உருவாக்குகின்றன.', 'ta-IN'),
      ('మొక్కలు సూర్యకాంతి నుండి ఆహారం తయారు చేస్తాయి.', 'te-IN'),
      ('ಸಸ್ಯಗಳು ಸೂರ್ಯನ ಬೆಳಕಿನಿಂದ ಆಹಾರ ತಯಾರಿಸುತ್ತವೆ.', 'kn-IN'),
      ('സസ്യങ്ങൾ സൂര്യപ്രകാശത്തിൽ നിന്ന് ഭക്ഷണം ഉണ്ടാക്കുന്നു.', 'ml-IN'),
      ('پودے دھوپ سے خوراک بناتے ہیں۔', 'ur-IN'),
    ]) {
      test('$locale for "$text"', () => expect(speechLocaleOfText(text), locale));
    }

    test('is the language that most of the letters belong to, so a few English words do not change it', () {
      expect(speechLocaleOfText('पौधे photosynthesis के द्वारा भोजन बनाते हैं'), 'hi-IN');
      expect(speechLocaleOfText('Hindi में "भोजन" means food'), 'en-IN');
    });

    test('is Indian English for text with no letters', () {
      expect(speechLocaleOfText('12 + 3 = 15'), 'en-IN');
      expect(speechLocaleOfText(''), 'en-IN');
    });
  });

  group('the language the mic listens in', () {
    const available = ['en_US', 'en_IN', 'hi_IN', 'ta_IN', 'bn_BD'];

    test('is the language the person chose, in its own region when the recogniser has it', () {
      expect(speechLocaleFor(language: 'hi-IN', available: available), 'hi_IN');
      expect(speechLocaleFor(language: 'ta_IN', available: available), 'ta_IN');
    });

    test('is found from the bare language code the app keeps', () {
      expect(speechLocaleFor(language: 'hi', available: available), 'hi_IN');
      expect(speechLocaleFor(language: 'ta', available: available), 'ta_IN');
      expect(speechLocaleFor(language: 'en', available: available), 'en_IN');
    });

    test('is the Indian region of the language, whatever order the phone lists its regions in', () {
      expect(speechLocaleFor(language: 'ta', available: const ['ta_LK', 'ta_SG', 'ta_IN']), 'ta_IN');
      expect(speechLocaleFor(language: 'ta', available: const ['ta_IN', 'ta_LK']), 'ta_IN');
      expect(speechLocaleFor(language: 'ta', available: const ['ta_LK', 'en_IN']), 'ta_LK');
    });

    test('is another region of the chosen language when its own is missing', () {
      expect(speechLocaleFor(language: 'bn-IN', available: available), 'bn_BD');
    });

    test('is Indian English for English, whatever its region', () {
      expect(speechLocaleFor(language: 'en-US', available: available), 'en_IN');
      expect(speechLocaleFor(language: 'en-GB', available: available), 'en_IN');
    });

    test('is Indian English when the recogniser has not the chosen language', () {
      expect(speechLocaleFor(language: 'or-IN', available: available), 'en_IN');
    });

    test('is left to the recogniser when it has neither', () {
      expect(speechLocaleFor(language: 'or-IN', available: const ['en_US', 'de_DE']), isNull);
      expect(speechLocaleFor(language: 'hi-IN', available: const []), isNull);
    });
  });
}
