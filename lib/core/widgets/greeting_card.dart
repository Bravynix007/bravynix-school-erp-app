import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/glass_tokens.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// The welcome at the top of a home screen, drawn straight on the page: "Good afternoon · Thu, 23 Oct" over the
/// person's name in large type, and their role in small glass pills. No card around it, so the aurora behind shows and
/// the name is the largest thing on the screen. The words come from the caller.
class GreetingCard extends StatelessWidget {
  const new({required this.greeting, required this.name, this.date, this.badges = const [], this.trailing, super.key});

  final String greeting;
  final String name;

  /// The day, after the greeting.
  final String? date;

  /// The role, and what more there is to say of it ("Class teacher · 7th A"), each in a pill under the name.
  final List<String> badges;

  /// An avatar or a small illustration, at the end.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final nameStyle = theme.textTheme.displaySmall;
              final overline = date == null ? greeting : '$greeting · $date';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    overline,
                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.inkSecondary),
                    textScaler: fitWordScaler(context, overline, theme.textTheme.bodyMedium, constraints.maxWidth),
                  ),
                  Semantics(
                    container: true,
                    header: true,
                    child: Text(
                      name,
                      style: nameStyle,
                      textScaler: fitWordScaler(context, name, nameStyle, constraints.maxWidth),
                    ),
                  ),
                  if (badges.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: [for (final badge in badges) _Pill(label: badge, room: constraints.maxWidth)],
                    ),
                  ],
                ],
              );
            },
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: AppSpacing.sm), trailing!],
      ],
    );
  }
}

/// A small pill of glass with the role in the accent.
class _Pill extends StatelessWidget {
  const new({required this.label, required this.room});

  final String label;
  final double room;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimaryContainer);
    final tokens = GlassTokens.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.fillStart,
        borderRadius: BorderRadius.circular(AppRadius.full),
        boxShadow: tokens.shadow.take(1).toList(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.xs),
        child: Text(
          label,
          style: style,
          textScaler: fitWordScaler(context, label, style, room - 2 * AppSpacing.md),
        ),
      ),
    );
  }
}
