import 'dart:async';

import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/features/language/presentation/bloc/language_bloc.dart';
import 'package:bravynix_school_erp/features/language/presentation/language_choice.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/language.dart';
import '../../helpers/pump_app.dart';

const _two = {'en': 'English', 'kn': 'ಕನ್ನಡ'};

void main() {
  late MockLanguageRepository repository;
  late LanguageBloc bloc;

  setUp(() {
    AppSnackbar.debugReset();
    repository = MockLanguageRepository();
    when(() => repository.save(any())).thenAnswer((_) async {});
  });

  // The bloc is made inside the test, so its streams run on the test's clock.
  Future<void> pump(WidgetTester tester, Widget child, {Map<String, String> offered = _two, double textScale = 1}) =>
      tester.pumpAppScaled(
        BlocProvider(
          create: (_) => bloc = languageBloc(offered: offered, repository: repository),
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
        textScale: textScale,
      );

  group('the row on Profile', () {
    testWidgets('is not there while the app has one language', (tester) async {
      await pump(tester, const LanguageMenuTile(), offered: const {'en': 'English'});
      expect(find.byKey(const Key('profile.language')), findsNothing);
    });

    testWidgets('names the language in use, and saves the one chosen', (tester) async {
      await pump(tester, const LanguageMenuTile());
      expect(find.text('Language'), findsOneWidget);
      expect(find.text('English'), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language.option.kn')));
      await tester.pumpAndSettle();

      verify(() => repository.save('kn')).called(1);
      expect(bloc.state.language, 'kn');
      expect(find.text('ಕನ್ನಡ'), findsOneWidget);
    });

    testWidgets('spins while a choice is being saved, and opens no sheet meanwhile', (tester) async {
      final saved = Completer<void>();
      when(() => repository.save(any())).thenAnswer((_) => saved.future);
      await pump(tester, const LanguageMenuTile());
      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language.option.kn')));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const ValueKey('language.option.kn')), findsNothing);

      saved.complete();
      await tester.pumpAndSettle();
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('marks the language in use in the sheet', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const LanguageMenuTile());
      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      expect(
        tester.getSemantics(find.byKey(const ValueKey('language.option.en'))),
        isSemantics(label: 'English', isChecked: true),
      );
      expect(
        tester.getSemantics(find.byKey(const ValueKey('language.option.kn'))),
        isSemantics(label: 'ಕನ್ನಡ', isChecked: false),
      );
      semantics.dispose();
    });

    testWidgets('saves nothing when the sheet is closed without a choice', (tester) async {
      await pump(tester, const LanguageMenuTile());
      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      verifyNever(() => repository.save(any()));
    });

    testWidgets('says why a choice could not be saved', (tester) async {
      when(() => repository.save(any())).thenThrow(const ApiFailure.offline());
      await pump(tester, const LanguageMenuTile());
      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language.option.kn')));
      await tester.pumpAndSettle();

      expect(find.text('No internet. Turn on Wi-Fi or mobile data and try again.'), findsOneWidget);
      expect(bloc.state.language, 'en');
    });

    testWidgets('fits at a large text size', (tester) async {
      await pump(tester, const LanguageMenuTile(), textScale: 2);
      expect(clippedParagraphs(tester), isEmpty);
      await tester.tap(find.byKey(const Key('profile.language')));
      await tester.pumpAndSettle();
      expect(clippedParagraphs(tester), isEmpty);
      expect(tester.takeException(), isNull);
    });
  });

  group('the button of the sign-in screen', () {
    testWidgets('is not there while the app has one language', (tester) async {
      await pump(tester, const LanguageButton(), offered: const {'en': 'English'});
      expect(find.byKey(const Key('login.language')), findsNothing);
    });

    testWidgets('is one button, named for what it chooses and what is chosen', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const LanguageButton());
      expect(
        tester.getSemantics(find.text('English')),
        isSemantics(label: 'Language\nEnglish', isButton: true, hasTapAction: true),
      );
      semantics.dispose();
    });

    testWidgets('shows the language in use and picks another without saving it', (tester) async {
      await pump(tester, const LanguageButton());
      await tester.tap(find.byKey(const Key('login.language')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const ValueKey('language.option.kn')));
      await tester.pumpAndSettle();

      expect(bloc.state.language, 'kn');
      expect(find.text('ಕನ್ನಡ'), findsOneWidget);
      verifyNever(() => repository.save(any()));
    });
  });
}
