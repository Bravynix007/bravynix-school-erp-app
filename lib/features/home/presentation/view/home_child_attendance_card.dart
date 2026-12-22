import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/core/widgets/title_chip_row.dart';
import 'package:bravynix_school_erp/features/attendance/domain/attendance_calendar.dart';
import 'package:bravynix_school_erp/features/attendance/presentation/view/attendance_calendar_style.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// A child's day today, the month so far as a figure, and the last days as a strip of dots; a tap opens the calendar.
class HomeChildAttendanceCard extends StatelessWidget {
  const new({required this.attendance, required this.open, this.childName, super.key});

  final HomeChildAttendance attendance;
  final HomeOpen open;

  /// The child's first name for the title; "Today" while the app has none to give.
  final String? childName;

  static const double _gap = 4;
  static const double _maxDot = 14;
  static const double _minDot = 8;

  /// The order of the legend, which names only the statuses the strip has.
  static const List<DayStatus> _legendOrder = [
    DayStatus.present,
    DayStatus.absent,
    DayStatus.late,
    DayStatus.halfDay,
    DayStatus.leave,
    DayStatus.holiday,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final percentage = attendance.monthPercentage;
    final days = attendance.recentDays;
    final title = childName == null ? l10n.homeTodayTitle : l10n.homeChildToday(childName!);
    final status = attendance.todayStatus;
    final chipLabel = switch (status) {
      DayStatus.notMarked || DayStatus.notEnrolled => l10n.homeNotMarkedYet,
      _ => l10n.homeStatusToday(status.label(l10n)),
    };
    final shown = [
      for (final status in _legendOrder)
        if (days.any((day) => day.status == status)) status,
    ];
    return HomeSection(
      key: const Key('home.attendance'),
      title: l10n.homeAttendanceTitle,
      empty: '',
      children: [
        AppCard(
          onTap: () => open(AppRoutes.attendanceCalendar),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TitleChipRow(
                title: Semantics(header: true, child: Text(title, style: text.titleLarge)),
                titleMinWidth: longestWordWidth(context, title, text.titleLarge),
                chip: StatusChip(label: chipLabel, tone: status.tone),
              ),
              if (attendance.holidayTitle != null) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(attendance.holidayTitle!, style: text.bodyMedium),
              ],
              const SizedBox(height: AppSpacing.sm),
              if (percentage != null)
                Semantics(
                  container: true,
                  label: l10n.homeAttendanceMonth(_percent(percentage)),
                  child: ExcludeSemantics(
                    // One figure: at the largest text sizes it is drawn smaller rather than losing its % to a second line.
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: AlignmentDirectional.centerStart,
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: _percent(percentage),
                              style: text.displayMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                            ),
                            TextSpan(text: '%', style: text.headlineSmall),
                          ],
                        ),
                        key: const Key('home.child.percent'),
                      ),
                    ),
                  ),
                )
              else
                Text(l10n.homeAttendanceMonthNone, style: text.bodyMedium),
              const SizedBox(height: AppSpacing.xxs),
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: AppSpacing.sm,
                children: [
                  Text(l10n.homeAttendanceThisMonth, style: text.bodyMedium?.copyWith(color: AppColors.inkSecondary)),
                  if (days.isNotEmpty)
                    Text(
                      l10n.homeLastDays(days.length),
                      style: text.bodyMedium?.copyWith(color: AppColors.inkSecondary),
                    ),
                ],
              ),
              if (days.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.sm),
                _Dots(days: days, spoken: _spoken(l10n, days)),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    for (final status in shown)
                      _LegendItem(status: status, count: days.where((day) => day.status == status).length),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  /// The month's percentage as short text: `94` for 94.0, `92.5` for 92.5.
  static String _percent(num value) =>
      value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(1);

  /// What a screen reader says for the strip: the count of each status, in the legend's order.
  static String _spoken(AppLocalizations l10n, List<HomeChildDay> days) => l10n.homeStripSpoken(
    days.length,
    [
      for (final status in _legendOrder)
        if (days.where((day) => day.status == status).length case final count when count > 0)
          l10n.homeStripPart(count, status.label(l10n)),
    ].join(', '),
  );
}

/// One dot a day, oldest first, sized so that all of them fit on one row where they can.
class _Dots extends StatelessWidget {
  const new({required this.days, required this.spoken});

  final List<HomeChildDay> days;
  final String spoken;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: spoken,
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            const gap = HomeChildAttendanceCard._gap;
            final fitting = (constraints.maxWidth - gap * (days.length - 1)) / days.length;
            final size = fitting.clamp(HomeChildAttendanceCard._minDot, HomeChildAttendanceCard._maxDot);
            return Wrap(
              key: const Key('home.child.dots'),
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final day in days)
                  _StatusDot(key: ValueKey('home.child.day.${day.day}'), status: day.status, size: size),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// The legend of one status: its dot, its name and how many days of the strip it was. The count is on the screen, so
/// the strip is not told by colour alone.
class _LegendItem extends StatelessWidget {
  const new({required this.status, required this.count});

  final DayStatus status;
  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ExcludeSemantics(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _StatusDot(status: status, size: 8),
          const SizedBox(width: AppSpacing.xs),
          Flexible(
            child: Text(l10n.homeStripPart(count, status.label(l10n)), style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

/// A day's dot: filled in the status colour, and a ring for an absence, so that red and green are told apart by more
/// than their colour.
class _StatusDot extends StatelessWidget {
  const new({required this.status, required this.size, super.key});

  final DayStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final ring = status == DayStatus.absent;
    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: ring ? null : status.fill,
          border: ring ? Border.all(color: status.fill!, width: size / 4) : null,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}
