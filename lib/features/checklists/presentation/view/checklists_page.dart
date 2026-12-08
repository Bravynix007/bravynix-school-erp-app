import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklists_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "My Checklists" (PRD 7.10): the person's own checklists as cards with their progress. Private to the person, in
/// every role.
class ChecklistsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ChecklistsBloc(getIt<ChecklistsRepository>())..add(const ChecklistsRequested()),
    child: const ChecklistsView(),
  );
}

class ChecklistsView extends StatelessWidget {
  const new({super.key});

  /// Opens the form for a new checklist, and reads the list again when it saved one.
  static Future<void> _add(BuildContext context) async {
    final bloc = context.read<ChecklistsBloc>();
    final saved = await context.push<Checklist>(AppRoutes.checklistForm);
    if (saved != null) bloc.add(const ChecklistsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ChecklistsBloc>();
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.checklistsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin, vertical: AppSpacing.xs),
            child: LayoutBuilder(
              // The room the label has, so a long word is drawn smaller at the largest text sizes, not broken.
              builder: (context, constraints) => AppButton(
                key: const Key('checklists.add'),
                label: l10n.checklistsAdd,
                icon: Icons.add,
                variant: AppButtonVariant.secondary,
                labelRoom: constraints.maxWidth - 2 * AppSpacing.md - 20 - AppSpacing.xs,
                onPressed: () => unawaited(_add(context)),
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<ChecklistsBloc, ChecklistsState>(
              builder: (context, state) => switch (state) {
                ChecklistsLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [96, 96, 96]),
                ChecklistsFailed(:final failure) => StatePanel.error(
                  key: const Key('checklists.failed'),
                  title: checklistErrorText(l10n, failure),
                  actionLabel: l10n.retry,
                  onAction: () => bloc.add(const ChecklistsRequested()),
                ),
                ChecklistsLoaded(:final checklists) when checklists.isEmpty => StatePanel.empty(
                  key: const Key('checklists.empty'),
                  title: l10n.checklistsEmptyTitle,
                  message: l10n.checklistsEmptyMessage,
                ),
                ChecklistsLoaded(:final checklists) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    0,
                    AppSpacing.screenMargin,
                    AppSpacing.screenMargin,
                  ),
                  children: [
                    for (final checklist in checklists) ...[
                      _ChecklistCard(
                        checklist: checklist,
                        onClosed: () => bloc.add(const ChecklistsRequested()),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ChecklistCard extends StatelessWidget {
  const new({required this.checklist, required this.onClosed});

  final Checklist checklist;

  /// Said when the checklist's screen closes: points may have been ticked or the checklist deleted, so the list is read
  /// again.
  final VoidCallback onClosed;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final when = Formatters.instant(checklist.updatedAt);
    return AppCard(
      key: ValueKey('checklists.item.${checklist.id}'),
      onTap: () async {
        await context.push<bool>(AppRoutes.checklist(checklist.id));
        onClosed();
      },
      child: LayoutBuilder(
        // A word wider than the line is shrunk to fit it rather than broken in half.
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              checklist.title,
              style: text.titleSmall,
              textScaler: fitWordScaler(context, checklist.title, text.titleSmall, constraints.maxWidth),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppProgressBar(
              value: checklist.percent / 100,
              semanticLabel: l10n.checklistProgressLabel(checklist.title, checklist.done, checklist.total),
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(
                  label: checklist.isCompleted ? l10n.checklistStatusCompleted : l10n.checklistStatusInProgress,
                  tone: checklist.isCompleted ? StatusTone.success : StatusTone.info,
                ),
                Text(l10n.checklistProgress(checklist.done, checklist.total), style: text.bodySmall),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              when,
              style: text.bodySmall,
              textScaler: fitWordScaler(context, when, text.bodySmall, constraints.maxWidth),
            ),
          ],
        ),
      ),
    );
  }
}
