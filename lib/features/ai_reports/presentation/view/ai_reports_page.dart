import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/bloc/ai_reports_bloc.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/view/ai_report_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The AI reports of the schools of an Owner or an Admin (PRD 7.15, AI-05): the answers that students or parents reported, newest first,
/// narrowed by status. Each opens to what BravyNix did about it; the chat itself is only BravyNix's to read.
class AiReportsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AiReportsBloc(getIt<AiReportsRepository>())..add(const AiReportsRequested()),
    child: const AiReportsView(),
  );
}

class AiReportsView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.aiReportsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocBuilder<AiReportsBloc, AiReportsState>(
              builder: (context, state) => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: [
                  Text(l10n.aiReportsIntro, style: Theme.of(context).textTheme.bodyMedium),
                  const SizedBox(height: AppSpacing.sm),
                  ChoiceChipGroup<AiReportStatus?>(
                    key: const Key('aiReports.status'),
                    options: const [null, ...AiReportStatus.values],
                    labelOf: (status) => status == null ? l10n.aiReportsStatusAll : aiReportStatusText(l10n, status),
                    selected: state.status,
                    onSelected: (status) => context.read<AiReportsBloc>().add(AiReportsRequested(status: status)),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  ..._content(context, l10n, state),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _content(BuildContext context, AppLocalizations l10n, AiReportsState state) {
    final bloc = context.read<AiReportsBloc>();
    return switch (state) {
      // The list around the placeholders scrolls on its own, so they get a height of their own.
      AiReportsLoading() => [
        SizedBox(
          height: 280,
          child: SkeletonCards(semanticLabel: l10n.loading, heights: const [88, 88, 88]),
        ),
      ],
      AiReportsFailed(:final failure, :final status) => [
        if (failure.code == 'FORBIDDEN')
          StatePanel.forbidden(key: const Key('aiReports.forbidden'), title: l10n.errorForbidden)
        else
          StatePanel.error(
            key: const Key('aiReports.failed'),
            title: apiErrorText(l10n, failure, notFound: l10n.errorGeneric),
            actionLabel: l10n.retry,
            onAction: () => bloc.add(AiReportsRequested(status: status)),
          ),
      ],
      AiReportsLoaded(:final reports, :final status) when reports.isEmpty => [
        StatePanel.empty(
          key: const Key('aiReports.empty'),
          title: l10n.aiReportsEmptyTitle,
          message: status == null ? l10n.aiReportsEmptyMessage : l10n.aiReportsEmptyFiltered,
        ),
      ],
      final AiReportsLoaded loaded => [
        for (final report in loaded.reports) ...[
          _ReportCard(report: report),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (loaded.moreFailure case final failure?) ...[
          InlineMessage.error(
            apiErrorText(l10n, failure, notFound: l10n.errorGeneric),
            key: const Key('aiReports.moreFailed'),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        if (loaded.hasMore)
          AppButton(
            key: const Key('aiReports.more'),
            label: loaded.moreFailure == null ? l10n.inboxLoadMore : l10n.retry,
            variant: AppButtonVariant.secondary,
            loading: loaded.loadingMore,
            onPressed: () => bloc.add(const AiReportsMoreRequested()),
          ),
      ],
    };
  }
}

class _ReportCard extends StatelessWidget {
  const new({required this.report});

  final AiReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppCard(
      key: Key('aiReports.card.${report.id}'),
      onTap: () => context.push(AppRoutes.aiReport(report.id)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(report.institutionName, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(aiReportReasonText(l10n, report.reason), style: text.bodyMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            Formatters.schoolDate(Formatters.isoDay(report.createdAt.toLocal())),
            style: text.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppSpacing.xs),
          StatusChip(label: aiReportStatusText(l10n, report.status), tone: aiReportStatusTone(report.status)),
        ],
      ),
    );
  }
}
