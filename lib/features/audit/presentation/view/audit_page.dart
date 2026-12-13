import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/storage/institution_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_repository.dart';
import 'package:bravynix_school_erp/features/audit/presentation/bloc/audit_bloc.dart';
import 'package:bravynix_school_erp/features/audit/presentation/view/audit_entry_sheet.dart';
import 'package:bravynix_school_erp/features/audit/presentation/view/audit_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institution.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/bloc/institution_scope_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Society's audit log for its Owner (PRD 7.16, AUD-01): every change, newest first, with who made it, when, and what
/// it held before and after. Narrowed by Institution and days.
class AuditPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => AuditBloc(getIt<AuditRepository>())..add(const AuditRequested(AuditFilter()))),
      // Only the list of Institutions is read from this one, for the filter; which one is chosen is not used here.
      BlocProvider(
        create: (_) =>
            InstitutionScopeBloc(getIt<InstitutionsRepository>(), getIt<InstitutionChoiceStore>())
              ..add(const InstitutionScopeStarted()),
      ),
    ],
    child: const AuditView(),
  );
}

class AuditView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.auditTitle)),
      body: BlocBuilder<AuditBloc, AuditState>(
        builder: (context, state) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          children: [
            _Filters(filter: state.filter),
            const SizedBox(height: AppSpacing.sm),
            ..._content(context, l10n, state),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n, AuditState state) {
    final bloc = context.read<AuditBloc>();
    return switch (state) {
      // The list around the placeholders scrolls on its own, so they get a height of their own.
      AuditLoading() => [
        SizedBox(
          height: 280,
          child: SkeletonCards(semanticLabel: l10n.loading, heights: const [88, 88, 88]),
        ),
      ],
      AuditFailed(:final failure, :final filter) => [
        if (failure.code == 'FORBIDDEN')
          StatePanel.forbidden(key: const Key('audit.forbidden'), title: l10n.errorForbidden)
        else
          StatePanel.error(
            key: const Key('audit.failed'),
            title: apiErrorText(l10n, failure, notFound: l10n.errorInstitutionNotFound),
            actionLabel: l10n.retry,
            onAction: () => bloc.add(AuditRequested(filter)),
          ),
      ],
      AuditLoaded(:final entries) when entries.isEmpty => [
        StatePanel.empty(title: l10n.auditEmptyTitle, message: l10n.auditEmptyMessage),
      ],
      final AuditLoaded loaded => [
        for (final entry in loaded.entries) ...[
          _EntryCard(entry: entry),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (loaded.moreFailure case final failure?) ...[
          InlineMessage.error(
            apiErrorText(l10n, failure, notFound: l10n.errorGeneric),
            key: const Key('audit.moreFailed'),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (loaded.hasMore)
          AppButton(
            key: const Key('audit.more'),
            label: loaded.moreFailure == null ? l10n.inboxLoadMore : l10n.retry,
            variant: AppButtonVariant.secondary,
            loading: loaded.loadingMore,
            onPressed: () => bloc.add(const AuditMoreRequested()),
          ),
      ],
    };
  }
}

class _Filters extends StatelessWidget {
  const new({required this.filter});

  final AuditFilter filter;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<AuditBloc>();
    final institutions = switch (context.watch<InstitutionScopeBloc>().state) {
      InstitutionScopeReady(:final institutions) => institutions,
      _ => const <InstitutionSummary>[],
    };
    void change(AuditFilter next) => bloc.add(AuditRequested(next));
    // A day to the right of "to" or to the left of "from" would be refused, so the calendars do not offer it.
    final first = DateTime(2000);
    final last = DateTime(2100);
    Future<void> pickFrom() async {
      final day = await pickSchoolDay(
        context,
        firstDay: first,
        lastDay: filter.to == null ? last : Formatters.parseDay(filter.to!) ?? last,
        day: filter.from,
      );
      if (day != null) change(filter.copyWith(from: () => day));
    }

    Future<void> pickTo() async {
      final day = await pickSchoolDay(
        context,
        firstDay: filter.from == null ? first : Formatters.parseDay(filter.from!) ?? first,
        lastDay: last,
        day: filter.to,
      );
      if (day != null) change(filter.copyWith(to: () => day));
    }

    Future<void> pickInstitution() async {
      final chosen = await showChoiceSheet(
        context,
        title: l10n.auditFilterInstitution,
        options: [for (final institution in institutions) (id: institution.id, name: institution.name)],
        selected: filter.institutionId,
        keyPrefix: 'audit.institution',
        anyLabel: l10n.auditFilterAnyInstitution,
      );
      if (chosen != null) change(filter.copyWith(institutionId: () => chosen.id));
    }

    return AppFilterBar(
      key: const Key('audit.filters'),
      clearLabel: l10n.studentsFiltersClear,
      pillHint: l10n.admissionsFiltersHint,
      onClear: filter.isEmpty ? null : () => change(const AuditFilter()),
      filters: [
        // With one Institution there is nothing to choose between.
        if (institutions.length > 1)
          AppFilter(
            label: l10n.auditFilterInstitution,
            value: institutions.where((item) => item.id == filter.institutionId).map((item) => item.name).firstOrNull,
            onTap: () => unawaited(pickInstitution()),
          ),
        AppFilter(
          label: l10n.auditFilterFrom,
          value: filter.from == null ? null : Formatters.schoolDate(filter.from!),
          onTap: () => unawaited(pickFrom()),
        ),
        AppFilter(
          label: l10n.auditFilterTo,
          value: filter.to == null ? null : Formatters.schoolDate(filter.to!),
          onTap: () => unawaited(pickTo()),
        ),
      ],
    );
  }
}

class _EntryCard extends StatelessWidget {
  const new({required this.entry});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppCard(
      key: ValueKey('audit.entry.${entry.id}'),
      onTap: () => unawaited(showAuditEntry(context, entry)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(AuditText.action(entry.action), style: text.titleSmall),
          Text(AuditText.actor(l10n, entry.actor), style: text.bodyMedium),
          Text(Formatters.instant(entry.createdAt), style: text.bodySmall),
          const SizedBox(height: AppSpacing.xxs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              StatusChip(label: AuditText.outcome(l10n, entry.outcome), tone: AuditText.tone(entry.outcome)),
              if (entry.actor.viaSupportAccess) StatusChip(label: l10n.auditViaSupport, tone: StatusTone.info),
            ],
          ),
        ],
      ),
    );
  }
}
