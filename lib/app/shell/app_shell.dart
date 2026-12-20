import 'package:bravynix_school_erp/core/widgets/aurora_backdrop.dart';
import 'package:bravynix_school_erp/core/widgets/glass_pill_nav.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// What the signed-in person sees around the two tabs, Home and Profile: the aurora behind them and the glass
/// navigation floating over them. Every other screen is opened on top of this and covers it, so a module screen has
/// no navigation bar of its own to carry.
class AppShell extends StatelessWidget {
  const new({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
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
        bottomNavigationBar: GlassPillNav(
          items: [
            PillNavItem(icon: Icons.home_outlined, selectedIcon: Icons.home, label: l10n.homeTitle),
            PillNavItem(icon: Icons.person_outline, selectedIcon: Icons.person, label: l10n.profileTitle),
          ],
          currentIndex: navigationShell.currentIndex,
          // Tapping the tab you are on goes back to the top of it.
          onSelected: (index) =>
              navigationShell.goBranch(index, initialLocation: index == navigationShell.currentIndex),
        ),
      ),
    );
  }
}
