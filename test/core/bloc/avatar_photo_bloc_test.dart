import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/photos/avatar_photo_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/photo_links.dart';

void main() {
  final link = Uri.parse('https://store.test/get/p1');
  late FakePhotoLinks links;
  setUp(() => links = FakePhotoLinks({'p1': link}));

  blocTest<AvatarPhotoBloc, AvatarPhotoState>(
    'has no photo to fetch without a file ID, and never asks',
    build: () => AvatarPhotoBloc(links, null),
    act: (bloc) => bloc.add(const AvatarPhotoRequested()),
    expect: () => <AvatarPhotoState>[],
    verify: (bloc) {
      expect(bloc.state, const AvatarPhotoNone());
      expect(links.asked, isEmpty);
    },
  );

  blocTest<AvatarPhotoBloc, AvatarPhotoState>(
    'loads, then has the address',
    build: () => AvatarPhotoBloc(links, 'p1'),
    act: (bloc) => bloc.add(const AvatarPhotoRequested()),
    expect: () => [AvatarPhotoReady(link)],
    verify: (bloc) => expect(links.asked, ['p1']),
  );

  test('is loading until the address comes', () {
    links.pending['p1'] = Completer<Uri?>();
    final bloc = AvatarPhotoBloc(links, 'p1')..add(const AvatarPhotoRequested());
    expect(bloc.state, const AvatarPhotoLoading());
    addTearDown(bloc.close);
  });

  blocTest<AvatarPhotoBloc, AvatarPhotoState>(
    'has no photo when the address cannot be had',
    build: () => AvatarPhotoBloc(links, 'gone'),
    act: (bloc) => bloc.add(const AvatarPhotoRequested()),
    expect: () => [const AvatarPhotoNone()],
  );

  blocTest<AvatarPhotoBloc, AvatarPhotoState>(
    'starts with the address when it is already known, and does not ask again',
    setUp: () => links.known.add('p1'),
    build: () => AvatarPhotoBloc(links, 'p1'),
    act: (bloc) => bloc.add(const AvatarPhotoRequested()),
    expect: () => <AvatarPhotoState>[],
    verify: (bloc) => expect(links.asked, isEmpty),
  );

  test('starts at once with a known address, so a tile scrolling back does not flicker', () {
    links.known.add('p1');
    final bloc = AvatarPhotoBloc(links, 'p1');
    addTearDown(bloc.close);
    expect(bloc.state, AvatarPhotoReady(link));
  });
}
