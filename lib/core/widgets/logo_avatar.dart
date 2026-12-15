import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:flutter/material.dart';

/// The logo of a Society or an Institution (API design 15.2), in the round shape of an avatar so it sits beside a name
/// as a person's photo does. A logo is drawn whole, never cropped: it is fitted inside the circle on white, whatever its
/// shape. It is decoded at the size it is shown, so a picture of thousands of pixels costs the phone no more memory than
/// a small one. Until the picture has loaded, and when it does not load, the first letter of [name] stands in its place,
/// as [AppAvatar] draws it.
class LogoAvatar extends StatelessWidget {
  const new({required this.name, this.image, this.size = AvatarSize.medium, super.key});

  /// A logo from its public address. Logos are public images, so they need no short-lived link (FIL-03).
  new network({required String name, required String? url, AvatarSize size = AvatarSize.medium, Key? key})
    : this(name: name, image: url == null ? null : NetworkImage(url), size: size, key: key);

  final String name;
  final ImageProvider? image;
  final AvatarSize size;

  /// The share of each side left around the logo, so the corners of a square logo stay inside the circle.
  static const _inset = 0.15;

  @override
  Widget build(BuildContext context) {
    final logo = image;
    final initial = AppAvatar(name: name, size: size);
    if (logo == null) return initial;
    final side = size.dimension;
    final pixels = (side * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Semantics(
      label: name,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: Image(
            image: ResizeImage(logo, width: pixels, height: pixels, policy: ResizeImagePolicy.fit),
            // A picture that cannot be loaded leaves the initial.
            errorBuilder: (_, _, _) => initial,
            frameBuilder: (_, child, frame, loadedAtOnce) => loadedAtOnce || frame != null
                ? DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      shape: BoxShape.circle,
                      border: Border.fromBorderSide(BorderSide(color: AppColors.border)),
                    ),
                    child: Padding(padding: EdgeInsets.all(side * _inset), child: child),
                  )
                : initial,
          ),
        ),
      ),
    );
  }
}
