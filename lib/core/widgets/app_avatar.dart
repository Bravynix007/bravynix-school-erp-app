import 'package:bravynix_school_erp/core/a11y/large_text.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:flutter/material.dart';

enum AvatarSize {
  small(32),
  medium(40),
  large(56),

  /// The head of a profile.
  profile(96);

  new(this.dimension);

  final double dimension;
}

/// Whether a picture of a person fits beside their name at the phone's text size. At the largest sizes the name and its
/// details need the whole row more than the picture does, so rows drop it.
bool avatarFitsBesideText(BuildContext context) => !largestText(context);

/// A round avatar: the photo when there is one, otherwise the first letter of the person's name on the accent wash. The
/// photo is passed as an [ImageProvider], so tests and offline screens never touch the network; screens that hold a
/// file ID use `UserAvatar`, which finds the photo. While the photo's address is being fetched, [loading] shows a
/// shimmering placeholder in its place.
class AppAvatar extends StatelessWidget {
  const new({
    required this.name,
    this.image,
    this.loading = false,
    this.size = AvatarSize.medium,
    this.corners,
    super.key,
  });

  final String name;
  final ImageProvider? image;
  final bool loading;
  final AvatarSize size;

  /// Null for a person, who is round. A school's letter takes the rounded square its picture fills (`LogoAvatar`);
  /// it has no [image] of its own.
  final BorderRadius? corners;

  /// "Asha Rao" gives A, whatever the length of the name; no name gives "?". One character is one user-perceived
  /// character, so an emoji or a letter with a mark is not cut in two.
  static String initialOf(String name) {
    final trimmed = name.trim();
    return trimmed.isEmpty ? '?' : trimmed.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textStyle = switch (size) {
      AvatarSize.profile => Theme.of(context).textTheme.headlineSmall,
      AvatarSize.large => Theme.of(context).textTheme.titleMedium,
      AvatarSize.small || AvatarSize.medium => Theme.of(context).textTheme.labelMedium,
    };
    final initial = Text(initialOf(name), style: textStyle?.copyWith(color: scheme.onPrimaryContainer));
    return Semantics(
      label: name,
      image: true,
      child: ExcludeSemantics(
        child: switch (corners) {
          _ when loading => SkeletonBox(width: size.dimension, height: size.dimension, radius: AppRadius.full),
          null => CircleAvatar(
            radius: size.dimension / 2,
            backgroundColor: scheme.primaryContainer,
            foregroundImage: image,
            // A picture that cannot be loaded leaves the initial.
            onForegroundImageError: image == null ? null : (_, _) {},
            child: initial,
          ),
          final corners => SizedBox.square(
            dimension: size.dimension,
            child: DecoratedBox(
              decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: corners),
              // The letter keeps its size at any text size, as it does in the circle.
              child: Center(child: MediaQuery.withNoTextScaling(child: initial)),
            ),
          ),
        },
      ),
    );
  }
}
