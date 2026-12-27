import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Profile → School setup (decision 3, Phase 3): where an Owner or an Institution Admin sets the school up. Each
/// setup screen is listed here as it lands.
class SchoolSetupPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.schoolSetupTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              children: [
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.institutions'),
                    icon: Icons.apartment_outlined,
                    title: l10n.institutionsTitle,
                    subtitle: l10n.institutionsDetail,
                    onTap: () => context.push(AppRoutes.institutions),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.academicYears'),
                    icon: Icons.event_outlined,
                    title: l10n.academicYearsTitle,
                    subtitle: l10n.academicYearsDetail,
                    onTap: () => context.push(AppRoutes.academicYears),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.timeSlots'),
                    icon: Icons.schedule_outlined,
                    title: l10n.timeSlotsTitle,
                    subtitle: l10n.timeSlotsDetail,
                    onTap: () => context.push(AppRoutes.timeSlots),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.subjects'),
                    icon: Icons.menu_book_outlined,
                    title: l10n.subjectsTitle,
                    subtitle: l10n.subjectsDetail,
                    onTap: () => context.push(AppRoutes.subjects),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.gradeBands'),
                    icon: Icons.grade_outlined,
                    title: l10n.gradeBandsTitle,
                    subtitle: l10n.gradeBandsDetail,
                    onTap: () => context.push(AppRoutes.gradeBands),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.fees'),
                    icon: Icons.account_balance_wallet_outlined,
                    title: l10n.feesTitle,
                    subtitle: l10n.feesDetail,
                    onTap: () => context.push(AppRoutes.fees),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.feeReceipt'),
                    icon: Icons.receipt_long_outlined,
                    title: l10n.feeReceiptTitle,
                    subtitle: l10n.feeReceiptDetail,
                    onTap: () => context.push(AppRoutes.feeReceipt),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.exams'),
                    icon: Icons.assignment_outlined,
                    title: l10n.examsTitle,
                    subtitle: l10n.examsDetail,
                    onTap: () => context.push(AppRoutes.exams),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.classes'),
                    icon: Icons.class_outlined,
                    title: l10n.classesTitle,
                    subtitle: l10n.classesDetail,
                    onTap: () => context.push(AppRoutes.classes),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.staff'),
                    icon: Icons.groups_outlined,
                    title: l10n.staffTitle,
                    subtitle: l10n.staffDetail,
                    onTap: () => context.push(AppRoutes.staff),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  child: MenuListTile(
                    key: const Key('schoolSetup.students'),
                    icon: Icons.school_outlined,
                    title: l10n.studentsTitle,
                    subtitle: l10n.studentsDetail,
                    onTap: () => context.push(AppRoutes.students),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
