import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import 'files.dart';

class _Client extends Mock implements HttpClient;

class _Request extends Mock implements HttpClientRequest;

class _Response extends Mock implements HttpClientResponse;

class _Headers extends Mock implements HttpHeaders;

/// Runs [body] with every picture address answering the 1x1 PNG of [photo], so a screen that shows a picture by its
/// address can be built without a network. Tests never touch the network (CLAUDE.md). With [status] other than 200 every
/// address is refused with it, as for a picture that has been removed.
///
/// A picture is decoded outside the test's own clock, so until a test waits for it (`runAsync`) its placeholder stays.
/// The placeholders are held still meanwhile, as on a phone with animations removed, so that `pumpAndSettle` returns.
Future<T> withNetworkImages<T>(Future<T> Function() body, {int status = HttpStatus.ok}) async {
  // `NetworkImage` keeps one client for the whole run, so it is given this test's own. Pictures are kept by address, so
  // they are forgotten on the way in and on the way out: one still being decoded would stay a placeholder in the next
  // test.
  debugNetworkImageHttpClientProvider = () => _client(status);
  final phone = TestWidgetsFlutterBinding.instance.platformDispatcher
    ..accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  _forgetPictures();
  try {
    return await HttpOverrides.runZoned(body, createHttpClient: (_) => _client(status));
  } finally {
    _forgetPictures();
    phone.clearAccessibilityFeaturesTestValue();
    debugNetworkImageHttpClientProvider = null;
  }
}

void _forgetPictures() => PaintingBinding.instance.imageCache
  ..clear()
  ..clearLiveImages();

HttpClient _client(int status) {
  registerFallbackValue(Uri());
  final bytes = photo.bytes;
  final client = _Client();
  final request = _Request();
  final response = _Response();
  when(() => client.getUrl(any())).thenAnswer((_) async => request);
  when(() => client.autoUncompress = any()).thenReturn(true);
  when(() => request.headers).thenReturn(_Headers());
  when(request.close).thenAnswer((_) async => response);
  when(() => response.statusCode).thenReturn(status);
  when(() => response.contentLength).thenReturn(bytes.length);
  when(() => response.compressionState).thenReturn(HttpClientResponseCompressionState.notCompressed);
  when(
    () => response.listen(
      any(),
      onError: any(named: 'onError'),
      onDone: any(named: 'onDone'),
      cancelOnError: any(named: 'cancelOnError'),
    ),
  ).thenAnswer((call) {
    final onData = call.positionalArguments.first as void Function(List<int>);
    final onDone = call.namedArguments[#onDone] as void Function()?;
    return Stream<List<int>>.fromIterable([bytes]).listen(onData, onDone: onDone);
  });
  return client;
}
