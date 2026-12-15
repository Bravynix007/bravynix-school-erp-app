import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/domain/viewed_file.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_viewer_bloc.dart';
import 'package:dio/dio.dart' show CancelToken;
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/files.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockFilesRepository files;
  late MockFileOpening opening;
  late List<Uri> asked;

  final link = Uri.parse('https://store.test/get/token');
  final jpegBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0, ...List.filled(20, 1)]);
  const linkRefused = ApiFailure(statusCode: 403, code: FilesRepository.linkRefused, message: 'x');
  const notFound = ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x');

  setUpAll(() => registerFallbackValue(Uri()));
  setUp(() {
    files = MockFilesRepository();
    opening = MockFileOpening();
    asked = [];
    when(() => files.fetch(link, cancelToken: any(named: 'cancelToken'))).thenAnswer((_) async => pdf.bytes);
    when(() => opening.open(link)).thenAnswer((_) async => true);
  });

  /// A file whose link is [link], counting each time one is asked for.
  ViewedFile fileOf({String? contentType, Future<Uri> Function()? answer}) => ViewedFile(
    title: 'Appointment letter',
    contentType: contentType,
    link: () {
      asked.add(link);
      return answer == null ? Future.value(link) : answer();
    },
  );

  FileViewerBloc build({String? contentType = 'application/pdf', Future<Uri> Function()? answer}) =>
      FileViewerBloc(files, opening, fileOf(contentType: contentType, answer: answer));

  group('showing the file', () {
    blocTest<FileViewerBloc, FileViewerState>(
      'reads a PDF through a new link and shows it as a PDF',
      build: build,
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes))],
      verify: (_) => expect(asked, [link]),
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'shows a picture as a picture',
      setUp: () => when(
        () => files.fetch(link, cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => jpegBytes),
      build: () => build(contentType: 'image/jpeg'),
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), FileViewerState(content: FileViewerShown(ShownKind.image, jpegBytes))],
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'goes by what the bytes are, not by the type the record gives',
      setUp: () => when(
        () => files.fetch(link, cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => photo.bytes),
      build: build,
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), FileViewerState(content: FileViewerShown(ShownKind.image, photo.bytes))],
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'reads a file of no given type and shows it by its bytes',
      build: () => build(contentType: null),
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes))],
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'does not read a kind it cannot draw, and offers Download only',
      build: () => build(contentType: 'text/csv'),
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(content: FileViewerNotShowable())],
      verify: (_) {
        expect(asked, isEmpty);
        verifyNever(() => files.fetch(any(), cancelToken: any(named: 'cancelToken')));
      },
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'offers Download only for bytes that are neither a PDF nor a picture',
      setUp: () => when(
        () => files.fetch(link, cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => Uint8List.fromList('name,class\n'.codeUnits)),
      build: build,
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), const FileViewerState(content: FileViewerNotShowable())],
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'offers Download only for an empty file',
      setUp: () => when(
        () => files.fetch(link, cancelToken: any(named: 'cancelToken')),
      ).thenAnswer((_) async => Uint8List(0)),
      build: build,
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), const FileViewerState(content: FileViewerNotShowable())],
    );
  });

  group('failures', () {
    blocTest<FileViewerBloc, FileViewerState>(
      'says why the link could not be had',
      build: () => build(answer: () async => throw notFound),
      act: (bloc) => bloc.add(const FileViewerRequested()),
      expect: () => [const FileViewerState(), const FileViewerState(content: FileViewerFailed(notFound))],
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'says the store refused, and on Try again asks for a new link and shows the file',
      setUp: () => when(
        () => files.fetch(link, cancelToken: any(named: 'cancelToken')),
      ).thenThrow(linkRefused),
      build: build,
      act: (bloc) async {
        bloc.add(const FileViewerRequested());
        await pumpEventQueue();
        when(() => files.fetch(link, cancelToken: any(named: 'cancelToken'))).thenAnswer((_) async => pdf.bytes);
        bloc.add(const FileViewerRequested());
      },
      expect: () => [
        const FileViewerState(),
        const FileViewerState(content: FileViewerFailed(linkRefused)),
        const FileViewerState(),
        FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes)),
      ],
      verify: (_) => expect(asked, [link, link]),
    );

    test('stops reading the file when the viewer closes', () async {
      final reading = Completer<Uint8List>();
      CancelToken? token;
      when(() => files.fetch(link, cancelToken: any(named: 'cancelToken'))).thenAnswer((call) {
        token = call.namedArguments[#cancelToken] as CancelToken?;
        return reading.future;
      });
      final bloc = build()..add(const FileViewerRequested());
      await pumpEventQueue();
      expect(token?.isCancelled, isFalse);
      await bloc.close();
      expect(token?.isCancelled, isTrue);
      reading.completeError(const ApiFailure.network());
    });
  });

  group('download', () {
    blocTest<FileViewerBloc, FileViewerState>(
      'hands a new link to the phone',
      build: build,
      act: (bloc) => bloc.add(const FileViewerDownloadRequested()),
      expect: () => [const FileViewerState(downloading: true), const FileViewerState()],
      verify: (_) {
        verify(() => opening.open(link)).called(1);
        expect(asked, [link]);
      },
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'says when the phone has nothing to open it with, and forgets it on the next try',
      setUp: () => when(() => opening.open(link)).thenAnswer((_) async => false),
      build: build,
      act: (bloc) async {
        bloc.add(const FileViewerDownloadRequested());
        await pumpEventQueue();
        when(() => opening.open(link)).thenAnswer((_) async => true);
        bloc.add(const FileViewerDownloadRequested());
      },
      expect: () => [
        const FileViewerState(downloading: true),
        const FileViewerState(phoneRefused: true),
        const FileViewerState(downloading: true),
        const FileViewerState(),
      ],
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'says why the link could not be had, and keeps what is shown',
      build: () => build(answer: () async => throw notFound),
      seed: () => FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes)),
      act: (bloc) => bloc.add(const FileViewerDownloadRequested()),
      expect: () => [
        FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes), downloading: true),
        FileViewerState(content: FileViewerShown(ShownKind.pdf, pdf.bytes), downloadFailure: notFound),
      ],
      verify: (_) => verifyNever(() => opening.open(any())),
    );

    blocTest<FileViewerBloc, FileViewerState>(
      'starts no second download while one is on its way',
      setUp: () => when(() => opening.open(link)).thenAnswer((_) async {
        await Future<void>.delayed(const Duration(milliseconds: 10));
        return true;
      }),
      build: build,
      act: (bloc) => bloc
        ..add(const FileViewerDownloadRequested())
        ..add(const FileViewerDownloadRequested()),
      wait: const Duration(milliseconds: 50),
      expect: () => [const FileViewerState(downloading: true), const FileViewerState()],
      verify: (_) => verify(() => opening.open(link)).called(1),
    );
  });

  test('draws PDFs and the three picture types the server takes, and nothing else', () {
    expect(shownKindOf('application/pdf'), ShownKind.pdf);
    expect(shownKindOf('image/jpeg'), ShownKind.image);
    expect(shownKindOf('image/png'), ShownKind.image);
    expect(shownKindOf('image/webp'), ShownKind.image);
    expect(shownKindOf('text/csv'), isNull);
    expect(shownKindOf('image/gif'), isNull);
  });
}
