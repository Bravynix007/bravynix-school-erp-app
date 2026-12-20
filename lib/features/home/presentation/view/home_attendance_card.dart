import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/day_bars.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// How many were present across the Institution this week: the share as a headline figure, how it stands against last
/// week, and a bar for each of the seven days. Beside each other when there is room, one over the other at large text.
class HomeAttendanceCard extends StatelessWidget {
  const new({required this.attendance, super.key});

  final HomeWeekAttendance attendance;

  /// Whether the words need the full width, as they do at the largest text sizes.
  static bool _stacks(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    final week = attendance.weekPercentage;
    final change = attendance.change;
    final summary = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(header: true, child: Text(l10n.homeWeekAttendanceTitle, style: theme.textTheme.titleMedium)),
        const SizedBox(height: AppSpacing.sm),
        if (week == null)
          Text(l10n.homeAttendanceNone, style: theme.textTheme.bodyMedium)
        else ...[
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              l10n.homeAttendancePercent(week.round().toString()),
              key: const Key('home.attendance.week'),
              style: theme.textTheme.displayMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              maxLines: 1,
              softWrap: false,
            ),
          ),
          if (change != null) ...[const SizedBox(height: AppSpacing.xs), _change(l10n, change)],
        ],
      ],
    );
    final bars = DayBars(
      bars: [
        for (final day in attendance.days)
          _bar(l10n, DateFormat('EEE', locale).format(day.date), DateFormat('EEEE', locale).format(day.date), day),
      ],
    );
    return AppCard(
      key: const Key('home.attendance'),
      child: _stacks(context)
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                summary,
                const SizedBox(height: AppSpacing.md),
                bars,
              ],
            )
          : Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(flex: 5, child: summary),
                const SizedBox(width: AppSpacing.sm),
                Expanded(flex: 6, child: bars),
              ],
            ),
    );
  }

  Widget _change(AppLocalizations l10n, double points) {
    final rounded = points.abs().round();
    if (rounded == 0) return StatusChip(label: l10n.homeAttendanceSame);
    return points > 0
        ? StatusChip(label: l10n.homeAttendanceUp(rounded.toString()), tone: StatusTone.success)
        : StatusChip(label: l10n.homeAttendanceDown(rounded.toString()), tone: StatusTone.error);
  }

  DayBar _bar(AppLocalizations l10n, String shortName, String fullName, HomeAttendanceDay day) {
    final percentage = day.percentage;
    final initial = shortName.characters.first.toUpperCase();
    if (percentage == null) {
      return DayBar(
        label: initial,
        reading: l10n.homeAttendanceDayNone(shortName),
        spoken: l10n.homeAttendanceDayNoneSpoken(fullName),
      );
    }
    final shown = percentage.round().toString();
    return DayBar(
      label: initial,
      reading: l10n.homeAttendanceDayReading(shortName, shown),
      spoken: l10n.homeAttendanceDaySpoken(fullName, shown),
      fraction: (percentage / 100).clamp(0, 1),
    );
  }
}
