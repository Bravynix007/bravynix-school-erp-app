import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:flutter/material.dart';

/// One glass card holding a short list, its rows set apart by hairlines: the last diary entries, the last exam results.
/// When [onTap] is given each row is a button that does it; [rowTaps] gives each row its own (none for a row that
/// cannot be pressed now, which is then no button either). The press ripple is clipped to the card. Rows that take
/// their own taps ask for [flush], so their ripple runs the width of the card; each then keeps the [inset] itself.
class RowCard extends StatelessWidget {
  const new({required this.rows, this.onTap, this.rowTaps, this.flush = false, super.key})
    : assert(rowTaps == null || rowTaps.length == rows.length, 'one tap for each row'),
      assert(onTap == null || rowTaps == null, 'a tap for the card or for each row, not both');

  final List<Widget> rows;
  final VoidCallback? onTap;
  final List<VoidCallback?>? rowTaps;
  final bool flush;

  /// The room a row has inside the card.
  static const inset = EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm);

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(height: 1, thickness: 1, color: AppColors.divider),
            _pressable(row, rowTaps == null ? onTap : rowTaps![index]),
          ],
        ],
      ),
    );
  }

  /// The ink is around the padded row, so it runs the width of the card.
  Widget _pressable(Widget row, VoidCallback? tap) {
    final slot = flush ? row : _RowSlot(child: row);
    return tap == null
        ? slot
        : Semantics(
            button: true,
            child: RingInkWell(onTap: tap, child: slot),
          );
  }
}

/// The room a row of a [RowCard] or [SliverRowCard] has inside the card.
class _RowSlot extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(padding: RowCard.inset, child: child);
}

/// A [RowCard] for a long list, as a sliver: the rows are built as they scroll into view (a roll of fifty students
/// should not ask for fifty photos at once), and the glass runs behind all of them as one card.
class SliverRowCard extends StatelessWidget {
  const new({required this.itemCount, required this.rowBuilder, this.flush = false, super.key});

  final int itemCount;
  final Widget Function(BuildContext context, int index) rowBuilder;

  /// As [RowCard.flush].
  final bool flush;

  @override
  Widget build(BuildContext context) {
    return SliverGlassCard(
      sliver: SliverList.separated(
        itemCount: itemCount,
        itemBuilder: (context, index) => Material(
          type: MaterialType.transparency,
          child: flush ? rowBuilder(context, index) : _RowSlot(child: rowBuilder(context, index)),
        ),
        separatorBuilder: (_, _) => const Divider(height: 1, thickness: 1, color: AppColors.divider),
      ),
    );
  }
}
