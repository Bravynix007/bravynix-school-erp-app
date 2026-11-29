import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_band.dart';
import 'package:bravynix_school_erp/features/grade_bands/domain/grade_bands_repository.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/bloc/grade_bands_bloc.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_form_page.dart';
import 'package:bravynix_school_erp/features/grade_bands/presentation/view/grade_band_text.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Grade bands: the grades of the chosen Institution, the highest first (GRD-01). Owners and Institution
/// Admins reach School setup, and both may add, change and deactivate (API design 9.4).
class GradeBandsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.gradeBandsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              builder: (context, institution) => BlocProvider(
                create: (_) =>
                    GradeBandsBloc(getIt<GradeBandsRepository>(), institution.id)..add(const ListRequested()),
                child: const GradeBandsView(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The grade bands of one Institution, under the switcher.
class GradeBandsView extends StatelessWidget {
  const new({super.key});

  Future<void> _openForm(BuildContext context, {GradeBand? band}) async {
    final bloc = context.read<GradeBandsBloc>();
    final saved = await context.push<bool>(
      AppRoutes.gradeBandForm,
      extra: GradeBandFormArgs(institutionId: bloc.institutionId, band: band),
    );
    if (saved ?? false) bloc.add(const ListRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<GradeBandsBloc, ListState<GradeBand>>(
      listenWhen: (previous, current) => current is ListLoaded<GradeBand> && current.changed != null,
      listener: (context, state) =>
          AppSnackbar.show(context, message: l10n.gradeBandDeactivated, kind: AppSnackbarKind.success),
      builder: (context, state) => switch (state) {
        ListLoading<GradeBand>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [96, 96]),
        ListFailed<GradeBand>(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
          key: const Key('gradeBands.forbidden'),
          title: gradeBandErrorText(l10n, failure),
        ),
        ListFailed<GradeBand>(:final failure) => StatePanel.error(
          key: const Key('gradeBands.failed'),
          title: gradeBandErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<GradeBandsBloc>().add(const ListRequested()),
        ),
        ListLoaded<GradeBand>(:final items) when items.isEmpty => StatePanel.empty(
          title: l10n.gradeBandsEmptyTitle,
          message: l10n.gradeBandsEmptyMessage,
          actionLabel: l10n.gradeBandAdd,
          onAction: () => _openForm(context),
        ),
        ListLoaded<GradeBand>() => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          children: [
            if (state.actionFailure case final failure?) ...[
              InlineMessage.error(gradeBandErrorText(l10n, failure), key: const Key('gradeBands.actionFailed')),
              const SizedBox(height: AppSpacing.sm),
            ],
            InlineMessage.info(l10n.gradeBandsRule, key: const Key('gradeBands.rule')),
            const SizedBox(height: AppSpacing.sm),
            AppButton(
              key: const Key('gradeBands.add'),
              label: l10n.gradeBandAdd,
              icon: Icons.add,
              variant: AppButtonVariant.secondary,
              onPressed: () => _openForm(context),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final band in state.items) ...[
              _BandCard(
                band: band,
                busy: state.busyId == band.id,
                locked: state.busyId != null,
                onEdit: () => _openForm(context, band: band),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      },
    );
  }
}

class _BandCard extends StatelessWidget {
  const new({required this.band, required this.busy, required this.locked, required this.onEdit});

  final GradeBand band;

  /// A change to this band is on its way.
  final bool busy;

  /// A change to any band is on its way, so no card starts another.
  final bool locked;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppCard(
      key: ValueKey('gradeBand.${band.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(band.name, style: text.titleMedium),
              if (band.gradePoint case final point?) StatusChip(label: l10n.gradeBandPoint(gradeNumberText(point))),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.gradeBandRange(gradeNumberText(band.minPercentage), gradeNumberText(band.maxPercentage)),
            style: text.bodyMedium,
          ),
          if (band.description case final description?) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(description, style: text.bodyMedium),
          ],
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                key: ValueKey('gradeBand.edit.${band.id}'),
                label: l10n.gradeBandEdit,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: locked ? null : onEdit,
              ),
              AppButton(
                key: ValueKey('gradeBand.deactivate.${band.id}'),
                label: l10n.gradeBandDeactivate,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                loading: busy,
                onPressed: locked ? null : () => _confirmDeactivate(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeactivate(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GradeBandsBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.gradeBandDeactivateTitle(band.name),
      message: l10n.gradeBandDeactivateMessage,
      confirmLabel: l10n.gradeBandDeactivate,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed ?? false) bloc.add(GradeBandDeactivated(band));
  }
}
