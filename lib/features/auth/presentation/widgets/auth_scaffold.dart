import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/glass_back_button.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/whole_word_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// The page of the sign-in steps and the role choice: the aurora behind, the logo tile (or a back button) at the top
/// and the content under it, in one column that scrolls when the keyboard or a large text takes the room.
class AuthScaffold extends StatelessWidget {
  const new({required this.child, this.onBack, this.backTooltip, this.backEnabled = true, this.action, super.key})
    : assert(onBack == null || backTooltip != null, 'The back button needs a tooltip: it is its spoken name');

  /// The widest the column is: a phone's width, kept on a wider screen.
  static const double maxWidth = 480;

  final Widget child;

  /// At the top, across from the logo or the back button: the language of the sign-in screen.
  final Widget? action;
  final VoidCallback? onBack;
  final String? backTooltip;

  /// False while a request is on its way: the back button is dimmed and does nothing.
  final bool backEnabled;

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: AuroraBackdrop(
          child: SafeArea(
            child: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                keyboardOpen ? AppSpacing.sm : AppSpacing.xxl,
                AppSpacing.screenMargin,
                AppSpacing.xl,
              ),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: maxWidth),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          if (onBack == null)
                            const AuthLogoTile()
                          else
                            GlassBackButton(onPressed: backEnabled ? onBack : null, tooltip: backTooltip!),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Align(alignment: AlignmentDirectional.centerEnd, child: action),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      child,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The product's logo on a glass tile: 68 px at the top of a step, 104 px on the splash screen.
class AuthLogoTile extends StatelessWidget {
  const new({this.large = false, super.key});

  final bool large;

  @override
  Widget build(BuildContext context) {
    final tile = large ? 104.0 : 68.0;
    final logo = large ? 72.0 : 46.0;
    // The corners follow the size: 24 px on the small tile, 36 on the large one.
    const corner = 0.35;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: tile,
        child: GlassSurface(
          radius: tile * corner,
          child: Center(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(logo * corner),
              child: Image.asset('assets/auth/bravynix-logo.png', width: logo, height: logo),
            ),
          ),
        ),
      ),
    );
  }
}

/// A round icon for a choice in a list: the role chooser's row.
class AuthGlyph extends StatelessWidget {
  const new(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: scheme.primaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: SizedBox.square(
          dimension: AppSizes.buttonMedium,
          child: Icon(icon, color: scheme.onPrimaryContainer, size: 22),
        ),
      ),
    );
  }
}

/// The title of a step and the line under it.
class AuthHeading extends StatelessWidget {
  const new({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: WholeWordText(title, style: text.displayMedium)),
        if (subtitle != null) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(subtitle!, style: text.bodyLarge?.copyWith(color: AppColors.inkSecondary)),
        ],
      ],
    );
  }
}
