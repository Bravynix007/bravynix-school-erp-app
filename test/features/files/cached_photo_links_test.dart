import 'dart:async';

import 'package:bravynix_school_erp/features/files/data/cached_photo_links.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/files.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockFilesRepository files;
  late DateTime now;
  late CachedPhotoLinks links;
  final first = Uri.parse('https://store.test/get/p1');
  final second = Uri.parse('https://store.test/get/p2');

  setUp(() {
    files = MockFilesRepository();
    now = DateTime.utc(2026, 12, 15, 9);
    links = CachedPhotoLinks(files, now: () => now);
    when(() => files.downloadLink('p1')).thenAnswer((_) async => first);
    when(() => files.downloadLink('p2')).thenAnswer((_) async => second);
  });

  test('fetches the address of a file and keeps it for a little under the five minutes it works for', () async {
    expect(await links.linkOf('p1'), first);
    expect(await links.linkOf('p1'), first);
    now = now.add(CachedPhotoLinks.linkLife - const Duration(seconds: 1));
    expect(await links.linkOf('p1'), first);
    verify(() => files.downloadLink('p1')).called(1);

    now = now.add(const Duration(seconds: 2));
    expect(await links.linkOf('p1'), first);
    verify(() => files.downloadLink('p1')).called(1);
  });

  test('knows an address only while it is good, so a tile that scrolls back shows its photo at once', () async {
    expect(links.knownLink('p1'), isNull);
    await links.linkOf('p1');
    expect(links.knownLink('p1'), first);
    expect(links.knownLink('p2'), isNull);
    now = now.add(CachedPhotoLinks.linkLife);
    expect(links.knownLink('p1'), isNull);
  });

  test('answers null for a file the caller may not open, and does not ask again at once', () async {
    when(() => files.downloadLink('p1')).thenThrow(photoLinkRefused);
    expect(await links.linkOf('p1'), isNull);
    expect(await links.linkOf('p1'), isNull);
    expect(links.knownLink('p1'), isNull);
    verify(() => files.downloadLink('p1')).called(1);

    // After a while it asks again: the photo may have been shared since.
    now = now.add(CachedPhotoLinks.missLife);
    when(() => files.downloadLink('p1')).thenAnswer((_) async => first);
    expect(await links.linkOf('p1'), first);
    verify(() => files.downloadLink('p1')).called(1);
  });

  test('gives everyone who asks while an address is being fetched the same answer from one call', () async {
    final answer = Completer<Uri>();
    when(() => files.downloadLink('p1')).thenAnswer((_) => answer.future);
    final asks = [links.linkOf('p1'), links.linkOf('p1'), links.linkOf('p1')];
    answer.complete(first);
    expect(await Future.wait(asks), [first, first, first]);
    verify(() => files.downloadLink('p1')).called(1);
  });

  test('asks for at most four addresses at a time, and the rest follow as the first ones are answered', () async {
    final answers = {for (var i = 0; i < 6; i++) 'f$i': Completer<Uri>()};
    for (final entry in answers.entries) {
      when(() => files.downloadLink(entry.key)).thenAnswer((_) => entry.value.future);
    }
    final asks = [for (final id in answers.keys) links.linkOf(id)];
    await Future<void>.delayed(Duration.zero);
    for (final id in ['f0', 'f1', 'f2', 'f3']) {
      verify(() => files.downloadLink(id)).called(1);
    }
    verifyNever(() => files.downloadLink('f4'));
    verifyNever(() => files.downloadLink('f5'));

    answers['f0']!.complete(Uri.parse('https://store.test/get/f0'));
    await Future<void>.delayed(Duration.zero);
    verify(() => files.downloadLink('f5')).called(1);
    verifyNever(() => files.downloadLink('f4'));

    // A refused one gives its place up too.
    answers['f1']!.completeError(photoLinkRefused);
    await Future<void>.delayed(Duration.zero);
    verify(() => files.downloadLink('f4')).called(1);

    for (final id in ['f2', 'f3', 'f4', 'f5']) {
      answers[id]!.complete(Uri.parse('https://store.test/get/$id'));
    }
    final answered = await Future.wait(asks);
    expect(answered[1], isNull);
    expect(answered.where((link) => link != null), hasLength(5));
  });

  /// Six files asked for with all four places taken by `busy0` to `busy3`; the answers of the busy ones are given to
  /// the test, so it decides when a place falls free.
  Map<String, Completer<Uri>> hold(Iterable<String> ids) {
    final answers = {for (final id in ids) id: Completer<Uri>()};
    for (final entry in answers.entries) {
      when(() => files.downloadLink(entry.key)).thenAnswer((_) => entry.value.future);
    }
    return answers;
  }

  test('sends the file asked for last first, so the faces on the screen are not behind those scrolled past', () async {
    final busy = hold(['busy0', 'busy1', 'busy2', 'busy3']);
    for (final id in busy.keys) {
      unawaited(links.linkOf(id));
    }
    final scrolledPast = hold(['old0', 'old1', 'old2']);
    for (final id in scrolledPast.keys) {
      unawaited(links.linkOf(id));
    }
    final visible = hold(['visible'])['visible']!;
    final shown = links.linkOf('visible');
    await Future<void>.delayed(Duration.zero);

    busy['busy0']!.complete(first);
    await Future<void>.delayed(Duration.zero);
    verify(() => files.downloadLink('visible')).called(1);
    verifyNever(() => files.downloadLink('old2'));
    visible.complete(second);
    expect(await shown, second);
  });

  test('sends a file that is asked for again before the others that were waiting', () async {
    final busy = hold(['busy0', 'busy1', 'busy2', 'busy3']);
    for (final id in busy.keys) {
      unawaited(links.linkOf(id));
    }
    hold(['a', 'b', 'c']);
    for (final id in ['a', 'b', 'c']) {
      unawaited(links.linkOf(id));
    }
    // `a` scrolls back on the screen, and is asked for again; it still costs one call.
    unawaited(links.linkOf('a'));
    await Future<void>.delayed(Duration.zero);

    busy['busy0']!.complete(first);
    await Future<void>.delayed(Duration.zero);
    verify(() => files.downloadLink('a')).called(1);
    verifyNever(() => files.downloadLink('c'));
  });

  test('sends nothing for the files that were waiting when the person signed out', () async {
    final busy = hold(['busy0', 'busy1', 'busy2', 'busy3']);
    for (final id in busy.keys) {
      unawaited(links.linkOf(id));
    }
    final waiting = [
      for (final id in ['w0', 'w1', 'w2']) links.linkOf(id),
    ];
    await Future<void>.delayed(Duration.zero);

    links.clear();
    for (final answer in busy.values) {
      answer.complete(first);
    }
    expect(await Future.wait(waiting), [null, null, null]);
    for (final id in ['w0', 'w1', 'w2']) {
      verifyNever(() => files.downloadLink(id));
    }

    // The places came back, so whoever signs in next is served at once.
    when(() => files.downloadLink('p1')).thenAnswer((_) async => first);
    expect(await links.linkOf('p1'), first);
  });

  test('forgets everything when told to, and does not keep an answer that was on its way', () async {
    await links.linkOf('p1');
    final answer = Completer<Uri>();
    when(() => files.downloadLink('p2')).thenAnswer((_) => answer.future);
    final onItsWay = links.linkOf('p2');
    await Future<void>.delayed(Duration.zero);

    links.clear();
    answer.complete(second);
    expect(await onItsWay, second);
    expect(links.knownLink('p1'), isNull);
    expect(links.knownLink('p2'), isNull);

    when(() => files.downloadLink('p1')).thenAnswer((_) async => first);
    expect(await links.linkOf('p1'), first);
    verify(() => files.downloadLink('p1')).called(2);
  });

  test('keeps the call of the next person in the books when the call of the last one ends', () async {
    final stale = Completer<Uri>();
    final current = Completer<Uri>();
    var calls = 0;
    when(() => files.downloadLink('p2')).thenAnswer((_) => (++calls == 1 ? stale : current).future);
    final signedOut = links.linkOf('p2');
    await Future<void>.delayed(Duration.zero);
    links.clear();
    final now = links.linkOf('p2');
    await Future<void>.delayed(Duration.zero);
    // The call made before sign-out ends: it must not take the new person's call off the books.
    stale.complete(first);
    expect(await signedOut, first);
    final joined = links.linkOf('p2');
    current.complete(second);
    expect(await now, second);
    expect(await joined, second);
    verify(() => files.downloadLink('p2')).called(2);
  });
}
