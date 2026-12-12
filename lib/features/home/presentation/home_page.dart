import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/quick_access_tile.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/blocks/presentation/view/blocked_access_notice.dart';
import 'package:bravynix_school_erp/features/blocks/presentation/view/society_blocks_section.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/view/child_panel.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/view/notification_bell_button.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Placeholder until the role-aware home (HOME-01) lands in build plan phase 8.
class HomePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SessionBloc>().state;
    final name = state is SessionAuthenticated ? state.session.person.greetingName : '';
    final active = state is SessionAuthenticated ? state.session.activeContext : null;
    final isParent = active?.role == RoleCode.studentParent;
    // A child who has left and still owes shows the Fees tab only: every other screen of theirs is closed.
    final feesOnly =
        isParent &&
        switch (context.watch<ActiveChildBloc>().state) {
          ActiveChildReady(:final selected) => selected.feesOnly,
          _ => false,
        };

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          const NotificationBellButton(),
          IconButton(
            key: const Key('home.profile'),
            tooltip: l10n.openProfile,
            icon: const Icon(Icons.account_circle_outlined),
            onPressed: () => context.push(AppRoutes.profile),
          ),
          IconButton(
            key: const Key('home.logout'),
            tooltip: l10n.logOut,
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<SessionBloc>().add(const SessionLogoutRequested()),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.homeWelcome(name), style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (active != null) ...[
            BlockedAccessNotice(active: active),
            if (active.role == RoleCode.studentParent) const ChildPanel(),
            if (active.role == RoleCode.societyOwner)
              SocietyBlocksSection(
                // One bloc per Society, so switching Society reads that Society's blocks again.
                key: ValueKey('home.blocks.${active.societyId}'),
                societyName: active.societyName ?? '',
              ),
            const SizedBox(height: 8),
          ],
          SectionHeader(title: l10n.quickAccessTitle),
          const SizedBox(height: AppSpacing.xs),
          QuickAccessGrid(
            tiles: [
              if (isParent)
                QuickAccessTile(
                  key: const Key('home.quick.fees'),
                  icon: Icons.account_balance_wallet_outlined,
                  label: l10n.feesTabTitle,
                  onTap: () => context.push(AppRoutes.childFees),
                ),
              if (!feesOnly) ...[
                // A teacher reads their own week and a parent their child's; an Owner or an Admin opens a section's.
                if (active?.role == RoleCode.teacherStaff || active?.role == RoleCode.studentParent)
                  QuickAccessTile(
                    key: const Key('home.quick.timetable'),
                    icon: Icons.calendar_view_week_outlined,
                    label: l10n.timetableTitle,
                    onTap: () => context.push(AppRoutes.timetable),
                  ),
                // A teacher reads the papers they mark and invigilate and a parent their child's datesheet.
                if (active?.role == RoleCode.teacherStaff || active?.role == RoleCode.studentParent)
                  QuickAccessTile(
                    key: const Key('home.quick.exams'),
                    icon: Icons.assignment_outlined,
                    label: l10n.examsTitle,
                    onTap: () => context.push(AppRoutes.examSchedule),
                  ),
                // A parent reads their child's published results.
                if (active?.role == RoleCode.studentParent)
                  QuickAccessTile(
                    key: const Key('home.quick.results'),
                    icon: Icons.emoji_events_outlined,
                    label: l10n.resultsTitle,
                    onTap: () => context.push(AppRoutes.childResults),
                  ),
                // An Owner or an Admin checks and locks the marks teachers have submitted.
                if (active?.role == RoleCode.societyOwner || active?.role == RoleCode.institutionAdmin)
                  QuickAccessTile(
                    key: const Key('home.quick.marksVerify'),
                    icon: Icons.verified_outlined,
                    label: l10n.marksVerifyTitle,
                    onTap: () => context.push(AppRoutes.marksVerify),
                  ),
                // An Owner or an Admin follows up the enquiries of parents who may join (PRD 7.13).
                if (active?.role == RoleCode.societyOwner || active?.role == RoleCode.institutionAdmin)
                  QuickAccessTile(
                    key: const Key('home.quick.admissions'),
                    icon: Icons.how_to_reg_outlined,
                    label: l10n.admissionsTitle,
                    onTap: () => context.push(AppRoutes.admissions),
                  ),
                // An Owner, an Admin or a teacher takes registers; a parent reads their child's calendar.
                if (active != null)
                  QuickAccessTile(
                    key: const Key('home.quick.attendance'),
                    icon: Icons.fact_check_outlined,
                    label: l10n.attendanceTitle,
                    onTap: () => context.push(
                      active.role == RoleCode.studentParent ? AppRoutes.attendanceCalendar : AppRoutes.attendance,
                    ),
                  ),
                // Staff write the diary and a parent reads their child's.
                if (active != null)
                  QuickAccessTile(
                    key: const Key('home.quick.diary'),
                    icon: Icons.menu_book_outlined,
                    label: l10n.diaryTitle,
                    onTap: () => context.push(AppRoutes.diary),
                  ),
                // An Owner or an Admin keeps the banners of the home carousel (PRD 7.14).
                if (active?.role == RoleCode.societyOwner || active?.role == RoleCode.institutionAdmin)
                  QuickAccessTile(
                    key: const Key('home.quick.ads'),
                    icon: Icons.campaign_outlined,
                    label: l10n.adsManageTitle,
                    onTap: () => context.push(AppRoutes.ads),
                  ),
                QuickAccessTile(
                  key: const Key('home.quick.events'),
                  icon: Icons.event_outlined,
                  label: l10n.eventsTitle,
                  onTap: () => context.push(AppRoutes.events),
                ),
                // Notes are the person's own, in every role (PRD 7.10).
                QuickAccessTile(
                  key: const Key('home.quick.notes'),
                  icon: Icons.sticky_note_2_outlined,
                  label: l10n.notesTitle,
                  onTap: () => context.push(AppRoutes.notes),
                ),
                QuickAccessTile(
                  key: const Key('home.quick.checklists'),
                  icon: Icons.checklist_outlined,
                  label: l10n.checklistsTitle,
                  onTap: () => context.push(AppRoutes.checklists),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(l10n.homeComingSoon, style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}
