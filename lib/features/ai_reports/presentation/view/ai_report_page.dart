import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_report.dart';
import 'package:bravynix_school_erp/features/ai_reports/domain/ai_reports_repository.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/bloc/ai_report_bloc.dart';
import 'package:bravynix_school_erp/features/ai_reports/presentation/view/ai_report_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One AI report of the person's schools (AI-06): why it was reported, what the student or parent wrote, the answer, and what
/// BravyNix did. View only, and with no copy of the chat.
class AiReportPage extends StatelessWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    // One bloc per report, so opening another report reads that one.
    key: ValueKey('aiReport.$id'),
    create: (_) => AiReportBloc(getIt<AiReportsRepository>(), id: id)..add(const AiReportRequested()),
    child: const AiReportView(),
  );
}

class AiReportView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.aiReportDetailTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocBuilder<AiReportBloc, AiReportState>(
              builder: (context, state) => switch (state) {
                AiReportLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [140, 100]),
                // A report outside the person's schools cannot be opened again: only the other failures can be retried.
                AiReportFailed(:final failure) when failure.code == 'NOT_FOUND' || failure.code == 'FORBIDDEN' =>
                  StatePanel.forbidden(
                    key: const Key('aiReport.unavailable'),
                    title: apiErrorText(l10n, failure, notFound: l10n.errorAiReportMissing),
                  ),
                AiReportFailed(:final failure) => StatePanel.error(
                  key: const Key('aiReport.failed'),
                  title: apiErrorText(l10n, failure, notFound: l10n.errorAiReportMissing),
                  actionLabel: l10n.retry,
                  onAction: () => context.read<AiReportBloc>().add(const AiReportRequested()),
                ),
                AiReportLoaded(:final report) => _Report(report: report),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Report extends StatelessWidget {
  const new({required this.report});

  final AiReport report;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    String day(DateTime instant) => Formatters.schoolDate(Formatters.isoDay(instant.toLocal()));
    final resolved = report.status == AiReportStatus.resolved;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(report.institutionName, style: text.titleLarge),
              const SizedBox(height: AppSpacing.xs),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: StatusChip(
                  label: aiReportStatusText(l10n, report.status),
                  tone: aiReportStatusTone(report.status),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              KeyValueRow(label: l10n.aiReportReasonLabel, value: aiReportReasonText(l10n, report.reason)),
              KeyValueRow(label: l10n.aiReportReportedOnLabel, value: day(report.createdAt)),
              if (resolved && report.statusChangedAt != null)
                KeyValueRow(label: l10n.aiReportResolvedOnLabel, value: day(report.statusChangedAt!)),
            ],
          ),
        ),
        if (report.comment case final comment?) ...[
          const SizedBox(height: AppSpacing.md),
          SectionHeader(title: l10n.aiReportsCommentLabel),
          const SizedBox(height: AppSpacing.xs),
          AppCard(child: Text(comment, key: const Key('aiReport.comment'))),
        ],
        if (report.reportedAnswer case final answer?) ...[
          const SizedBox(height: AppSpacing.md),
          SectionHeader(title: l10n.aiReportAnswerTitle),
          const SizedBox(height: AppSpacing.xs),
          AppCard(child: Text(answer, key: const Key('aiReport.answer'))),
        ],
        const SizedBox(height: AppSpacing.md),
        if (resolved) ...[
          SectionHeader(title: l10n.aiReportWhatWasDone),
          const SizedBox(height: AppSpacing.xs),
          AppCard(child: Text(report.resolutionNote ?? '', key: const Key('aiReport.note'))),
          const SizedBox(height: AppSpacing.sm),
          InlineMessage.info(l10n.aiReportChatDeleted, key: const Key('aiReport.deleted')),
        ] else
          InlineMessage.info(
            report.status == AiReportStatus.inReview ? l10n.aiReportInReviewNote : l10n.aiReportWaiting,
            key: const Key('aiReport.progress'),
          ),
      ],
    );
  }
}
