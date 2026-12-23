import 'dart:async';

import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network_images.dart';
import '../../helpers/photo_links.dart';
import '../../helpers/pump_app.dart';

void main() {
  final link = Uri.parse('https://store.test/get/p1');

  Widget avatar({String name = 'Kavya Nair', String? fileId, AvatarSize size = AvatarSize.medium}) => Scaffold(
    body: Center(
      child: UserAvatar(name: name, photoFileId: fileId, size: size),
    ),
  );

  ImageProvider? shownImage(WidgetTester tester) =>
      tester.widget<CircleAvatar>(find.byType(CircleAvatar)).foregroundImage;

  testWidgets('shows the first letter of the name when the record has no photo, and asks for nothing', (tester) async {
    final links = FakePhotoLinks();
    await tester.pumpApp(avatar(), photoLinks: links);
    expect(find.text('K'), findsOneWidget);
    expect(shownImage(tester), isNull);
    expect(links.asked, isEmpty);
  });

  testWidgets('shows the photo of the file, with the letter under it until it has loaded', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(avatar(fileId: 'p1'), photoLinks: FakePhotoLinks({'p1': link}));
      await tester.pump();
      expect(shownImage(tester), isA<NetworkImage>().having((image) => image.url, 'url', link.toString()));
      expect(find.text('K'), findsOneWidget);
    });
  });

  testWidgets('shimmers a placeholder while the address is fetched, then shows the photo', (tester) async {
    await withNetworkImages(() async {
      final links = FakePhotoLinks({'p1': link})..pending['p1'] = Completer<Uri?>();
      await tester.pumpApp(avatar(fileId: 'p1'), photoLinks: links);
      expect(find.byType(SkeletonBox), findsOneWidget);
      expect(find.byType(CircleAvatar), findsNothing);
      expect(tester.getSize(find.byType(SkeletonBox)), Size.square(AvatarSize.medium.dimension));

      links.pending['p1']!.complete(link);
      await tester.pump();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(shownImage(tester), isNotNull);
    });
  });

  testWidgets('falls back to the letter when the photo cannot be opened', (tester) async {
    await tester.pumpApp(avatar(fileId: 'gone'), photoLinks: FakePhotoLinks());
    await tester.pump();
    expect(find.byType(SkeletonBox), findsNothing);
    expect(find.text('K'), findsOneWidget);
    expect(shownImage(tester), isNull);
  });

  testWidgets('keeps the letter, and throws nothing, when the picture itself does not load', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(avatar(fileId: 'p1'), photoLinks: FakePhotoLinks({'p1': link}));
      await tester.pump();
      await tester.pump();
      expect(find.text('K'), findsOneWidget);
      expect(tester.takeException(), isNull);
    }, status: 404);
  });

  testWidgets('shows only the first character of a very long name', (tester) async {
    await tester.pumpApp(avatar(name: 'Raghavendra Venkata Subramaniam Iyer-Krishnamurthy'));
    expect(find.text('R'), findsOneWidget);
    expect(find.textContaining('Raghavendra'), findsNothing);
  });

  testWidgets('starts again when the same place shows another record', (tester) async {
    await withNetworkImages(() async {
      final links = FakePhotoLinks({'p1': link, 'p2': Uri.parse('https://store.test/get/p2')});
      await tester.pumpApp(avatar(fileId: 'p1'), photoLinks: links);
      await tester.pump();
      await tester.pumpApp(
        avatar(name: 'Meera Shah', fileId: 'p2'),
        photoLinks: links,
      );
      await tester.pump();
      expect(
        shownImage(tester),
        isA<NetworkImage>().having((image) => image.url, 'url', 'https://store.test/get/p2'),
      );
      expect(find.text('M'), findsOneWidget);
    });
  });

  testWidgets('speaks the name once, whatever is shown', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpApp(avatar(fileId: 'gone'), photoLinks: FakePhotoLinks());
    await tester.pump();
    expect(find.bySemanticsLabel('Kavya Nair'), findsOneWidget);
    expect(find.bySemanticsLabel('K'), findsNothing);
    handle.dispose();
  });

  for (final size in AvatarSize.values) {
    testWidgets('is ${size.dimension} px and holds its letter at 200% text on a 320 px phone: $size', (tester) async {
      await tester.pumpAppScaled(avatar(size: size), textScale: 2);
      expect(tester.getSize(find.byType(CircleAvatar)), Size.square(size.dimension));
      expect(find.text('K'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
