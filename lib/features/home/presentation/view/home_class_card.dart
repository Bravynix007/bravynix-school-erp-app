import 'dart:math' as math;

import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/split_bar.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// How the section a teacher leads stands today: once the register is in, who is present out of the roll; before, that it
/// is not taken yet; and a button to mark it while it can be marked.
class HomeClassCard extends StatelessWidget {
  const new({required this.attendance, required this.open, super.key});

  final HomeClassAttendance attendance;
  final HomeOpen open;

  /// Whether the figure and the bar need a row each, as they do at the largest text sizes.
  static bool _stacks(BuildContext context) => MediaQuery.textScalerOf(context).scale(14) / 14 > 1.3;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final present = attendance.presentCount;
    final total = attendance.rosterCount;
    // Late, half day and leave are not counted present, so the rest is "not present", not "absent".
    final rest = (total - present).clamp(0, total);
    final holiday = attendance.isHoliday ? attendance.holidayTitle ?? '' : null;
    final section = [attendance.className, attendance.sectionName].join(' ');
    final figure = Semantics(
      container: true,
      label: l10n.homePresentTodaySpoken(present, total),
      child: ExcludeSemantics(
        child: Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: '$present',
                style: text.displayMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
              TextSpan(
                text: '/$total',
                style: text.headlineSmall?.copyWith(color: AppColors.inkSecondary),
              ),
            ],
          ),
          key: const Key('home.class.figure'),
        ),
      ),
    );
    final overline = l10n.homeClassOverline(section, total).toUpperCase();
    final title = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          overline,
          style: text.labelMedium?.copyWith(color: AppColors.inkSecondary),
        ),
        Semantics(header: true, child: Text(l10n.homeClassAttendanceToday, style: text.titleLarge)),
      ],
    );
    final chipLabel = holiday != null
        ? null
        : attendance.isSubmitted
        ? l10n.homeAttendanceSubmitted
        : l10n.homeAttendanceNotSubmitted;
    final chip = chipLabel == null
        ? null
        : StatusChip(label: chipLabel, tone: attendance.isSubmitted ? StatusTone.success : StatusTone.warning);
    double titleWords(BuildContext context) => math.max(
      longestWordWidth(context, overline, text.labelMedium),
      longestWordWidth(context, l10n.homeClassAttendanceToday, text.titleLarge),
    );
    final words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.homePresentToday,
          style: text.bodyMedium?.copyWith(color: AppColors.inkSecondary),
        ),
        const SizedBox(height: AppSpacing.xs),
        SplitBar(
          key: const Key('home.class.bar'),
          segments: [
            SplitSegment(value: present, color: theme.colorScheme.primary),
            SplitSegment(value: rest, color: AppColors.absent),
          ],
          semanticLabel: l10n.homePresentRest(present, rest),
        ),
        const SizedBox(height: AppSpacing.xxs),
        Text(l10n.homePresentRest(present, rest), style: text.bodySmall),
      ],
    );
    return HomeSection(
      key: const Key('home.attendance'),
      title: l10n.homeMyClass,
      empty: '',
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LayoutBuilder(
                builder: (context, constraints) {
                  // The chip goes beside the title where there is room for both, else under it.
                  final beside =
                      chip == null ||
                      constraints.maxWidth - StatusChip.widthOf(context, chipLabel!) - AppSpacing.xs >=
                          titleWords(context);
                  return beside
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(child: title),
                            if (chip != null) ...[const SizedBox(width: AppSpacing.xs), chip],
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
              ),
              const SizedBox(height: AppSpacing.sm),
              if (holiday != null)
                Text(l10n.homeAttendanceHoliday(holiday), style: text.bodyMedium)
              else if (!attendance.isSubmitted)
                // Until the register is in, the roll counts everyone present: nothing has been counted yet.
                Text(l10n.homeRegisterNotTaken, key: const Key('home.class.notTaken'), style: text.bodyMedium)
              else if (_stacks(context)) ...[
                figure,
                const SizedBox(height: AppSpacing.xs),
                words,
              ] else
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    figure,
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(child: words),
                  ],
                ),
              if (attendance.canMark) ...[
                const SizedBox(height: AppSpacing.md),
                AppButton(
                  key: const Key('home.mark'),
                  label: l10n.homeAttendanceMark,
                  icon: Icons.event_available_outlined,
                  onPressed: () => open(AppRoutes.attendance),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
