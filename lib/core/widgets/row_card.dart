import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/glass_surface.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:flutter/material.dart';

/// One glass card holding a short list, its rows set apart by hairlines: the last diary entries, the last exam results.
/// When [onTap] is given each row is a button that does it, with the press ripple clipped to the card.
class RowCard extends StatelessWidget {
  const new({required this.rows, this.onTap, super.key});

  final List<Widget> rows;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, row) in rows.indexed) ...[
            if (index > 0) const Divider(height: 1, thickness: 1, color: AppColors.divider),
            if (onTap == null)
              _padded(row)
            else
              Semantics(
                button: true,
                child: RingInkWell(onTap: onTap, child: _padded(row)),
              ),
          ],
        ],
      ),
    );
  }

  Widget _padded(Widget row) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
    child: row,
  );
}
