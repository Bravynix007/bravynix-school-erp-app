import 'dart:io';
import 'dart:ui' as ui;

import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/network_images.dart';
import '../../helpers/pump_app.dart';

/// A picture that is ready at once, so the loaded logo can be drawn without decoding bytes.
class _ReadyImage extends ImageProvider<_ReadyImage> {
  new(this.image);

  final ui.Image image;

  @override
  Future<_ReadyImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture(this);

  @override
  ImageStreamCompleter loadImage(_ReadyImage key, ImageDecoderCallback decode) =>
      OneFrameImageStreamCompleter(SynchronousFuture(ImageInfo(image: image.clone())));
}

void main() {
  const url = 'https://cdn.test/public/s1/i1/2/f1';

  Widget centred(Widget child) => Scaffold(body: Center(child: child));

  Widget network({String? address = url}) => centred(LogoAvatar.network(name: 'Sri Vidya', url: address));

  /// What rounds the corners of a loaded logo.
  Finder clipped() => find.descendant(of: find.byType(LogoAvatar), matching: find.byType(ClipRRect));

  testWidgets('shows the first letter of the name in a rounded square when there is no logo', (tester) async {
    await tester.pumpApp(network(address: null));
    expect(find.text('S'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
    expect(find.byType(CircleAvatar), findsNothing);
    final box = tester.widget<DecoratedBox>(
      find.descendant(of: find.byType(LogoAvatar), matching: find.byType(DecoratedBox)),
    );
    expect((box.decoration as BoxDecoration).borderRadius, LogoAvatar.cornersOf(AvatarSize.medium));
    expect(tester.getSize(find.byType(LogoAvatar)), Size.square(AvatarSize.medium.dimension));
  });

  testWidgets('keeps the letter its size at any text size, so it stays in the square', (tester) async {
    await tester.pumpAppScaled(network(address: null));
    final usual = tester.getSize(find.text('S'));
    await tester.pumpAppScaled(network(address: null), textScale: 3);
    expect(tester.getSize(find.text('S')), usual);
  });

  testWidgets('shows the letter until the logo has loaded', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(network());
      expect(find.text('S'), findsOneWidget);
      expect(clipped(), findsNothing);
    });
  });

  testWidgets('fills the rounded square with a wide logo, with nothing behind it', (tester) async {
    final image = (await tester.runAsync(() => createTestImage(width: 40, height: 20)))!;
    addTearDown(image.dispose);
    await tester.pumpApp(centred(LogoAvatar(name: 'Sri Vidya', image: _ReadyImage(image), size: AvatarSize.large)));
    expect(find.text('S'), findsNothing);
    expect(tester.getSize(find.byType(LogoAvatar)), Size.square(AvatarSize.large.dimension));
    expect(tester.widget<ClipRRect>(clipped()).borderRadius, LogoAvatar.cornersOf(AvatarSize.large));
    expect(tester.getSize(find.byType(RawImage)), Size.square(AvatarSize.large.dimension));
    expect(tester.widget<RawImage>(find.byType(RawImage)).fit, BoxFit.cover);
    expect(find.descendant(of: find.byType(LogoAvatar), matching: find.byType(DecoratedBox)), findsNothing);
    expect(find.bySemanticsLabel('Sri Vidya'), findsOneWidget);
  });

  testWidgets('decodes the logo near the size it is shown, however large the picture', (tester) async {
    await withNetworkImages(() async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpApp(network());
      final image = tester.widget<Image>(find.byType(Image)).image;
      // Twice the side in pixels, so a wide picture is still sharp when its sides are cut off.
      expect(
        image,
        isA<ResizeImage>()
            .having((resize) => resize.width, 'width', 240)
            .having((resize) => resize.height, 'height', 240)
            .having((resize) => resize.policy, 'policy', ResizeImagePolicy.fit)
            .having((resize) => (resize.imageProvider as NetworkImage).url, 'url', url),
      );
    });
  });

  testWidgets('falls back to the letter when the logo does not load', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(network());
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pumpAndSettle();
      expect(find.text('S'), findsOneWidget);
      expect(clipped(), findsNothing);
    }, status: HttpStatus.notFound);
  });
}
