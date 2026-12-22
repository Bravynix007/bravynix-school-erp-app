import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/logo_avatar.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/switcher_card.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/bloc/institution_scope_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The body of a setup screen that works on one Institution (academic years, classes): the Institution switcher over
/// the person's Institutions, and [builder]'s content for the one chosen. The content is rebuilt from scratch when the
/// choice changes, so what it loaded for the last Institution is never shown for the next.
class InstitutionScope extends StatelessWidget {
  const new({required this.builder, super.key});

  final Widget Function(BuildContext context, InstitutionSummary institution) builder;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        InstitutionScopeBloc(getIt<InstitutionsRepository>(), getIt<InstitutionChoiceStore>())
          ..add(const InstitutionScopeStarted()),
    child: InstitutionScopeView(builder: builder),
  );
}

class InstitutionScopeView extends StatelessWidget {
  const new({required this.builder, super.key});

  final Widget Function(BuildContext context, InstitutionSummary institution) builder;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<InstitutionScopeBloc, InstitutionScopeState>(
      builder: (context, state) => switch (state) {
        InstitutionScopeLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [64]),
        InstitutionScopeFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
          key: const Key('institutionScope.forbidden'),
          title: apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound),
        ),
        InstitutionScopeFailed(:final failure) => StatePanel.error(
          key: const Key('institutionScope.failed'),
          title: apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound),
          actionLabel: l10n.retry,
          onAction: () => context.read<InstitutionScopeBloc>().add(const InstitutionScopeStarted()),
        ),
        InstitutionScopeEmpty() => StatePanel.empty(
          title: l10n.institutionsEmptyTitle,
          message: l10n.institutionsEmptyMessage,
        ),
        InstitutionScopeReady(:final institutions, :final selected) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.screenMargin,
                AppSpacing.screenMargin,
                0,
              ),
              child: InstitutionSwitcher(institutions: institutions, selected: selected),
            ),
            // A new key per Institution rebuilds the content, so its Blocs start again for that Institution.
            Expanded(
              child: KeyedSubtree(key: ValueKey(selected.id), child: builder(context, selected)),
            ),
          ],
        ),
      },
    );
  }
}

/// Names the Institution a screen is about and, with more than one, lets the person switch. Needs an
/// [InstitutionScopeBloc] above it.
class InstitutionSwitcher extends StatelessWidget {
  const new({required this.institutions, required this.selected, this.chip = false, super.key});

  final List<InstitutionSummary> institutions;
  final InstitutionSummary selected;

  /// A pill for a bar (the home's), not a card, and one Institution is a pill too.
  final bool chip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // With one Institution there is nothing to switch to: its name is shown as a heading so it is still clear which
    // Institution the screen is about.
    if (institutions.length == 1 && !chip) {
      final heading = Semantics(
        header: true,
        child: Text(selected.name, style: Theme.of(context).textTheme.titleMedium),
      );
      if (selected.logoUrl == null || !avatarFitsBesideText(context)) return heading;
      return Row(
        children: [
          ExcludeSemantics(child: _logoOf(selected)),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: heading),
        ],
      );
    }
    final bloc = context.read<InstitutionScopeBloc>();
    return SwitcherCard<InstitutionSummary>(
      key: const Key('institutionScope.switcher'),
      options: institutions,
      selected: selected,
      idOf: (institution) => institution.id,
      titleOf: (institution) => institution.name,
      subtitleOf: (institution) => institution.code,
      leadingOf: chip
          ? (institution) =>
                LogoAvatar.network(name: institution.name, url: institution.logoUrl, size: AvatarSize.small)
          : _logoOf,
      chip: chip,
      hint: l10n.institutionSwitchHint,
      sheetTitle: l10n.institutionSwitchTitle,
      optionKeyPrefix: 'institutionScope.option',
      onSelected: (institution) => bloc.add(InstitutionScopeChosen(institution.id)),
    );
  }

  static Widget _logoOf(InstitutionSummary institution) =>
      LogoAvatar.network(name: institution.name, url: institution.logoUrl);
}
