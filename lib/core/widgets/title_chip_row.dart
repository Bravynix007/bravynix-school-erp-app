import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:flutter/material.dart';

/// A card's title with its status chip: the chip sits at the end of the title's row where there is room for both, and
/// under the title where there is not (a narrow phone, large text). [titleMinWidth] is the width the title needs so that
/// no word of it breaks; with no [chip] the title has the whole row.
class TitleChipRow extends StatelessWidget {
  const new({required this.title, required this.titleMinWidth, this.chip, super.key});

  final Widget title;
  final double titleMinWidth;
  final StatusChip? chip;

  @override
  Widget build(BuildContext context) {
    final chip = this.chip;
    if (chip == null) return title;
    return LayoutBuilder(
      builder: (context, constraints) {
        final beside = constraints.maxWidth - StatusChip.widthOf(context, chip.label) - AppSpacing.xs >= titleMinWidth;
        return beside
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: title),
                  const SizedBox(width: AppSpacing.xs),
                  chip,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  title,
                  const SizedBox(height: AppSpacing.xs),
                  chip,
                ],
              );
      },
    );
  }
}
