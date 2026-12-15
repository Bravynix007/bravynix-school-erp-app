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
    verify(() => files.downloadLink('f4')).called(1);
    verifyNever(() => files.downloadLink('f5'));

    // A refused one gives its place up too.
    answers['f1']!.completeError(photoLinkRefused);
    await Future<void>.delayed(Duration.zero);
    verify(() => files.downloadLink('f5')).called(1);

    for (final id in ['f2', 'f3', 'f4', 'f5']) {
      answers[id]!.complete(Uri.parse('https://store.test/get/$id'));
    }
    final answered = await Future.wait(asks);
    expect(answered[1], isNull);
    expect(answered.where((link) => link != null), hasLength(5));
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
}
