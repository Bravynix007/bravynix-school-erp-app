import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/button_pair.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart' show InlineMessage;
import 'package:flutter/material.dart';

/// The bar at the bottom of a form or a confirm screen, a glass card floating above the page: one full-width
/// primary button, or a secondary ("Cancel") beside the primary. When the two
/// labels do not fit side by side at the current text size they stack, primary
/// on top. Use it as `Scaffold.bottomNavigationBar`. A Scaffold only moves its
/// body up for the keyboard, so the bar pads itself by the keyboard height and
/// stays above it, as well as above the home indicator.
///
/// A form long enough to scroll shows the refusal of its save as [notice], above the buttons, where the person is
/// looking after pressing Save.
class StickyBottomActions extends StatelessWidget {
  const new({
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.primaryLoading = false,
    this.secondaryLabel,
    this.onSecondary,
    this.notice,
    super.key,
  }) : assert(
         (secondaryLabel == null) == (onSecondary == null),
         'Give both secondaryLabel and onSecondary, or neither',
       );

  final String primaryLabel;
  final VoidCallback? onPrimary;
  final IconData? primaryIcon;
  final bool primaryLoading;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;

  /// A message shown above the buttons, usually an [InlineMessage].
  final Widget? notice;

  static const double _gap = AppSpacing.sm;

  /// The most of the screen's height the notice takes.
  static const double _noticeShare = 0.25;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.screenMargin,
            AppSpacing.xs,
            AppSpacing.screenMargin,
            AppSpacing.sm,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (notice != null) ...[
                // A long message at a large text size scrolls inside its share of the screen, so the buttons stay.
                // It floats above the card, not inside it, so it keeps the whole width of the page.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * _noticeShare),
                  child: SingleChildScrollView(child: notice),
                ),
                const SizedBox(height: _gap),
              ],
              // A glass card floating above the page, as Board H draws the submit bar.
              GlassSurface(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: ButtonPair(
                    primaryLabel: primaryLabel,
                    onPrimary: onPrimary,
                    primaryIcon: primaryIcon,
                    primaryLoading: primaryLoading,
                    secondaryLabel: secondaryLabel,
                    onSecondary: onSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
