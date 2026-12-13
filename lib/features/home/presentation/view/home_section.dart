import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:flutter/material.dart';

/// Opens a screen from the home and reads the home again when the person comes back, since what they did there may
/// have changed a card.
typedef HomeOpen = Future<void> Function(String location);

/// One block of the home: a title with an optional "See all" style action, then its cards, or [empty] when there are
/// none.
class HomeSection extends StatelessWidget {
  const new({
    required this.title,
    required this.empty,
    required this.children,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String empty;
  final List<Widget> children;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: title, actionLabel: actionLabel, onAction: onAction),
        const SizedBox(height: AppSpacing.xs),
        if (children.isEmpty)
          Text(empty, style: Theme.of(context).textTheme.bodyMedium)
        else
          for (final child in children) ...[
            if (child != children.first) const SizedBox(height: AppSpacing.xs),
            child,
          ],
      ],
    );
  }
}
