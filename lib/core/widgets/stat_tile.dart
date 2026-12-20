import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/icon_blob.dart';
import 'package:bravynix_school_erp/core/widgets/press_scale.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart' show StatusTone;
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:flutter/material.dart';

/// How big a tile's figure is: a count of students, or an amount that needs more room.
enum StatFigure { large, medium, small }

/// A KPI tile: an icon, a label, one big figure and an optional note under it
/// ("+3 this week"). Figures are tabular, so a column of tiles lines up, and a
/// figure never wraps (₹1,24,500 split over two lines can be misread); put
/// tiles side by side in a [StatTileRow], or one [StatTile.hero] beside two
/// others in a [StatBento]; both stack them when they do not fit.
///
/// A glass card by default. A hero is filled with the accent, white on it, with a larger figure: one beside two in a
/// [StatBento], or the collected fees beside the dues.
class StatTile extends StatelessWidget {
  const new({
    required this.label,
    required this.value,
    this.note,
    this.icon,
    this.onTap,
    this.badge,
    this.badgeLabel,
    this.chart,
    this.tone,
    this.figure,
    this.filled = false,
    super.key,
  }) : assert(badge == null || badgeLabel != null, 'The badge needs its spoken words'),
       assert(!filled || tone == null, 'A filled tile has no status colour: its words are white');

  /// The accent-filled tile of a [StatBento].
  const new hero({
    required String label,
    required String value,
    String? note,
    IconData? icon,
    VoidCallback? onTap,
    String? badge,
    String? badgeLabel,
    Widget? chart,
    StatFigure? figure,
    Key? key,
  }) : this(
         label: label,
         value: value,
         note: note,
         icon: icon,
         onTap: onTap,
         badge: badge,
         badgeLabel: badgeLabel,
         chart: chart,
         figure: figure,
         filled: true,
         key: key,
       );

  final String label;
  final String value;
  final String? note;
  final IconData? icon;
  final VoidCallback? onTap;

  /// A short mark by the icon ("▲ 18"), and the words a screen reader says for it ("18 more than last week").
  final String? badge;
  final String? badgeLabel;

  /// A picture of the figure under its words: a sparkline, a bar. It takes the width of the tile.
  final Widget? chart;

  /// A status colour for the icon and the figure (dues in red); the words say the same. Not on a filled tile.
  final StatusTone? tone;

  /// The figure's size: large on a hero, medium on the others, small for an amount in rupees.
  final StatFigure? figure;
  final bool filled;

  static const _figures = [FontFeature.tabularFigures()];
  static const double _heroPadding = AppSpacing.md;
  static const double _iconSize = 40;
  static const double _figureShrink = 0.7;

  TextStyle? _figure(TextTheme text) => (switch (figure ?? (filled ? StatFigure.large : StatFigure.medium)) {
    StatFigure.large => text.displayMedium,
    StatFigure.medium => text.headlineLarge,
    StatFigure.small => text.headlineMedium,
  })?.copyWith(fontFeatures: _figures);

  /// The width this tile needs so that no figure or word is broken.
  double minWidth(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // The figure scales down inside its tile (FittedBox) rather than break, so it needs only this much of its width.
    final valueWidth = measureText(context, value, _figure(text)) * _figureShrink;
    final labelWidth = longestWordWidth(context, label, text.bodySmall);
    final noteWidth = note == null ? 0.0 : longestWordWidth(context, note!, text.bodySmall);
    final topWidth =
        (icon == null ? 0 : _iconSize + (badge == null ? 0 : AppSpacing.xs)) +
        (badge == null ? 0 : measureText(context, badge!, text.labelMedium) + AppSpacing.xs * 2);
    final widest = [valueWidth, labelWidth, noteWidth, topWidth].reduce((a, b) => a > b ? a : b);
    // Card padding on both sides and its 1 px border.
    return widest + AppSpacing.md * 2 + 2;
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final onFill = filled ? scheme.onPrimary : null;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (icon != null || badge != null) ...[
          Row(
            children: [
              if (icon != null) _TileIcon(icon: icon!, hero: filled, tone: tone),
              if (icon != null && badge != null) const SizedBox(width: AppSpacing.xs),
              if (badge != null)
                Flexible(
                  child: _Badge(text: badge!, label: badgeLabel!, filled: filled),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                value,
                maxLines: 1,
                softWrap: false,
                style: _figure(text)?.copyWith(color: onFill ?? tone?.foreground),
              ),
            ),
            Text(label, style: text.bodySmall?.copyWith(color: onFill)),
            if (note != null) Text(note!, style: text.bodySmall?.copyWith(color: onFill ?? AppColors.inkTertiary)),
            if (chart != null) ...[const SizedBox(height: AppSpacing.xs), chart!],
          ],
        ),
      ],
    );
    if (!filled) return AppCard(onTap: onTap, child: content);
    return _HeroSurface(
      onTap: onTap,
      child: Padding(padding: const EdgeInsets.all(_heroPadding), child: content),
    );
  }
}

class _Badge extends StatelessWidget {
  const new({required this.text, required this.label, required this.filled});

  final String text;
  final String label;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final ink = filled ? scheme.onPrimary : scheme.onPrimaryContainer;
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: ShapeDecoration(
            color: filled ? scheme.onPrimary.withValues(alpha: 0.2) : scheme.primaryContainer,
            shape: const StadiumBorder(),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: AppSpacing.xxs),
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: ink, fontFeatures: StatTile._figures),
            ),
          ),
        ),
      ),
    );
  }
}

class _TileIcon extends StatelessWidget {
  const new({required this.icon, required this.hero, this.tone});

  final IconData icon;
  final bool hero;
  final StatusTone? tone;

  @override
  Widget build(BuildContext context) {
    if (!hero) return IconBlob(icon: icon, size: 40, foreground: tone?.foreground);
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(color: scheme.onPrimary.withValues(alpha: 0.2), shape: BoxShape.circle),
        child: SizedBox.square(
          dimension: 40,
          child: Icon(icon, size: 22, color: scheme.onPrimary),
        ),
      ),
    );
  }
}

/// The accent fill of the hero tile: a little deeper at the top left than at the bottom right, with the accent's own
/// lift under it.
class _HeroSurface extends StatelessWidget {
  const new({required this.child, required this.onTap});

  final Widget child;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadius.card);
    final surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color.lerp(scheme.primary, AppColors.ink, 0.2)!, scheme.primary],
        ),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.35),
            blurRadius: 28,
            spreadRadius: -12,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: onTap == null
            ? child
            : Semantics(
                button: true,
                child: RingInkWell(onTap: onTap, borderRadius: radius, ringColor: scheme.onPrimary, child: child),
              ),
      ),
    );
    return onTap == null ? surface : PressScale(child: surface);
  }
}

/// Stat tiles side by side while each has room for its figure and words, one
/// under another when it does not (large text, a narrow phone).
class StatTileRow extends StatelessWidget {
  const new({required this.tiles, super.key});

  final List<StatTile> tiles;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.sm;
        final cell = (constraints.maxWidth - gap * (tiles.length - 1)) / tiles.length;
        final fits = tiles.every((tile) => tile.minWidth(context) <= cell);
        if (fits) {
          return IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final tile in tiles) ...[
                  if (tile != tiles.first) const SizedBox(width: gap),
                  Expanded(child: tile),
                ],
              ],
            ),
          );
        }
        return Column(
          children: [
            for (final tile in tiles) ...[
              if (tile != tiles.first) const SizedBox(height: gap),
              SizedBox(width: double.infinity, child: tile),
            ],
          ],
        );
      },
    );
  }
}

/// One hero tile beside two others stacked, a bento: the hero is as tall as the two together. When a tile has no room
/// for its figure and words (large text, a narrow phone) they stack one under another, the hero first.
class StatBento extends StatelessWidget {
  const new({required this.hero, required this.top, required this.bottom, super.key});

  final StatTile hero;
  final StatTile top;
  final StatTile bottom;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = AppSpacing.sm;
        final cell = (constraints.maxWidth - gap) / 2;
        final fits = [hero, top, bottom].every((tile) => tile.minWidth(context) <= cell);
        if (!fits) {
          return Column(
            children: [
              SizedBox(width: double.infinity, child: hero),
              const SizedBox(height: gap),
              SizedBox(width: double.infinity, child: top),
              const SizedBox(height: gap),
              SizedBox(width: double.infinity, child: bottom),
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: hero),
              const SizedBox(width: gap),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: top),
                    const SizedBox(height: gap),
                    Expanded(child: bottom),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
