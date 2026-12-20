import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/stat_tile.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_text.dart';
import 'package:bravynix_school_erp/features/home/domain/home_overview.dart';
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (tiles != null) ...[
          StatBento(
            hero: StatTile.hero(
              key: const Key('home.tile.students'),
              label: l10n.homeTileStudents,
              value: '${tiles.totalStudents}',
              icon: Icons.school_outlined,
              onTap: () => open(AppRoutes.students),
            ),
            top: StatTile(
              key: const Key('home.tile.staff'),
              label: l10n.homeTileStaff,
              value: '${tiles.teachersAndStaff}',
              icon: Icons.badge_outlined,
              onTap: () => open(AppRoutes.staff),
            ),
            bottom: StatTile(
              key: const Key('home.tile.pending'),
              label: l10n.homeTilePending,
              value: '${tiles.pendingAdmissions}',
              icon: Icons.how_to_reg_outlined,
              onTap: () => open(AppRoutes.admissions),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
        ],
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
