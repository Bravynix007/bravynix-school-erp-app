import 'dart:convert';
import 'dart:io';

import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_calendar_style.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

/// The script each translated language is written in. A new language is added here.
final _scripts = <String, RegExp>{
  'hi': RegExp('[\u0900-\u097F]'),
  'kn': RegExp('[\u0C80-\u0CFF]'),
  'te': RegExp('[\u0C00-\u0C7F]'),
};

/// Names, codes and formats that are written in English letters in every language.
const _keptInEnglish = [
  'Bravynix ERP',
  'Chat Buddy',
  'WhatsApp',
  'you@example.com',
  'DD-MM-YYYY',
  'GSTIN',
  'IGCSE',
  'CBSE',
  'ICSE',
  'UPI',
  'IB',
  'ID',
];

final _placeholder = RegExp(r'\{\w+\}');
final _branching = RegExp(r'\{(\w+), (plural|select),');
final _branch = RegExp(r'(=\d+|\b\w+)\{');

Map<String, String> _texts(File file) {
  final arb = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  return {
    for (final MapEntry(:key, :value) in arb.entries)
      if (!key.startsWith('@')) key: value as String,
  };
}

/// What a text is filled with and chooses between, however its words are ordered.
List<String> _shape(String text) => [
  for (final match in _placeholder.allMatches(text)) match[0]!,
  for (final match in _branching.allMatches(text)) '${match[2]} ${match[1]}',
  if (_branching.hasMatch(text))
    for (final match in _branch.allMatches(text)) 'branch ${match[1]}',
]..sort();

/// The `=1{...}` case of each counted text.
Iterable<String> _singulars(String text) sync* {
  for (final match in '=1{'.allMatches(text)) {
    var end = match.end;
    for (var depth = 1; depth > 0; end++) {
      if (text[end] == '{') depth++;
      if (text[end] == '}') depth--;
    }
    yield text.substring(match.end, end - 1);
  }
}

final _digitOne = RegExp(r'(?<!\d)1(?!\d)');

/// The Hindi full stop looks like a 1: straight after a number it reads as one more digit.
final _stopAfterNumber = RegExp(r'(\d|\{\w+\}\}*)।');

final _letter = RegExp(r'\p{L}', unicode: true);

bool _needsNoTranslation(String text) {
  var rest = text.replaceAll(_placeholder, '');
  for (final word in _keptInEnglish) {
    rest = rest.replaceAll(word, '');
  }
  return !rest.contains(_letter);
}

void main() {
  const template = 'app_en.arb';
  final english = _texts(File('lib/l10n/arb/$template'));
  final files = Directory('lib/l10n/arb').listSync().whereType<File>();
  final translations = files.where((file) => !file.path.endsWith(template));

  // Kannada and Hindi count nothing with the word for one, so their `=1` case answers for 0 too.
  test('a counted text writes its count, never the digit 1', () {
    final fixed = [
      for (final file in files)
        for (final MapEntry(:key, :value) in _texts(file).entries)
          if (_singulars(value).any(_digitOne.hasMatch)) '${file.path}: $key',
    ];
    expect(fixed, isEmpty);
  });

  // Names that are told apart only by their words, wherever they are shown together.
  for (final locale in AppLocalizations.supportedLocales) {
    group('in ${locale.languageCode}', () {
      final l10n = lookupAppLocalizations(locale);
      void expectAllDifferent(Iterable<String> texts) => expect(texts.toSet(), hasLength(texts.length));

      test('every day of the attendance calendar has its own name and letters', () {
        expectAllDifferent([for (final status in DayStatus.values) status.label(l10n)]);
        expectAllDifferent([for (final status in DayStatus.values) ?status.mark(l10n)]);
      });

      test('a count of nothing is said as 0', () {
        expect(l10n.attendanceCalendarLegend('', 0), contains('0'));
        expect(l10n.feesOwing(0), contains('0'));
        expect(l10n.importStaffDone(2, 0), allOf(contains('2'), contains('0'), isNot(contains('1'))));
      });

      test('every action on a photo has its own name', () {
        expectAllDifferent([
          l10n.filesAddPhoto,
          l10n.filesChangePhoto,
          l10n.filesRemovePhoto,
          l10n.filesTakePhoto,
          l10n.filesChooseFromGallery,
        ]);
      });
    });
  }

  for (final file in translations) {
    final language = RegExp(r'app_(\w+)\.arb$').firstMatch(file.path)![1]!;

    group('the $language texts', () {
      final texts = _texts(file);

      test('have every English text and no other', () {
        expect(texts.keys.toSet(), english.keys.toSet());
      });

      test('are filled with the same facts and choose between the same cases', () {
        final different = [
          for (final MapEntry(:key, :value) in texts.entries)
            if (_shape(value).join() != _shape(english[key] ?? '').join()) key,
        ];
        expect(different, isEmpty);
      });

      test('never put a full stop where it reads as one more digit', () {
        final read = [
          for (final MapEntry(:key, :value) in texts.entries)
            if (_stopAfterNumber.hasMatch(value)) key,
        ];
        expect(read, isEmpty);
      });

      test('are written in the language, with no English left in place', () {
        final script = _scripts[language]!;
        final left = [
          for (final MapEntry(:key, :value) in texts.entries)
            if (!script.hasMatch(value) && !_needsNoTranslation(value)) key,
        ];
        expect(left, isEmpty);
      });
    });
  }
}
