import 'dart:io';
import 'dart:ui' as ui;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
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

  /// The white circle the loaded logo sits in; the letter's circle is on the accent wash.
  Finder framed() => find.byWidgetPredicate(
    (widget) =>
        widget is DecoratedBox &&
        widget.decoration is BoxDecoration &&
        (widget.decoration as BoxDecoration).color == AppColors.surface,
  );

  testWidgets('shows the first letter of the name when there is no logo', (tester) async {
    await tester.pumpApp(network(address: null));
    expect(find.text('S'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('shows the letter until the logo has loaded', (tester) async {
    await withNetworkImages(() async {
      await tester.pumpApp(network());
      expect(find.text('S'), findsOneWidget);
      expect(framed(), findsNothing);
    });
  });

  testWidgets('draws a loaded logo whole, inside the circle, at the size of the avatar', (tester) async {
    final image = (await tester.runAsync(() => createTestImage(width: 40, height: 20)))!;
    addTearDown(image.dispose);
    await tester.pumpApp(centred(LogoAvatar(name: 'Sri Vidya', image: _ReadyImage(image), size: AvatarSize.large)));
    expect(find.text('S'), findsNothing);
    expect(framed(), findsOneWidget);
    expect(tester.getSize(find.byType(LogoAvatar)), Size.square(AvatarSize.large.dimension));
    // Never cropped, and inset so the corners of a square logo stay inside the circle.
    final padding = tester.widget<Padding>(find.descendant(of: framed(), matching: find.byType(Padding)).first);
    expect(padding.padding, EdgeInsets.all(AvatarSize.large.dimension * 0.15));
    expect(tester.widget<RawImage>(find.byType(RawImage)).fit, isNot(BoxFit.cover));
    expect(find.bySemanticsLabel('Sri Vidya'), findsOneWidget);
  });

  testWidgets('decodes the logo at the size it is shown, however large the picture', (tester) async {
    await withNetworkImages(() async {
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpApp(network());
      final image = tester.widget<Image>(find.byType(Image)).image;
      expect(
        image,
        isA<ResizeImage>()
            .having((resize) => resize.width, 'width', 120)
            .having((resize) => resize.height, 'height', 120)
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
      expect(framed(), findsNothing);
    }, status: HttpStatus.notFound);
  });
}
