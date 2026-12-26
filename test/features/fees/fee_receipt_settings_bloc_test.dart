import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_receipt_settings_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fee_receipt.dart';
import '../../helpers/mocks.dart';

const _conflict = ApiFailure(statusCode: 409, code: 'VERSION_CONFLICT', message: 'server words');

/// The form as it opens on [receiptSettings], with the parts a test changes.
FeeReceiptInput _input({
  bool showLogo = true,
  bool showAddress = true,
  String? address,
  bool showPhone = false,
  String? phone,
}) => FeeReceiptInput(
  showLogo: showLogo,
  showAddress: showAddress,
  address: address ?? receiptProfile.address!,
  showPhone: showPhone,
  phone: phone ?? receiptProfile.phone!,
);

void main() {
  late MockFeesRepository fees;
  final pdf = Uint8List.fromList([37, 80, 68, 70]);

  setUpAll(
    () => registerFallbackValue(const FeeReceiptChoice(showLogo: false, showAddress: false, showPhone: false)),
  );
  setUp(() {
    fees = MockFeesRepository();
    when(() => fees.receiptSettings('i1')).thenAnswer((_) async => receiptSettings);
    when(
      () => fees.saveReceiptSettings('i1', any(), version: any(named: 'version')),
    ).thenAnswer((_) async => receiptSettings);
    when(() => fees.previewReceipt('i1', any())).thenAnswer((_) async => pdf);
  });

  FeeReceiptSettingsBloc build() => FeeReceiptSettingsBloc(fees, 'i1');

  /// What the Save of [input] over [settings] sends.
  Future<FeeReceiptChoice> saved(FeeReceiptInput input, {FeeReceiptSettings settings = receiptSettings}) async {
    final bloc = build()
      ..emit(FeeReceiptSettingsOpen(settings))
      ..add(FeeReceiptSettingsSubmitted(input));
    await bloc.stream.firstWhere((state) => state is FeeReceiptSettingsSaved);
    await bloc.close();
    return verify(
          () => fees.saveReceiptSettings('i1', captureAny(), version: settings.version),
        ).captured.single
        as FeeReceiptChoice;
  }

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'reads the settings of the Institution',
    build: build,
    act: (bloc) => bloc.add(const FeeReceiptSettingsRequested()),
    expect: () => const [FeeReceiptSettingsLoading(), FeeReceiptSettingsOpen(receiptSettings)],
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'says why they could not be read',
    setUp: () => when(() => fees.receiptSettings('i1')).thenAnswer((_) async => throw _conflict),
    build: build,
    act: (bloc) => bloc.add(const FeeReceiptSettingsRequested()),
    expect: () => const [FeeReceiptSettingsLoading(), FeeReceiptSettingsFailed(_conflict)],
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'saves, then holds what the server answered',
    build: build,
    seed: () => const FeeReceiptSettingsOpen(receiptSettings),
    act: (bloc) => bloc.add(FeeReceiptSettingsSubmitted(_input())),
    expect: () => const [
      FeeReceiptSettingsOpen(receiptSettings, busy: FeeReceiptAction.saving),
      FeeReceiptSettingsSaved(receiptSettings),
    ],
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'a refused save keeps the form open with the reason',
    setUp: () => when(
      () => fees.saveReceiptSettings('i1', any(), version: any(named: 'version')),
    ).thenAnswer((_) async => throw _conflict),
    build: build,
    seed: () => const FeeReceiptSettingsOpen(receiptSettings),
    act: (bloc) => bloc.add(FeeReceiptSettingsSubmitted(_input())),
    expect: () => const [
      FeeReceiptSettingsOpen(receiptSettings, busy: FeeReceiptAction.saving),
      FeeReceiptSettingsOpen(receiptSettings, failure: _conflict),
    ],
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'gets the preview of what the form holds, without saving',
    build: build,
    seed: () => const FeeReceiptSettingsOpen(receiptSettings),
    act: (bloc) => bloc.add(FeeReceiptPreviewRequested(_input(showLogo: false))),
    expect: () => [
      const FeeReceiptSettingsOpen(receiptSettings, busy: FeeReceiptAction.previewing),
      FeeReceiptPreviewed(receiptSettings, pdf),
    ],
    verify: (_) {
      verify(
        () => fees.previewReceipt(
          'i1',
          const FeeReceiptChoice(showLogo: false, showAddress: true, showPhone: false),
        ),
      ).called(1);
      verifyNever(() => fees.saveReceiptSettings(any(), any(), version: any(named: 'version')));
    },
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'sends one request at a time',
    build: build,
    seed: () => const FeeReceiptSettingsOpen(receiptSettings, busy: FeeReceiptAction.saving),
    act: (bloc) => bloc
      ..add(FeeReceiptSettingsSubmitted(_input()))
      ..add(FeeReceiptPreviewRequested(_input())),
    expect: () => const <FeeReceiptSettingsState>[],
    verify: (_) => verifyZeroInteractions(fees),
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'says a phone number a receipt cannot print without asking the server',
    build: build,
    seed: () => const FeeReceiptSettingsOpen(receiptSettings),
    act: (bloc) => bloc.add(FeeReceiptSettingsSubmitted(_input(showPhone: true, phone: 'call us'))),
    expect: () => [
      isA<FeeReceiptSettingsOpen>().having((s) => s.failure?.fieldError('phone')?.code, 'phone', 'INVALID_FORMAT'),
    ],
    verify: (_) => verifyZeroInteractions(fees),
  );

  blocTest<FeeReceiptSettingsBloc, FeeReceiptSettingsState>(
    'the same refusal a second time is cleared first, so it is news to the screen again',
    build: build,
    seed: () => const FeeReceiptSettingsOpen(receiptSettings),
    act: (bloc) => bloc
      ..add(FeeReceiptSettingsSubmitted(_input(showPhone: true, phone: 'call us')))
      ..add(FeeReceiptSettingsSubmitted(_input(showPhone: true, phone: 'call us'))),
    expect: () => [
      isA<FeeReceiptSettingsOpen>().having((s) => s.failure, 'failure', isNotNull),
      const FeeReceiptSettingsOpen(receiptSettings),
      isA<FeeReceiptSettingsOpen>().having((s) => s.failure, 'failure', isNotNull),
    ],
  );

  test('a line equal to the profile, or emptied, follows the profile', () async {
    final choice = await saved(_input(address: '  ${receiptProfile.address}  ', showPhone: true, phone: '  '));

    expect(choice.address, isNull);
    expect(choice.phone, isNull);
    expect(choice.showPhone, isTrue);
  });

  test('a line of its own is sent trimmed', () async {
    final choice = await saved(
      _input(address: ' Temple Road ', showPhone: true, phone: ' (080) 0000-0000 '),
    );

    expect(choice.address, 'Temple Road');
    expect(choice.phone, '(080) 0000-0000');
  });

  test('a line switched off keeps what was saved for it', () async {
    const settings = FeeReceiptSettings(
      version: 4,
      choice: FeeReceiptChoice(
        showLogo: true,
        showAddress: true,
        showPhone: true,
        address: 'Temple Road',
        phone: '080 0000 0000',
      ),
      profile: receiptProfile,
    );

    final choice = await saved(
      _input(showAddress: false, address: 'typed', phone: 'not a number'),
      settings: settings,
    );

    expect(choice.address, 'Temple Road');
    expect(choice.phone, '080 0000 0000');
  });

  for (final (number, printable) in const [
    ('+91 90000 00000', true),
    ('(080) 000-000', true),
    ('000000', true),
    ('00000', false),
    ('+91 90000 00000 00000', false),
    ('90000 00000 ext 2', false),
  ]) {
    test('the number "$number" is ${printable ? '' : 'not '}one a receipt prints', () async {
      final bloc = build()
        ..emit(const FeeReceiptSettingsOpen(receiptSettings))
        ..add(FeeReceiptSettingsSubmitted(_input(showPhone: true, phone: number)));
      await bloc.stream.first;
      final state = bloc.state as FeeReceiptSettingsOpen;
      expect(state.failure == null, printable);
      await bloc.close();
    });
  }
}
