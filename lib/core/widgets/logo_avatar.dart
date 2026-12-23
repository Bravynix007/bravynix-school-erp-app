import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:flutter/material.dart';

/// The picture of a Society or an Institution (API design 15.2): a rounded square that the picture fills, the size of an
/// avatar so it sits beside a name as a person's photo does. Schools upload pictures of every shape, so nothing is drawn
/// behind one and a picture that is not square loses its edges; the whole of it shows in the full-screen view. Until the
/// picture has loaded, and when it does not load, the first letter of [name] stands in its place, as [AppAvatar] draws
/// it.
class LogoAvatar extends StatelessWidget {
  const new({required this.name, this.image, this.size = AvatarSize.medium, super.key});

  /// A logo from its public address. Logos are public images, so they need no short-lived link (FIL-03).
  new network({required String name, required String? url, AvatarSize size = AvatarSize.medium, Key? key})
    : this(name: name, image: url == null ? null : NetworkImage(url), size: size, key: key);

  final String name;
  final ImageProvider? image;
  final AvatarSize size;

  /// The corners of a school's picture, which grow with it.
  static BorderRadius cornersOf(AvatarSize size) => BorderRadius.circular(size.dimension * 0.22);

  @override
  Widget build(BuildContext context) {
    final logo = image;
    final corners = cornersOf(size);
    final initial = AppAvatar(name: name, size: size, corners: corners);
    if (logo == null) return initial;
    final side = size.dimension;
    // Decoded no larger than it is needed, so a picture of thousands of pixels costs the phone no more memory than a
    // small one. Twice the side keeps a picture up to twice as wide as it is tall sharp once it is cut to a square.
    final pixels = (side * 2 * MediaQuery.devicePixelRatioOf(context)).ceil();
    return Semantics(
      label: name,
      image: true,
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: side,
          child: Image(
            image: ResizeImage(logo, width: pixels, height: pixels, policy: ResizeImagePolicy.fit),
            width: side,
            height: side,
            fit: BoxFit.cover,
            // A picture that cannot be loaded leaves the initial.
            errorBuilder: (_, _, _) => initial,
            frameBuilder: (_, child, frame, loadedAtOnce) =>
                loadedAtOnce || frame != null ? ClipRRect(borderRadius: corners, child: child) : initial,
          ),
        ),
      ),
    );
  }
}
