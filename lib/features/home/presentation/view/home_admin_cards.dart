import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/count_up.dart';
import 'package:bravynix_school_erp/core/widgets/sparkline.dart';
import 'package:bravynix_school_erp/core/widgets/split_bar.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_text.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_attendance_card.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The cards of an Owner and an Admin (PRD 6.1): the three tiles, the follow-ups that are due and the latest enquiries.
/// A card that is null is not drawn: the role has none, or it could not be read, which the home says once.
class HomeAdminCards extends StatelessWidget {
  const new({required this.overview, required this.open, super.key});

  final HomeOverview overview;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tiles = overview.tiles;
    final due = overview.actionRequired;
    final recent = overview.recentAdmissions;
    final trend = overview.studentTrend;
    final split = overview.admissionsSplit;
    final week = overview.weekAttendance;
    final fees = overview.feesSnapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tiles != null) ...[
          StatBento(
            hero: _studentsTile(context, tiles.totalStudents, trend),
            top: StatTile(
              key: const Key('home.tile.staff'),
              label: l10n.homeTileStaff,
              value: Formatters.count(tiles.teachersAndStaff),
              count: StatCount.of(tiles.teachersAndStaff),
              icon: Icons.badge_outlined,
              onTap: () => open(AppRoutes.staff),
            ),
            bottom: StatTile(
              key: const Key('home.tile.pending'),
              label: l10n.homeTilePending,
              value: Formatters.count(tiles.pendingAdmissions),
              count: StatCount.of(tiles.pendingAdmissions),
              icon: Icons.how_to_reg_outlined,
              onTap: () => open(AppRoutes.admissions),
              note: split == null
                  ? null
                  : l10n.homeAdmissionsSplit(split.newEnquiries, split.visited, split.followUpsDue),
              chart: split == null ? null : _splitBar(context, split, tiles.pendingAdmissions),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (week != null) ...[HomeAttendanceCard(attendance: week), const SizedBox(height: AppSpacing.md)],
        if (fees != null) ...[_feesTiles(context, fees), const SizedBox(height: AppSpacing.md)],
        if (due != null) ...[
          HomeSection(
            key: const Key('home.actionRequired'),
            title: l10n.homeActionRequired,
            empty: l10n.homeActionNone,
            actionLabel: l10n.homeViewAll,
            onAction: () => open(AppRoutes.admissions),
            children: [for (final enquiry in due) _EnquiryCard(enquiry: enquiry, open: open)],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
        if (recent != null) ...[
          HomeSection(
            key: const Key('home.recentAdmissions'),
            title: l10n.homeRecentAdmissions,
            empty: l10n.homeRecentAdmissionsNone,
            children: [for (final enquiry in recent) _EnquiryCard(enquiry: enquiry, open: open)],
          ),
          const SizedBox(height: AppSpacing.md),
        ],
      ],
    );
  }

  /// The students tile: the count, this week's change beside the icon, and the eight weeks as a line when they were read.
  StatTile _studentsTile(BuildContext context, int total, HomeStudentTrend? trend) {
    final l10n = AppLocalizations.of(context);
    final change = trend?.change ?? 0;
    final ink = Theme.of(context).colorScheme.onPrimary;
    return StatTile.hero(
      key: const Key('home.tile.students'),
      label: l10n.homeTileStudents,
      value: Formatters.count(total),
      count: StatCount.of(total),
      icon: Icons.school_outlined,
      onTap: () => open(AppRoutes.students),
      badge: change == 0
          ? null
          : change > 0
          ? l10n.homeBadgeUp(Formatters.count(change))
          : l10n.homeBadgeDown(Formatters.count(-change)),
      badgeLabel: change > 0 ? l10n.homeStudentsMore(change) : l10n.homeStudentsFewer(-change),
      note: trend == null
          ? null
          : l10n.homeStudentsTrendNote(Formatters.count(trend.first), Formatters.count(trend.last)),
      chart: trend == null
          ? null
          : Sparkline(
              values: trend.students,
              color: ink,
              semanticLabel: l10n.homeStudentsTrendLabel(Formatters.count(trend.first), Formatters.count(trend.last)),
            ),
    );
  }

  /// What has come in and what is still owed this year: the collected fees filled with the accent, with how far along
  /// it is, beside the dues in red.
  Widget _feesTiles(BuildContext context, HomeFeesSnapshot fees) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final percent = fees.collectedPercent;
    final total = Formatters.rupees(fees.total);
    final shown = fees.shownPercent;
    return StatTileRow(
      tiles: [
        StatTile.hero(
          key: const Key('home.fees.collected'),
          label: l10n.homeFeesCollected,
          value: Formatters.rupees(fees.collected),
          count: StatCount.rupees(fees.collected),
          icon: Icons.payments_outlined,
          figure: StatFigure.small,
          badge: shown == null ? null : l10n.homeFeesPercent(shown.toString()),
          badgeLabel: shown == null ? null : l10n.homeFeesPercentLabel(shown.toString()),
          note: l10n.homeFeesOf(total),
          chart: percent == null
              ? null
              : AppProgressBar(
                  value: (percent / 100).clamp(0, 1),
                  semanticLabel: l10n.homeFeesProgressLabel(shown.toString(), total),
                  color: scheme.onPrimary,
                  trackColor: scheme.onPrimary.withValues(alpha: 0.25),
                ),
        ),
        StatTile(
          key: const Key('home.fees.dues'),
          label: l10n.homeFeesDues,
          value: Formatters.rupees(fees.pending),
          count: StatCount.rupees(fees.pending),
          icon: Icons.receipt_long_outlined,
          tone: StatusTone.error,
          figure: StatFigure.small,
        ),
      ],
    );
  }

  /// The open enquiries as new, visited and the rest; the follow-ups that are due are part of those, so they are said in
  /// words beside the bar and are no share of it.
  Widget _splitBar(BuildContext context, HomeAdmissionsSplit split, int pending) {
    final l10n = AppLocalizations.of(context);
    return SplitBar(
      segments: [
        SplitSegment(value: split.newEnquiries, color: AppColors.info),
        SplitSegment(value: split.visited, color: AppColors.warning),
        SplitSegment(value: pending - split.newEnquiries - split.visited, color: AppColors.inkTertiary),
      ],
      semanticLabel: l10n.homeAdmissionsSplitLabel(split.newEnquiries, split.visited, split.followUpsDue),
    );
  }
}

class _EnquiryCard extends StatelessWidget {
  const new({required this.enquiry, required this.open});

  final HomeEnquiry enquiry;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final followUp = enquiry.nextFollowUp;
    return AppCard(
      key: ValueKey('home.enquiry.${enquiry.id}'),
      onTap: () => open(AppRoutes.enquiry(enquiry.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(enquiry.studentName, style: text.titleSmall),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(enquiry.className, style: text.bodySmall),
              StatusChip(label: EnquiryText.status(l10n, enquiry.status), tone: EnquiryText.tone(enquiry.status)),
            ],
          ),
          if (followUp != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.homeEnquiryFollowUp(Formatters.schoolDate(followUp)), style: text.bodySmall),
          ],
        ],
      ),
    );
  }
}
