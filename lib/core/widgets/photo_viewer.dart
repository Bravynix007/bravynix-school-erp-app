import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:flutter/material.dart';

/// Shows [image] over the whole screen, to pinch and zoom (up to [PhotoViewer.maxScale] times) and to move about. The
/// close button and Back end it. [label] says what the picture shows, for screen readers: "Photo of Kavya".
Future<void> showPhotoViewer(
  BuildContext context, {
  required ImageProvider image,
  required String label,
  required String closeLabel,
}) => showDialog<void>(
  context: context,
  useSafeArea: false,
  builder: (_) => PhotoViewer(image: image, label: label, closeLabel: closeLabel),
);

/// A photo on black that fills the screen, with Flutter's own pinch to zoom ([InteractiveViewer]).
class PhotoViewer extends StatelessWidget {
  const new({required this.image, required this.label, required this.closeLabel, super.key});

  static const double maxScale = 5;

  final ImageProvider image;
  final String label;
  final String closeLabel;

  @override
  Widget build(BuildContext context) {
    return Dialog.fullscreen(
      backgroundColor: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: [
          InteractiveViewer(
            key: const Key('photoViewer.zoom'),
            maxScale: maxScale,
            child: Center(
              child: Image(image: image, fit: BoxFit.contain, semanticLabel: label),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: AlignmentDirectional.topEnd,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.xs),
                // Light on the black behind, whatever the theme's accent.
                child: IconButtonTheme(
                  data: IconButtonThemeData(style: IconButton.styleFrom(foregroundColor: Colors.white)),
                  child: AppIconButton(
                    key: const Key('photoViewer.close'),
                    icon: Icons.close,
                    tooltip: closeLabel,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
