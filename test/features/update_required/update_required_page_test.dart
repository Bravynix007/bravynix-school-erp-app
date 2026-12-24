import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/update_required/presentation/update_required_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockFileOpening opening;
  final apk = Uri.parse('https://downloads.example/bravynix-erp.apk');

  setUpAll(() => registerFallbackValue(Uri()));

  setUp(() {
    opening = MockFileOpening();
    when(() => opening.open(any())).thenAnswer((_) async => true);
    getIt.registerSingleton<FileOpening>(opening);
  });

  tearDown(getIt.reset);

  Future<void> show(WidgetTester tester, String? url, {double textScale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: UpdateRequiredPage(downloadUrl: url),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('the Update button opens the download link', (tester) async {
    await show(tester, apk.toString());
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    verify(() => opening.open(apk)).called(1);
    expect(find.text('Could not open the download link.'), findsNothing);
  });

  testWidgets('says so when the phone cannot open the link', (tester) async {
    when(() => opening.open(any())).thenAnswer((_) async => false);
    await show(tester, apk.toString());
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(find.text('Could not open the download link.'), findsOneWidget);
  });

  for (final url in [null, 'http://downloads.example/a.apk', 'not a link']) {
    testWidgets('offers no button for the link $url', (tester) async {
      await show(tester, url);
      expect(find.text('Update required'), findsOneWidget);
      expect(find.text('Update'), findsNothing);
    });
  }

  testWidgets('fits a small phone at the largest text size', (tester) async {
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await show(tester, apk.toString(), textScale: 3);
    final message = tester.getRect(find.textContaining('no longer supported'));
    expect(message.left, greaterThanOrEqualTo(AppSpacing.screenMargin));
    expect(message.right, lessThanOrEqualTo(320 - AppSpacing.screenMargin));
    await tester.ensureVisible(find.text('Update'));
    await tester.tap(find.text('Update'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    verify(() => opening.open(apk)).called(1);
  });
}
