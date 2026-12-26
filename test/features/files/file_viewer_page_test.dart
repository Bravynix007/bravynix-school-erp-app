import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_theme.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/viewed_file.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_viewer_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_viewer_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/clipped_text.dart';
import '../../helpers/files.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockViewerBloc extends MockBloc<FileViewerEvent, FileViewerState> implements FileViewerBloc;

ApiFailure _failure(int status, String code) => ApiFailure(statusCode: status, code: code, message: 'x');

void main() {
  group('the view', () {
    late _MockViewerBloc bloc;
    setUp(() => bloc = _MockViewerBloc());

    /// No PDF renderer runs in a test: a PDF draws as its size, or as the fallback when [pdfOpens] is false.
    Future<void> pump(WidgetTester tester, FileViewerState state, {double textScale = 1, bool pdfOpens = true}) {
      when(() => bloc.state).thenReturn(state);
      return tester.pumpAppScaled(
        BlocProvider<FileViewerBloc>.value(
          value: bloc,
          child: FileViewerView(
            title: 'Appointment letter',
            pdfPages: (bytes, fallback) => pdfOpens ? Text('PDF of ${bytes.length} bytes') : fallback,
          ),
        ),
        textScale: textScale,
        size: const Size(360, 720),
      );
    }

    testWidgets('names the file, with a cross to close it and Download beside it', (tester) async {
      await pump(tester, const FileViewerState());
      expect(find.text('Appointment letter'), findsOneWidget);
      expect(find.byTooltip('Close'), findsOneWidget);
      expect(find.byIcon(Icons.close), findsOneWidget);
      await tester.tap(find.byKey(const Key('fileViewer.download')));
      verify(() => bloc.add(const FileViewerDownloadRequested())).called(1);
    });

    testWidgets('shimmers a page-shaped placeholder while the file is read, and says so', (tester) async {
      final semantics = tester.ensureSemantics();
      await pump(tester, const FileViewerState());
      expect(find.byKey(const Key('fileViewer.loading')), findsOneWidget);
      expect(find.bySemanticsLabel('Loading'), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('greys Download out while one is on its way', (tester) async {
      await pump(tester, const FileViewerState(downloading: true));
      final button = tester.widget<IconButton>(
        find.descendant(of: find.byKey(const Key('fileViewer.download')), matching: find.byType(IconButton)),
      );
      expect(button.onPressed, isNull);
    });

    testWidgets('draws the pages of a PDF', (tester) async {
      await pump(tester, FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes)));
      expect(find.byKey(const Key('fileViewer.pdf')), findsOneWidget);
      expect(find.text('PDF of ${pdf.bytes.length} bytes'), findsOneWidget);
    });

    testWidgets('draws PDFs with the phone renderer in the app', (tester) async {
      expect(const FileViewerView(title: 'x').pdfPages(pdf.bytes, const SizedBox()), isA<PdfPages>());
    });

    testWidgets('offers Download when the PDF will not open', (tester) async {
      await pump(tester, FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes)), pdfOpens: false);
      expect(find.byKey(const Key('fileViewer.notShowable')), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Download'));
      verify(() => bloc.add(const FileViewerDownloadRequested())).called(1);
    });

    testWidgets('shows a picture to pinch and zoom, named for screen readers', (tester) async {
      await pump(tester, FileViewerState(content: FileViewerShown(ShownKind.image, photo.bytes)));
      expect(find.byKey(const Key('fileViewer.image')), findsOneWidget);
      final image = tester.widget<Image>(find.byType(Image));
      expect(image.semanticLabel, 'Appointment letter');
      expect(tester.widget<InteractiveViewer>(find.byType(InteractiveViewer)).maxScale, 5);
    });

    testWidgets('offers Download for a picture that will not decode', (tester) async {
      await pump(tester, FileViewerState(content: FileViewerShown(ShownKind.image, pdf.bytes)));
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('fileViewer.notShowable')), findsOneWidget);
    });

    testWidgets('says a kind it cannot draw cannot be shown here, and offers Download', (tester) async {
      await pump(tester, const FileViewerState(content: FileViewerNotShowable()));
      expect(find.text("This file can't be shown here"), findsOneWidget);
      expect(find.text('Download it to open it with another app on your phone.'), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, 'Download'));
      verify(() => bloc.add(const FileViewerDownloadRequested())).called(1);
    });

    group('a file that could not be read', () {
      for (final (failure, words) in [
        (_failure(404, 'NOT_FOUND'), "This file is no longer there, or you can't open it."),
        (_failure(403, 'FORBIDDEN'), "You don't have access to this."),
        (_failure(403, 'CHILD_ACCESS_BLOCKED'), null),
        (_failure(423, 'SECTION_BLOCKED'), null),
        (_failure(409, 'INVALID_STATE'), 'This file is no longer available. Go back to see the latest.'),
      ]) {
        testWidgets('says ${failure.code} with no Try again, as it would answer the same', (tester) async {
          await pump(tester, FileViewerState(content: FileViewerFailed(failure)));
          expect(find.byKey(const Key('fileViewer.unavailable')), findsOneWidget);
          if (words != null) expect(find.text(words), findsOneWidget);
          expect(find.text('Try again'), findsNothing);
        });
      }

      testWidgets('says it is offline, and reads again on Try again', (tester) async {
        await pump(tester, const FileViewerState(content: FileViewerFailed(ApiFailure.network())));
        expect(find.byKey(const Key('fileViewer.offline')), findsOneWidget);
        await tester.tap(find.text('Try again'));
        verify(() => bloc.add(const FileViewerRequested())).called(1);
      });

      testWidgets('says the link ran out, and reads again on Try again', (tester) async {
        await pump(tester, FileViewerState(content: FileViewerFailed(_failure(403, FilesRepository.linkRefused))));
        expect(find.byKey(const Key('fileViewer.failed')), findsOneWidget);
        expect(find.text('The link to this file ran out. Try again.'), findsOneWidget);
        await tester.tap(find.text('Try again'));
        verify(() => bloc.add(const FileViewerRequested())).called(1);
      });

      testWidgets('says a receipt is still being prepared', (tester) async {
        await pump(tester, FileViewerState(content: FileViewerFailed(_failure(409, 'FILE_NOT_READY'))));
        expect(find.text('This file is still being prepared. Try again in a few seconds.'), findsOneWidget);
        expect(find.text('Try again'), findsOneWidget);
      });
    });

    testWidgets('says why a download failed above what is shown', (tester) async {
      await pump(
        tester,
        FileViewerState(
          content: FileViewerShown(ShownKind.pdf, pdf.bytes),
          downloadFailure: _failure(404, 'NOT_FOUND'),
        ),
      );
      expect(find.byKey(const Key('fileViewer.downloadError')), findsOneWidget);
      expect(find.text("This file is no longer there, or you can't open it."), findsOneWidget);
      expect(find.byKey(const Key('fileViewer.pdf')), findsOneWidget);
    });

    testWidgets('says when the phone has nothing to open the download with', (tester) async {
      await pump(tester, const FileViewerState(content: FileViewerNotShowable(), phoneRefused: true));
      expect(find.text('This phone could not open the file.'), findsOneWidget);
    });

    testWidgets('fits at twice the text size without clipping', (tester) async {
      await pump(tester, const FileViewerState(content: FileViewerNotShowable()), textScale: 2);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester), isEmpty);
    });
  });

  group('the page', () {
    late MockFilesRepository files;
    late MockFileOpening opening;
    final link = Uri.parse('https://store.test/get/token');

    setUpAll(() => registerFallbackValue(Uri()));
    setUp(() {
      files = MockFilesRepository();
      opening = MockFileOpening();
      when(() => files.fetch(link, cancelToken: any(named: 'cancelToken'))).thenAnswer((_) async => csvFile.bytes);
      when(() => opening.open(link)).thenAnswer((_) async => true);
      getIt
        ..registerSingleton<FilesRepository>(files)
        ..registerSingleton<FileOpening>(opening);
    });
    tearDown(getIt.reset);

    testWidgets('reads the file on opening, downloads it, and closes with the cross', (tester) async {
      final file = ViewedFile(title: 'Fee list', link: () async => link);
      final router = GoRouter(
        routes: [
          GoRoute(
            path: '/',
            builder: (context, _) => Scaffold(
              body: TextButton(onPressed: () => context.push('/view'), child: const Text('open')),
            ),
          ),
          GoRoute(
            path: '/view',
            builder: (_, _) => FileViewerPage(file: file),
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
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('fileViewer.notShowable')), findsOneWidget);
      verify(() => files.fetch(link, cancelToken: any(named: 'cancelToken'))).called(1);

      await tester.tap(find.byKey(const Key('fileViewer.download')));
      await tester.pumpAndSettle();
      verify(() => opening.open(link)).called(1);

      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(find.text('open'), findsOneWidget);
    });
  });
}
