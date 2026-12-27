import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/menu_list_tile.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/role_titles.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/language/presentation/language_choice.dart';
import 'package:bravynix_school_erp/features/theme/presentation/accent_picker.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Profile (PRD 6.3): who is signed in, the role in use, the theme colour, the language, switching role, log out.
class ProfilePage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<SessionBloc>().state;
    if (state is! SessionAuthenticated) return const SizedBox.shrink();
    final session = state.session;
    final person = session.person;
    final active = session.activeContext;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          AppTopBar(title: l10n.profileTitle),
          Expanded(
            child: ListView(
              // Clear of the navigation that floats over the tab.
              padding: const EdgeInsets.all(AppSpacing.screenMargin).copyWith(
                bottom: AppSpacing.screenMargin + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          AppAvatar(name: person.displayName, size: AvatarSize.large),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text(person.displayName, style: Theme.of(context).textTheme.titleLarge)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      KeyValueRow(label: l10n.profileEmail, value: person.email),
                      if (active != null) KeyValueRow(label: l10n.profileRole, value: roleTitle(l10n, active.role)),
                      if (active?.societyName case final society?)
                        KeyValueRow(label: l10n.profileSociety, value: society),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                const AccentPicker(),
                const SizedBox(height: AppSpacing.md),
                const LanguageMenuTile(),
                if (session.contexts.length > 1)
                  MenuListTile(
                    key: const Key('profile.switchRole'),
                    icon: Icons.swap_horiz,
                    title: l10n.switchRole,
                    subtitle: l10n.switchRoleDetail,
                    onTap: () => context.push(AppRoutes.chooseRole),
                  ),
                // Setting up the school is for the Owners and the Institution Admins; the API checks every call.
                if (active?.role case RoleCode.societyOwner || RoleCode.institutionAdmin)
                  MenuListTile(
                    key: const Key('profile.schoolSetup'),
                    icon: Icons.school_outlined,
                    title: l10n.schoolSetupTitle,
                    subtitle: l10n.schoolSetupDetail,
                    onTap: () => context.push(AppRoutes.schoolSetup),
                  ),
                // A teacher sees the students of their own sections; the API checks every call.
                if (active?.role == RoleCode.teacherStaff)
                  MenuListTile(
                    key: const Key('profile.classroom'),
                    icon: Icons.groups_outlined,
                    title: l10n.classroomTitle,
                    subtitle: l10n.classroomDetail,
                    onTap: () => context.push(AppRoutes.classroom),
                  ),
                if (state.teacherStaffMemberId != null)
                  MenuListTile(
                    key: const Key('profile.staffRecord'),
                    icon: Icons.badge_outlined,
                    title: l10n.staffOwnTitle,
                    subtitle: l10n.staffOwnDetail,
                    onTap: () => context.push(AppRoutes.ownStaffRecord),
                  ),
                // Only the Owners of a Society are charged for it; the API refuses every other role (API design 10.22).
                if (active?.role == RoleCode.societyOwner)
                  MenuListTile(
                    key: const Key('profile.platformDues'),
                    icon: Icons.receipt_long_outlined,
                    title: l10n.platformDuesTitle,
                    subtitle: l10n.platformDuesDetail,
                    onTap: () => context.push(AppRoutes.platformDues),
                  ),
                MenuListTile(
                  key: const Key('profile.logOut'),
                  icon: Icons.logout,
                  title: l10n.logOut,
                  destructive: true,
                  onTap: () => context.read<SessionBloc>().add(const SessionLogoutRequested()),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
