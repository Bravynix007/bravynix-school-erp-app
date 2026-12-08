import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_progress.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/reason_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/selection_tile.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklists_repository.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/bloc/checklist_form_bloc.dart';
import 'package:bravynix_school_erp/features/checklists/presentation/view/checklist_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The longest title and point of a checklist (API design CHK-02).
const maxChecklistTitle = 150;
const maxChecklistPoint = 500;

/// One checklist (PRD 7.10): its points to tick, add and remove, Mark All Done, a new name and its deletion. Closes
/// with `true` when it was deleted.
class ChecklistPage extends StatelessWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ChecklistBloc(getIt<ChecklistsRepository>(), id)..add(const ChecklistRequested()),
    child: const ChecklistView(),
  );
}

class ChecklistView extends StatelessWidget {
  const new({super.key});

  static Future<void> _addPoint(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ChecklistBloc>();
    final text = await showReasonSheet(
      context,
      title: l10n.checklistAddPointTitle,
      message: l10n.checklistAddPointMessage,
      fieldLabel: l10n.checklistPointLabel,
      tooShort: l10n.checklistPointTooShort,
      confirmLabel: l10n.checklistPointAdd,
      cancelLabel: l10n.cancel,
      keyPrefix: 'checklist.addPoint',
    );
    if (text != null) bloc.add(ChecklistItemAdded(text));
  }

  static Future<void> _rename(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ChecklistBloc>();
    final title = await showReasonSheet(
      context,
      title: l10n.checklistRename,
      message: l10n.checklistRenameMessage,
      fieldLabel: l10n.checklistNameLabel,
      tooShort: l10n.checklistNameTooShort,
      confirmLabel: l10n.checklistRenameConfirm,
      cancelLabel: l10n.cancel,
      keyPrefix: 'checklist.rename',
      maxLength: maxChecklistTitle,
    );
    if (title != null) bloc.add(ChecklistRenamed(title));
  }

  static Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ChecklistBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.checklistDeleteTitle,
      message: l10n.checklistDeleteMessage,
      confirmLabel: l10n.checklistDeleteConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (confirmed ?? false) bloc.add(const ChecklistDeleteConfirmed());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<ChecklistBloc>();
    return BlocConsumer<ChecklistBloc, ChecklistState>(
      listenWhen: (previous, current) => current is ChecklistDeleted,
      listener: (context, _) {
        AppSnackbar.show(context, message: l10n.checklistDeleted, kind: AppSnackbarKind.success);
        context.pop(true);
      },
      builder: (context, state) {
        final shown = state is ChecklistShown ? state : null;
        return Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: l10n.checklistTitle,
                onBack: () => context.pop(),
                backTooltip: l10n.back,
                actions: [
                  if (shown != null) ...[
                    AppIconButton(
                      key: const Key('checklist.rename'),
                      icon: Icons.edit_outlined,
                      tooltip: l10n.checklistRename,
                      onPressed: shown.busy ? null : () => unawaited(_rename(context)),
                    ),
                    AppIconButton(
                      key: const Key('checklist.delete'),
                      icon: Icons.delete_outline,
                      tooltip: l10n.checklistDelete,
                      onPressed: shown.busy ? null : () => unawaited(_confirmDelete(context)),
                    ),
                  ],
                ],
              ),
              Expanded(
                child: switch (state) {
                  ChecklistLoading() || ChecklistDeleted() => SkeletonCards(
                    semanticLabel: l10n.loading,
                    heights: const [96, 56, 56],
                  ),
                  ChecklistFailed(:final failure) => StatePanel.error(
                    key: const Key('checklist.failed'),
                    title: checklistErrorText(l10n, failure),
                    actionLabel: l10n.retry,
                    onAction: () => bloc.add(const ChecklistRequested()),
                  ),
                  ChecklistShown() => _Shown(shown: state),
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Shown extends StatelessWidget {
  const new({required this.shown});

  final ChecklistShown shown;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final bloc = context.read<ChecklistBloc>();
    final checklist = shown.checklist;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        if (shown.failure case final failure?) ...[
          InlineMessage.error(checklistErrorText(l10n, failure), key: const Key('checklist.error')),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          child: LayoutBuilder(
            // A word wider than the line is shrunk to fit it rather than broken in half.
            builder: (context, constraints) => Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  checklist.title,
                  key: const Key('checklist.title'),
                  style: text.titleMedium,
                  textScaler: fitWordScaler(context, checklist.title, text.titleMedium, constraints.maxWidth),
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
                      key: const Key('checklist.status'),
                      label: checklist.isCompleted ? l10n.checklistStatusCompleted : l10n.checklistStatusInProgress,
                      tone: checklist.isCompleted ? StatusTone.success : StatusTone.info,
                    ),
                    Text(l10n.checklistProgress(checklist.done, checklist.total), style: text.bodySmall),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (checklist.items.isEmpty)
          Text(l10n.checklistNoPoints, key: const Key('checklist.noPoints'), style: text.bodyMedium)
        else
          for (final item in checklist.items)
            _PointRow(
              key: ValueKey('checklist.item.${item.id}'),
              item: item,
              enabled: !shown.busy,
              onToggled: (done) => bloc.add(ChecklistItemToggled(item.id, done: done)),
              onRemoved: () => bloc.add(ChecklistItemRemoved(item.id)),
            ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          key: const Key('checklist.addPoint'),
          label: l10n.checklistAddPoint,
          icon: Icons.add,
          variant: AppButtonVariant.secondary,
          onPressed: shown.busy || checklist.total >= maxChecklistItems
              ? null
              : () => unawaited(ChecklistView._addPoint(context)),
        ),
        if (!checklist.isCompleted && checklist.items.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          AppButton(
            key: const Key('checklist.markAllDone'),
            label: l10n.checklistMarkAllDone,
            icon: Icons.done_all,
            loading: shown.busy,
            onPressed: shown.busy ? null : () => bloc.add(const ChecklistAllMarkedDone()),
          ),
        ],
      ],
    );
  }
}

class _PointRow extends StatelessWidget {
  const new({
    required this.item,
    required this.enabled,
    required this.onToggled,
    required this.onRemoved,
    super.key,
  });

  final ChecklistItem item;
  final bool enabled;
  final ValueChanged<bool> onToggled;
  final VoidCallback onRemoved;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Row(
      children: [
        Expanded(
          child: AppCheckboxTile(
            title: item.text,
            value: item.isDone,
            onChanged: enabled ? onToggled : null,
          ),
        ),
        AppIconButton(
          key: ValueKey('checklist.remove.${item.id}'),
          icon: Icons.close,
          tooltip: l10n.checklistRemovePoint,
          onPressed: enabled ? onRemoved : null,
        ),
      ],
    );
  }
}
