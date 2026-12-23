import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:flutter/material.dart';

/// A picture from its public address, cut to fill the box it is given. Its place shimmers until the picture has
/// arrived, and says quietly that there is none when it cannot be loaded, so the page does not jump either way.
class NetworkPicture extends StatelessWidget {
  const new(this.url, {this.semanticLabel, super.key});

  final String url;

  /// Read out for the picture. Null when what holds the picture already says what it is.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final picture = Image.network(
      url,
      excludeFromSemantics: true,
      width: double.infinity,
      height: double.infinity,
      fit: BoxFit.cover,
      frameBuilder: (_, child, frame, loadedAtOnce) => loadedAtOnce || frame != null
          ? child
          : const SkeletonBox(width: double.infinity, height: double.infinity, radius: 0),
      errorBuilder: (_, _, _) => const ColoredBox(
        color: AppColors.sunken,
        child: Center(child: ExcludeSemantics(child: Icon(Icons.image_not_supported_outlined, size: 32))),
      ),
    );
    final label = semanticLabel;
    return label == null ? picture : Semantics(container: true, label: label, image: true, child: picture);
  }
}
