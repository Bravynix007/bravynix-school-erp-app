import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/glass_dock_nav.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What the signed-in person sees around the two tabs, Home and Profile: the aurora behind them and the glass dock
/// floating over them, with the person's own avatar for Profile. A parent's dock also carries Chat Buddy in its middle.
/// Every other screen is opened on top of this and covers it, so a module screen has no navigation bar of its own to
/// carry.
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = switch (context.watch<SessionBloc>().state) {
      SessionAuthenticated(:final session) => session,
      _ => null,
    };
    // Back on Profile goes to Home; only on Home does it leave the app.
    return PopScope(
      canPop: navigationShell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) navigationShell.goBranch(0);
      },
      child: Scaffold(
        // The tabs run under the navigation, so content scrolls past it and shows through the glass.
        extendBody: true,
        backgroundColor: Colors.transparent,
        body: AuroraBackdrop(child: navigationShell),
        bottomNavigationBar: GlassDockNav(
          items: [
            DockNavItem.icon(icon: Icons.home_outlined, selectedIcon: Icons.home, label: l10n.homeTitle),
            DockNavItem.avatar(avatarName: session?.person.displayName ?? '', label: l10n.profileTitle),
          ],
          currentIndex: navigationShell.currentIndex,
          onSelected: navigationShell.goBranch,
          // Chat Buddy is for a student's parent, about a child whose data is open (PRD 7.15).
          action: session?.activeContext?.role == RoleCode.studentParent && _chatOpen(context)
              ? DockAction(
                  icon: Icons.auto_awesome,
                  label: l10n.aiChatOpen,
                  onPressed: () => context.push(AppRoutes.aiChat),
                )
              : null,
        ),
      ),
    );
  }
}

/// The child chosen may be talked about: their data is not blocked and they have not left owing fees only.
bool _chatOpen(BuildContext context) => switch (context.watch<ActiveChildBloc>().state) {
  ActiveChildReady(:final selected) => !selected.isBlocked && !selected.feesOnly,
  _ => false,
};
