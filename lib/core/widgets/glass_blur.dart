import 'dart:ui';

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:flutter/material.dart';

/// Frosted glass: what is behind blurs under a soft white fill. The one owner of real blur in the app; cards get their
/// glass from layers (`GlassSurface`), so a long list stays smooth, and blur is kept for the few surfaces that float
/// over moving content: sheets, the navigation, sticky bars.
///
/// Where the person asks for High contrast the glass becomes plain opaque white, as blur lowers contrast with what is
/// behind it.
class GlassBlur extends StatelessWidget {
  const new({required this.child, this.borderRadius = BorderRadius.zero, this.sigma = 20, super.key});

  final Widget child;
  final BorderRadius borderRadius;

  /// How strongly what is behind is blurred.
  final double sigma;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.highContrastOf(context)) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: ColoredBox(color: AppColors.surface, child: child),
      );
    }
    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: ColoredBox(color: GlassTokens.of(context).fillStart, child: child),
      ),
    );
  }
}
