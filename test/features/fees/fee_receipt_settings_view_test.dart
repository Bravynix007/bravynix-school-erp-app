import 'dart:math';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_receipt_settings_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_receipt_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/fee_receipt.dart';
import '../../helpers/pump_app.dart';

class _MockBloc extends MockBloc<FeeReceiptSettingsEvent, FeeReceiptSettingsState> implements FeeReceiptSettingsBloc;

ApiFailure _failure(int status, String code, {List<FieldError> fields = const []}) =>
    ApiFailure(statusCode: status, code: code, message: 'server words', fieldErrors: fields);

FeeReceiptSettings _settings({
  FeeReceiptChoice choice = const FeeReceiptChoice(showLogo: true, showAddress: true, showPhone: true),
  FeeReceiptProfile profile = receiptProfile,
  int version = 2,
}) => FeeReceiptSettings(version: version, choice: choice, profile: profile);

void main() {
  late _MockBloc bloc;
  setUpAll(() => registerFallbackValue(const FeeReceiptSettingsRequested()));
  setUp(() {
    bloc = _MockBloc();
    AppSnackbar.debugReset();
  });

  Future<void> pump(
    WidgetTester tester,
    FeeReceiptSettingsState state, {
    double textScale = 1,
    Size size = const Size(400, 1400),
  }) {
    when(() => bloc.state).thenReturn(state);
    return tester.pumpAppScaled(
      BlocProvider<FeeReceiptSettingsBloc>.value(
        value: bloc,
        child: const FeeReceiptSettingsView(schoolName: 'Sri Vidya High School'),
      ),
      textScale: textScale,
      size: size,
    );
  }

  Finder inputOf(String key) => find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField));
  String textOf(WidgetTester tester, String key) => tester.widget<TextField>(inputOf(key)).controller!.text;
  AppButton button(WidgetTester tester, String key) => tester.widget<AppButton>(find.byKey(Key(key)));

  Object submitted() => verify(() => bloc.add(captureAny())).captured.single as Object;

  testWidgets('shows skeletons while it reads', (tester) async {
    await pump(tester, const FeeReceiptSettingsLoading());
    expect(find.byType(SkeletonCards), findsOneWidget);
  });

  testWidgets('a failed read offers Try again', (tester) async {
    await pump(tester, FeeReceiptSettingsFailed(_failure(500, 'INTERNAL')));
    await tester.tap(find.text('Try again'));
    expect(submitted(), const FeeReceiptSettingsRequested());
  });

  testWidgets('a refused read offers none', (tester) async {
    await pump(tester, FeeReceiptSettingsFailed(_failure(403, 'FORBIDDEN')));
    expect(find.byKey(const Key('feeReceipt.forbidden')), findsOneWidget);
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('starts from the profile: the logo, its address and its number', (tester) async {
    await pump(tester, FeeReceiptSettingsOpen(_settings()));
    expect(find.byType(LogoAvatar), findsOneWidget);
    expect(textOf(tester, 'feeReceipt.address'), receiptProfile.address);
    expect(textOf(tester, 'feeReceipt.phone'), receiptProfile.phone);
    expect(find.text("Empty uses the profile's address."), findsOneWidget);
    expect(find.text("Empty uses the profile's number."), findsOneWidget);
  });

  testWidgets('a saved line of its own is shown instead of the profile', (tester) async {
    await pump(
      tester,
      FeeReceiptSettingsOpen(
        _settings(
          choice: const FeeReceiptChoice(
            showLogo: false,
            showAddress: true,
            showPhone: true,
            address: 'Temple Road',
            phone: '080 0000 0000',
          ),
        ),
      ),
    );
    expect(textOf(tester, 'feeReceipt.address'), 'Temple Road');
    expect(textOf(tester, 'feeReceipt.phone'), '080 0000 0000');
  });

  testWidgets('says what the profile lacks', (tester) async {
    await pump(tester, FeeReceiptSettingsOpen(_settings(profile: const FeeReceiptProfile())));
    expect(find.text('The school profile has no logo. Add one there to print it.'), findsOneWidget);
    // Under the address and under the phone number.
    expect(find.text('None in the profile. Type one here.'), findsNWidgets(2));
    expect(textOf(tester, 'feeReceipt.address'), isEmpty);
    expect(find.byType(LogoAvatar), findsNothing);
  });

  testWidgets('says a logo a receipt cannot draw', (tester) async {
    await pump(
      tester,
      FeeReceiptSettingsOpen(
        _settings(profile: const FeeReceiptProfile(logoUrl: 'https://files.example.com/public/logo.webp')),
      ),
    );
    expect(find.byKey(const Key('feeReceipt.logoNotPrintable')), findsOneWidget);
    expect(find.byType(LogoAvatar), findsNothing);
  });

  testWidgets('a line switched off hides its field, and Save sends what is held', (tester) async {
    await pump(tester, FeeReceiptSettingsOpen(_settings()));
    await tester.tap(find.byKey(const Key('feeReceipt.showPhone')));
    await tester.tap(find.byKey(const Key('feeReceipt.showLogo')));
    await tester.pump();
    expect(find.byKey(const Key('feeReceipt.phone')), findsNothing);
    await tester.enterText(inputOf('feeReceipt.address'), 'Temple Road');

    await tester.tap(find.byKey(const Key('feeReceipt.save')));
    expect(
      submitted(),
      FeeReceiptSettingsSubmitted(
        FeeReceiptInput(
          showLogo: false,
          showAddress: true,
          address: 'Temple Road',
          showPhone: false,
          phone: receiptProfile.phone!,
        ),
      ),
    );
  });

  testWidgets('Preview receipt sends what is held', (tester) async {
    await pump(tester, FeeReceiptSettingsOpen(_settings()));
    await tester.tap(find.byKey(const Key('feeReceipt.preview')));
    expect(submitted(), isA<FeeReceiptPreviewRequested>());
  });

  for (final (action, busy, other) in const [
    (FeeReceiptAction.saving, 'feeReceipt.save', 'feeReceipt.preview'),
    (FeeReceiptAction.previewing, 'feeReceipt.preview', 'feeReceipt.save'),
  ]) {
    testWidgets('while ${action.name} its button spins and nothing else can be pressed', (tester) async {
      await pump(tester, FeeReceiptSettingsOpen(_settings(), busy: action));
      expect(button(tester, busy).loading, isTrue);
      expect(button(tester, other).loading, isFalse);
      expect(button(tester, other).onPressed, isNull);
      await tester.tap(find.byKey(const Key('feeReceipt.showLogo')));
      verifyNever(() => bloc.add(any()));
    });
  }

  testWidgets('a refused line is said under its field, in the screen’s words', (tester) async {
    await pump(
      tester,
      FeeReceiptSettingsOpen(
        _settings(),
        failure: _failure(
          400,
          'VALIDATION_FAILED',
          fields: const [
            FieldError(field: 'address', code: 'INVALID_VALUE', message: 'server words'),
            FieldError(field: 'phone', code: 'INVALID_FORMAT', message: 'server words'),
          ],
        ),
      ),
    );
    expect(find.text("A receipt can't print some of these characters, such as emoji."), findsOneWidget);
    expect(find.text('Use 6 to 20 digits. Spaces, brackets, hyphens and a + at the start are fine.'), findsOneWidget);
    expect(find.byKey(const Key('feeReceipt.error')), findsNothing);
  });

  testWidgets('a refusal about a line that is switched off is said by the buttons', (tester) async {
    await pump(
      tester,
      FeeReceiptSettingsOpen(
        _settings(choice: const FeeReceiptChoice(showLogo: true, showAddress: false, showPhone: false)),
        failure: _failure(
          400,
          'VALIDATION_FAILED',
          fields: const [FieldError(field: 'address', code: 'INVALID_VALUE', message: 'server words')],
        ),
      ),
    );
    expect(find.byKey(const Key('feeReceipt.error')), findsOneWidget);
  });

  testWidgets('after someone else saved, the screen offers to read again', (tester) async {
    await pump(tester, FeeReceiptSettingsOpen(_settings(), failure: _failure(409, 'VERSION_CONFLICT')));
    expect(find.text('Someone else changed this. Your changes were not saved.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('feeReceipt.reload')));
    expect(submitted(), const FeeReceiptSettingsRequested());
  });

  testWidgets('any other refusal is said without a Reload', (tester) async {
    await pump(tester, FeeReceiptSettingsOpen(_settings(), failure: _failure(404, 'NOT_FOUND')));
    expect(find.textContaining('This Institution could not be found.'), findsOneWidget);
    expect(find.byKey(const Key('feeReceipt.reload')), findsNothing);
  });

  testWidgets('a save is confirmed, and the form shows what was stored', (tester) async {
    final stored = _settings(
      choice: const FeeReceiptChoice(showLogo: true, showAddress: true, showPhone: true, address: 'Temple Road'),
      version: 3,
    );
    whenListen(
      bloc,
      Stream.fromIterable([FeeReceiptSettingsSaved(stored)]),
      initialState: FeeReceiptSettingsOpen(_settings()),
    );
    await tester.pumpAppScaled(
      BlocProvider<FeeReceiptSettingsBloc>.value(
        value: bloc,
        child: const FeeReceiptSettingsView(schoolName: 'Sri Vidya High School'),
      ),
      size: const Size(400, 1400),
    );
    await tester.pumpAndSettle();
    expect(find.text('Saved. New receipts will show this.'), findsOneWidget);
    expect(textOf(tester, 'feeReceipt.address'), 'Temple Road');
  });

  for (final (name, state) in [
    ('open with refusals', FeeReceiptSettingsOpen(_settings(), failure: _failure(409, 'VERSION_CONFLICT'))),
    ('with nothing in the profile', FeeReceiptSettingsOpen(_settings(profile: const FeeReceiptProfile()))),
    (
      'with a logo it cannot draw',
      FeeReceiptSettingsOpen(_settings(profile: const FeeReceiptProfile(logoUrl: 'https://files.example.com/a.webp'))),
    ),
    ('previewing', FeeReceiptPreviewed(_settings(), Uint8List(0))),
  ]) {
    testWidgets('is usable at a large text scale on a small phone: $name', (tester) async {
      await pump(tester, state, textScale: 2, size: const Size(320, 640));
      // Scrolled by position: a drag that starts on the address field scrolls the field's own text.
      final list = tester.state<ScrollableState>(find.byType(Scrollable).first).position;
      var seen = false;
      while (true) {
        expect(tester.takeException(), isNull);
        expect(clippedParagraphs(tester, unbreakable: 200), isEmpty);
        seen = seen || find.byKey(const Key('feeReceipt.save')).evaluate().isNotEmpty;
        if (list.pixels >= list.maxScrollExtent) break;
        list.jumpTo(min(list.pixels + 300, list.maxScrollExtent));
        await tester.pump();
      }
      expect(seen, isTrue);
    });
  }
}
