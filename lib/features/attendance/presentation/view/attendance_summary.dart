import 'package:bravynix_school_erp/core/a11y/large_text.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/attendance_status_selector.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/bloc/attendance_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The card over a register: a ring with how many are Present, "31 of 34 present", and a chip for each other mark that
/// has anyone, so a teacher sees the day at a glance while marking. Each chip is a word and a dot, never colour alone.
class AttendanceSummary extends StatelessWidget {
  const new({required this.board, required this.labels, super.key});

  final BoardLoaded board;
  final Map<AttendanceMark, AttendanceMarkLabel> labels;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = board.roster.students.length;
    final present = board.present;
    final ring = AppProgressRing(
      value: total == 0 ? 0 : present / total,
      semanticLabel: l10n.attendanceSummaryRing,
      center: Text('$present', style: Theme.of(context).textTheme.titleLarge),
      size: 64,
      strokeWidth: 7,
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.attendanceSummaryTitle(present, total),
          key: const Key('attendance.counter'),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Wrap(
          spacing: AppSpacing.xs,
          runSpacing: AppSpacing.xs,
          children: [
            for (final mark in AttendanceMark.values)
              if (mark != AttendanceMark.present && board.countOf(mark) > 0)
                StatusChip(
                  key: ValueKey('attendance.summary.${mark.name}'),
                  label: l10n.attendanceMarkCount(labels[mark]!.full, board.countOf(mark)),
                  tone: mark.tone,
                ),
          ],
        ),
      ],
    );
    // The ring grows with the text, so at a large size it sits over the words instead of taking their width.
    return AppCard(
      key: const Key('attendance.summary'),
      child: largeText(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ring,
                const SizedBox(height: AppSpacing.sm),
                words,
              ],
            )
          : Row(
              children: [
                ring,
                const SizedBox(width: AppSpacing.md),
                Expanded(child: words),
              ],
            ),
    );
  }
}
