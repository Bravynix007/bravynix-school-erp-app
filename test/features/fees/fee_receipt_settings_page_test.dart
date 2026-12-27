import 'dart:typed_data';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_receipt_settings.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_receipt_preview_page.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_receipt_settings_page.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/fee_receipt.dart';
import '../../helpers/institutions.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

/// The page as a phone has it, with its real Bloc and the preview it opens.
void main() {
  late MockFeesRepository fees;
  final pdf = Uint8List.fromList([37, 80, 68, 70]);

  setUpAll(
    () => registerFallbackValue(const FeeReceiptChoice(showLogo: false, showAddress: false, showPhone: false)),
  );
  setUp(() {
    AppSnackbar.debugReset();
    fees = MockFeesRepository();
    final institutions = MockInstitutionsRepository();
    when(institutions.institutions).thenAnswer((_) async => [summary()]);
    when(() => fees.receiptSettings('i1')).thenAnswer((_) async => receiptSettings);
    when(
      () => fees.saveReceiptSettings('i1', any(), version: any(named: 'version')),
    ).thenAnswer((_) async => receiptSettings);
    when(() => fees.previewReceipt('i1', any())).thenAnswer((_) async => pdf);
    getIt
      ..registerSingleton<FeesRepository>(fees)
      ..registerSingleton<InstitutionsRepository>(institutions)
      ..registerSingleton<InstitutionChoiceStore>(InMemoryInstitutionChoiceStore('i1'));
  });
  tearDown(getIt.reset);

  Future<void> pump(WidgetTester tester) async {
    tester.view
      ..physicalSize = const Size(400, 1400)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const FeeReceiptSettingsPage()),
        GoRoute(
          path: AppRoutes.feeReceiptPreview,
          builder: (_, state) => FeeReceiptPreviewPage(
            pdf: state.extra! as Uint8List,
            // No PDF renderer runs in a test.
            pdfPages: (bytes, _) => Text('pages of ${bytes.length} bytes'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      noPhotos(
        MaterialApp.router(
          theme: AppTheme.light(),
          routerConfig: router,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('Preview receipt shows the sample over the whole screen, and the cross closes it', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('feeReceipt.preview')));
    await tester.pumpAndSettle();
    expect(find.text('Receipt preview'), findsOneWidget);
    expect(find.text('A sample student and payment. No receipt is made.'), findsOneWidget);
    expect(find.text('pages of 4 bytes'), findsOneWidget);

    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Receipt preview'), findsNothing);
    expect(find.byKey(const Key('feeReceipt.preview')), findsOneWidget);

    // The same preview opens again when asked again.
    await tester.tap(find.byKey(const Key('feeReceipt.preview')));
    await tester.pumpAndSettle();
    expect(find.text('Receipt preview'), findsOneWidget);
  });

  testWidgets('Save stores the choice of the Institution chosen', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('feeReceipt.save')));
    await tester.pumpAndSettle();
    expect(find.text('Saved. New receipts will follow this choice.'), findsOneWidget);
    verify(() => fees.saveReceiptSettings('i1', receiptSettings.choice, version: 2)).called(1);
  });
}
