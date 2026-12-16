import 'package:flutter/material.dart';

/// An icon on a soft organic blob, tinted by the accent unless a status colour
/// is given. It is decoration: the text beside it carries the meaning, so it
/// is hidden from screen readers.
class IconBlob extends StatelessWidget {
  const new({required this.icon, this.size = 44, this.foreground, super.key});

  final IconData icon;

  /// The width and height of the blob; the icon is 55% of it.
  final double size;

  /// A status colour for the icon and, at a light wash, the blob. The accent when null.
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final colour = foreground ?? scheme.onPrimaryContainer;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: ShapeDecoration(
          color: foreground == null ? scheme.primaryContainer : foreground!.withValues(alpha: 0.12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.only(
              topLeft: Radius.elliptical(size * 0.46, size * 0.54),
              topRight: Radius.elliptical(size * 0.54, size * 0.46),
              bottomRight: Radius.elliptical(size * 0.52, size * 0.54),
              bottomLeft: Radius.elliptical(size * 0.48, size * 0.46),
            ),
          ),
        ),
        child: SizedBox.square(
          dimension: size,
          child: Icon(icon, size: size * 0.55, color: colour),
        ),
      ),
    );
  }
}
