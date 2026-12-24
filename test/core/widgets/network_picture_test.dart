import 'dart:io';

import 'package:bravynix_school_erp/core/widgets/network_picture.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network_images.dart';
import '../../helpers/pump_app.dart';

void main() {
  const url = 'https://cdn.test/public/s1/i1/4/f1';

  const picture = Scaffold(
    body: Center(
      child: SizedBox(width: 160, height: 90, child: NetworkPicture(url, semanticLabel: 'Picture of the event')),
    ),
  );

  testWidgets('shimmers over the whole box until the picture has arrived, and is named all along', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(picture);
      expect(tester.getSize(find.byType(SkeletonBox)), const Size(160, 90));
      expect(find.bySemanticsLabel('Picture of the event'), findsOneWidget);
      // The picture is read and decoded outside the test's own clock.
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(tester.getSize(find.byType(RawImage)), const Size(160, 90));
      expect(tester.widget<RawImage>(find.byType(RawImage)).fit, BoxFit.cover);
      expect(find.bySemanticsLabel('Picture of the event'), findsOneWidget);
    });
  });

  testWidgets('says quietly that there is no picture when it cannot be loaded', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(picture);
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.byType(SkeletonBox), findsNothing);
      expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    }, status: HttpStatus.notFound);
  });
}
