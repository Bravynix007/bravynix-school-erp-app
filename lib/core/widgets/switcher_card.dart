import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/selection_tile.dart';
import 'package:flutter/material.dart';

/// Names the one of several things a screen is about (an Institution, a child) and, with more than one, opens a sheet to
/// switch to another. A sheet rather than a dropdown, so a long name wraps at large text sizes instead of being cut.
/// With a single option the card only names it: there is nothing to switch to, so it is no button and has no hint.
class SwitcherCard<T> extends StatelessWidget {
  const new({
    required this.options,
    required this.selected,
    required this.idOf,
    required this.titleOf,
    required this.hint,
    required this.sheetTitle,
    required this.optionKeyPrefix,
    required this.onSelected,
    this.subtitleOf,
    this.leadingOf,
    this.detail,
    this.chip = false,
    super.key,
  });

  final List<T> options;
  final T selected;
  final String Function(T option) idOf;
  final String Function(T option) titleOf;

  /// A second line for an option in the sheet (an Institution's code, a child's class).
  final String? Function(T option)? subtitleOf;

  /// A picture before the name on the card: a child's photo, an Institution's logo. Left out at the largest text sizes,
  /// as a person's row leaves out their avatar.
  final Widget Function(T option)? leadingOf;

  /// Under the name on the card: what to know about the selected option at a glance.
  final String? detail;

  /// A pill instead of a card, for a bar: the picture, the name on one line and, with more than one option, a chevron.
  /// It has no [detail] and no [hint]; the sheet is the same.
  final bool chip;

  /// Says the card can be tapped ("Change Institution").
  final String hint;
  final String sheetTitle;

  /// Each option in the sheet is keyed `$optionKeyPrefix.<id>`.
  final String optionKeyPrefix;

  /// Called with the option the person picked; not called when the sheet is closed or the current one is picked.
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canSwitch = options.length > 1;
    if (chip) return _chip(context, canSwitch: canSwitch);
    final leading = avatarFitsBesideText(context) ? leadingOf?.call(selected) : null;
    final texts = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(titleOf(selected), style: theme.textTheme.titleMedium),
        if (detail != null && detail!.isNotEmpty) Text(detail!, style: theme.textTheme.bodySmall),
        if (canSwitch) Text(hint, style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary)),
      ],
    );
    return AppCard(
      onTap: canSwitch ? () => _choose(context) : null,
      child: leading == null
          ? texts
          : Row(
              children: [
                ExcludeSemantics(child: leading),
                const SizedBox(width: AppSpacing.sm),
                Expanded(child: texts),
              ],
            ),
    );
  }

  Widget _chip(BuildContext context, {required bool canSwitch}) {
    final theme = Theme.of(context);
    final leading = avatarFitsBesideText(context) ? leadingOf?.call(selected) : null;
    return AppCard(
      onTap: canSwitch ? () => _choose(context) : null,
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.xs, end: AppSpacing.sm),
      child: Semantics(
        header: !canSwitch,
        hint: canSwitch ? hint : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (leading != null) ...[ExcludeSemantics(child: leading), const SizedBox(width: AppSpacing.xs)],
              Flexible(
                // One line, so the bar it sits in keeps its height whatever the name or the text size; the whole name is
                // still what a screen reader says, and it is in full in the sheet.
                child: Text(
                  titleOf(selected),
                  style: theme.textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (canSwitch) ...[
                const SizedBox(width: AppSpacing.xxs),
                ExcludeSemantics(
                  child: Icon(Icons.expand_more, size: 20, color: theme.colorScheme.onPrimaryContainer),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _choose(BuildContext context) async {
    final id = await showAppBottomSheet<String>(
      context: context,
      title: sheetTitle,
      builder: (sheet) => Column(
        children: [
          for (final option in options)
            AppRadioTile<String>(
              key: ValueKey('$optionKeyPrefix.${idOf(option)}'),
              title: titleOf(option),
              subtitle: subtitleOf?.call(option),
              value: idOf(option),
              groupValue: idOf(selected),
              onChanged: (id) => Navigator.of(sheet).pop(id),
            ),
        ],
      ),
    );
    if (id == null) return;
    final chosen = options.where((option) => idOf(option) == id).firstOrNull;
    if (chosen != null && idOf(chosen) != idOf(selected)) onSelected(chosen);
  }
}
