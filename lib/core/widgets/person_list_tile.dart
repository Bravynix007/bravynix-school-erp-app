import 'dart:math' as math;

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/core/widgets/user_avatar.dart';
import 'package:flutter/material.dart';

/// A row for a student, teacher or parent: avatar (the photo of [photoFileId], or the first letter of the name), name, one line of detail,
/// and an optional widget on the right (a status chip, an amount). At large
/// text, or where a word of the name or its line would not fit beside it, the right-hand widget moves under them, so
/// the words keep their width. The row reads as one item: name, detail, then the trailing widget.
/// With [onTap] it ends in a chevron and opens the person: every list of
/// students or staff uses this one row, so tapping a person works the same
/// everywhere.
class PersonListTile extends StatelessWidget {
  const new({
    required this.name,
    this.subtitle,
    this.photoFileId,
    this.trailing,
    this.trailingUnder,
    this.trailingMinWidth,
    this.onTap,
    this.inset = const EdgeInsets.symmetric(vertical: AppSpacing.xs),
    super.key,
  });

  /// The [inset] of a row in a flush card: the card's own, and the row's.
  static const cardInset = EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm + AppSpacing.xs);

  final String name;
  final String? subtitle;
  final String? photoFileId;
  final Widget? trailing;

  /// [trailing] as it is drawn under the name, for one that lines itself up to an edge; [trailing] itself when not given.
  final Widget? trailingUnder;

  /// The least width [trailing] is drawn in without splitting a word or shrinking one (an amount of money, a status
  /// chip). It has half the row, or this much where this is more; it moves under the name when a word of the name or
  /// its line would not fit what is left.
  final double? trailingMinWidth;
  final VoidCallback? onTap;

  /// The room around the row, inside its ripple. A row of a flush card passes the card's.
  final EdgeInsets inset;

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
    final stacked = scale >= 1.3;
    final showAvatar = avatarFitsBesideText(context);
    // One node for the row, named by its words: the merge is outside the button, or the button has no name of its own
    // and the words are a second stop beside it.
    return MergeSemantics(
      child: Semantics(
        button: onTap != null,
        child: RingInkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: AppSizes.listTile),
            child: Padding(
              padding: inset,
              child: Row(
                children: [
                  if (showAvatar) ...[
                    ExcludeSemantics(
                      child: UserAvatar(name: name, photoFileId: photoFileId),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(child: _words(context, stacked: stacked)),
                  if (onTap != null) ...[
                    const SizedBox(width: AppSpacing.xxs),
                    const Icon(Icons.chevron_right, color: AppColors.inkTertiary),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// The name and its line, with the right-hand widget beside them; under them at large text, or when a word of either
  /// would not fit beside it.
  Widget _words(BuildContext context, {required bool stacked}) {
    final text = Theme.of(context).textTheme;
    Widget words({Widget? under}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(name, style: text.titleMedium),
        if (subtitle != null) Text(subtitle!, style: text.bodySmall),
        if (under != null) ...[const SizedBox(height: AppSpacing.xxs), under],
      ],
    );
    final trailing = this.trailing;
    final under = trailingUnder ?? trailing;
    if (trailing == null || stacked) return words(under: under);
    return LayoutBuilder(
      builder: (context, constraints) {
        final room = constraints.maxWidth - AppSpacing.sm;
        final side = math.max(room / 2, trailingMinWidth?.ceilToDouble() ?? 0);
        final needed = math.max(
          longestWordWidth(context, name, text.titleMedium),
          longestWordWidth(context, subtitle ?? '', text.bodySmall),
        );
        if (needed > room - side) return words(under: under);
        return Row(
          children: [
            Expanded(child: words()),
            const SizedBox(width: AppSpacing.sm),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: side),
              child: trailing,
            ),
          ],
        );
      },
    );
  }
}
