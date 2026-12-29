import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The screen around a body that is not a student form: a placeholder, an empty or a failed state, under [title], with
/// the [actions] of the top bar.
class StudentFrame extends StatelessWidget {
  const new({required this.title, required this.child, this.actions = const [], super.key});

  final String title;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          // Through maybePop, so a StaleCopyGuard around the screen is asked.
          AppTopBar(title: title, onBack: () => Navigator.maybePop(context), backTooltip: l10n.back, actions: actions),
          Expanded(child: child),
        ],
      ),
    );
  }
}
