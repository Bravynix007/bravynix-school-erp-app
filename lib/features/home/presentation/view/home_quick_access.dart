import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/quick_access_tile.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/home/presentation/view/home_section.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The Quick Access grid of the home (PRD 6.2): the screens a role works in, whatever the cards above could read.
class HomeQuickAccess extends StatelessWidget {
  const new({required this.active, required this.feesOnly, required this.open, super.key});

  final AuthContext? active;

  /// A child who has left and still owes shows the Fees tab only: every other screen of theirs is closed.
  final bool feesOnly;
  final HomeOpen open;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final active = this.active;
    final isParent = active?.role == RoleCode.studentParent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.quickAccessTitle),
        const SizedBox(height: AppSpacing.xs),
        QuickAccessGrid(
          tiles: [
            if (isParent)
              QuickAccessTile(
                key: const Key('home.quick.fees'),
                icon: Icons.account_balance_wallet_outlined,
                label: l10n.feesTabTitle,
                onTap: () => open(AppRoutes.childFees),
              ),
            if (!feesOnly) ...[
              // A teacher reads their own week and a parent their child's; an Owner or an Admin opens a section's.
              if (active?.role == RoleCode.teacherStaff || active?.role == RoleCode.studentParent)
                QuickAccessTile(
                  key: const Key('home.quick.timetable'),
                  icon: Icons.calendar_view_week_outlined,
                  label: l10n.timetableTitle,
                  onTap: () => open(AppRoutes.timetable),
                ),
              // A teacher reads the papers they mark and invigilate and a parent their child's datesheet.
              if (active?.role == RoleCode.teacherStaff || active?.role == RoleCode.studentParent)
                QuickAccessTile(
                  key: const Key('home.quick.exams'),
                  icon: Icons.assignment_outlined,
                  label: l10n.examsTitle,
                  onTap: () => open(AppRoutes.examSchedule),
                ),
              // A parent reads their child's published results.
              if (active?.role == RoleCode.studentParent)
                QuickAccessTile(
                  key: const Key('home.quick.results'),
                  icon: Icons.emoji_events_outlined,
                  label: l10n.resultsTitle,
                  onTap: () => open(AppRoutes.childResults),
                ),
              // An Owner or an Admin checks and locks the marks teachers have submitted.
              if (active?.role == RoleCode.societyOwner || active?.role == RoleCode.institutionAdmin)
                QuickAccessTile(
                  key: const Key('home.quick.marksVerify'),
                  icon: Icons.verified_outlined,
                  label: l10n.marksVerifyTitle,
                  onTap: () => open(AppRoutes.marksVerify),
                ),
              // An Owner or an Admin follows up the enquiries of parents who may join; a teacher, those given to them
              // (PRD 6.2, 7.13).
              if (active?.role == RoleCode.societyOwner ||
                  active?.role == RoleCode.institutionAdmin ||
                  active?.role == RoleCode.teacherStaff)
                QuickAccessTile(
                  key: const Key('home.quick.admissions'),
                  icon: Icons.how_to_reg_outlined,
                  label: l10n.admissionsTitle,
                  onTap: () => open(AppRoutes.admissions),
                ),
              // An Owner, an Admin or a teacher takes registers; a parent reads their child's calendar.
              if (active != null)
                QuickAccessTile(
                  key: const Key('home.quick.attendance'),
                  icon: Icons.fact_check_outlined,
                  label: l10n.attendanceTitle,
                  onTap: () => open(
                    active.role == RoleCode.studentParent ? AppRoutes.attendanceCalendar : AppRoutes.attendance,
                  ),
                ),
              // Staff write the diary and a parent reads their child's.
              if (active != null)
                QuickAccessTile(
                  key: const Key('home.quick.diary'),
                  icon: Icons.menu_book_outlined,
                  label: l10n.diaryTitle,
                  onTap: () => open(AppRoutes.diary),
                ),
              // An Owner or an Admin keeps the banners of the home carousel (PRD 7.14).
              if (active?.role == RoleCode.societyOwner || active?.role == RoleCode.institutionAdmin)
                QuickAccessTile(
                  key: const Key('home.quick.ads'),
                  icon: Icons.campaign_outlined,
                  label: l10n.adsManageTitle,
                  onTap: () => open(AppRoutes.ads),
                ),
              // An Owner or an Admin reads the answers of the assistant that parents reported (PRD 7.15).
              if (active?.role == RoleCode.societyOwner || active?.role == RoleCode.institutionAdmin)
                QuickAccessTile(
                  key: const Key('home.quick.aiReports'),
                  icon: Icons.flag_outlined,
                  label: l10n.aiReportsTitle,
                  onTap: () => open(AppRoutes.aiReports),
                ),
              // Only the Owner reads the Society's audit log (PRD 7.16).
              if (active?.role == RoleCode.societyOwner)
                QuickAccessTile(
                  key: const Key('home.quick.audit'),
                  icon: Icons.history_outlined,
                  label: l10n.auditTitle,
                  onTap: () => open(AppRoutes.audit),
                ),
              QuickAccessTile(
                key: const Key('home.quick.events'),
                icon: Icons.event_outlined,
                label: l10n.eventsTitle,
                onTap: () => open(AppRoutes.events),
              ),
              // Notes are the person's own, in every role (PRD 7.10).
              QuickAccessTile(
                key: const Key('home.quick.notes'),
                icon: Icons.sticky_note_2_outlined,
                label: l10n.notesTitle,
                onTap: () => open(AppRoutes.notes),
              ),
              QuickAccessTile(
                key: const Key('home.quick.checklists'),
                icon: Icons.checklist_outlined,
                label: l10n.checklistsTitle,
                onTap: () => open(AppRoutes.checklists),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
