import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/bloc/institutions_bloc.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/board_name.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Institutions: the Institutions the signed-in Owner or Institution Admin can work in (INS-01). Only an
/// Owner can add one (INS-02); the API refuses anyone else, so the button is hidden for convenience only.
class InstitutionsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final isOwner = context.watch<SessionBloc>().state.isSocietyOwner;
    return BlocProvider(
      create: (_) => InstitutionsBloc(getIt<InstitutionsRepository>())..add(const InstitutionsRequested()),
      child: InstitutionsView(canAdd: isOwner),
    );
  }
}

class InstitutionsView extends StatelessWidget {
  const new({required this.canAdd, super.key});

  final bool canAdd;

  /// An added Institution joins the list, so it is read again when the form closes with true.
  static Future<void> _add(BuildContext context) async {
    final bloc = context.read<InstitutionsBloc>();
    final saved = await context.push<bool>(AppRoutes.institutionNew);
    if (saved ?? false) bloc.add(const InstitutionsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: l10n.institutionsTitle,
            onBack: () => context.pop(),
            backTooltip: l10n.back,
            actions: [
              if (canAdd)
                AppIconButton(
                  key: const Key('institutions.add'),
                  icon: Icons.add,
                  tooltip: l10n.institutionAdd,
                  onPressed: () => _add(context),
                ),
            ],
          ),
          Expanded(
            child: BlocBuilder<InstitutionsBloc, InstitutionsState>(
              builder: (context, state) => switch (state) {
                InstitutionsLoading() => SkeletonCards(
                  semanticLabel: AppLocalizations.of(context).loading,
                  heights: const [88, 88, 88],
                ),
                InstitutionsFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                  key: const Key('institutions.forbidden'),
                  title: apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound),
                ),
                InstitutionsFailed(:final failure) => StatePanel.error(
                  key: const Key('institutions.failed'),
                  title: apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound),
                  actionLabel: l10n.retry,
                  onAction: () => context.read<InstitutionsBloc>().add(const InstitutionsRequested()),
                ),
                InstitutionsLoaded(:final institutions) when institutions.isEmpty => StatePanel.empty(
                  title: l10n.institutionsEmptyTitle,
                  message: l10n.institutionsEmptyMessage,
                  actionLabel: canAdd ? l10n.institutionAdd : null,
                  onAction: canAdd ? () => _add(context) : null,
                ),
                InstitutionsLoaded(:final institutions) => _Institutions(institutions: institutions),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Institutions extends StatelessWidget {
  const new({required this.institutions});

  final List<InstitutionSummary> institutions;

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.all(AppSpacing.screenMargin),
    children: [
      for (final institution in institutions) ...[
        _InstitutionCard(institution: institution),
        const SizedBox(height: AppSpacing.xs),
      ],
    ],
  );
}

class _InstitutionCard extends StatelessWidget {
  const new({required this.institution});

  final InstitutionSummary institution;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final secondary = text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final detail = [
      ?institution.place,
      if (institution.board case final board?) boardName(l10n, board),
    ].join(' · ');
    return AppCard(
      key: ValueKey('institution.${institution.id}'),
      onTap: () async {
        // A deactivated Institution leaves the list, so it is read again when the detail closes with true.
        final changed = await context.push<bool>(AppRoutes.institution(institution.id));
        if (changed == true && context.mounted) context.read<InstitutionsBloc>().add(const InstitutionsRequested());
      },
      child: Row(
        children: [
          // A row leaves the logo out at the largest text sizes, as it does a person's avatar.
          if (avatarFitsBesideText(context)) ...[
            ExcludeSemantics(
              child: LogoAvatar.network(name: institution.name, url: institution.logoUrl),
            ),
            const SizedBox(width: AppSpacing.sm),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(institution.name, style: text.titleMedium),
                const SizedBox(height: AppSpacing.xxs),
                Text(institution.code, style: AppTextStyles.code.copyWith(color: secondary?.color)),
                if (detail.isNotEmpty) Text(detail, style: secondary),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
