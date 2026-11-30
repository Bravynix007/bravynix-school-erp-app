import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/marks_to_verify_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_widgets.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Home → Marks to verify: the sheets teachers have submitted, the longest-waiting first, for an Owner or an Admin to open,
/// check and lock (EXM-17). The status pill lists the Drafts and the Locked sheets too.
class MarksToVerifyPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.marksVerifyTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              // The scope builds its child again for each Institution, so the sheets are those of the one chosen.
              builder: (context, institution) => BlocProvider(
                create: (_) =>
                    MarksToVerifyBloc(getIt<MarksSheetsRepository>(), institution.id)..add(const ListRequested()),
                child: const MarksToVerifyView(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MarksToVerifyView extends StatelessWidget {
  const new({super.key});

  static String statusName(AppLocalizations l10n, SheetStatus status) => switch (status) {
    SheetStatus.submitted => l10n.marksVerifyToVerify,
    SheetStatus.draft => l10n.marksStatusDraft,
    SheetStatus.locked => l10n.marksStatusLocked,
    SheetStatus.cancelled => l10n.marksStatusCancelled,
  };

  /// The statuses the list can show; a Cancelled sheet is not listed.
  static const List<SheetStatus> _listed = [SheetStatus.submitted, SheetStatus.draft, SheetStatus.locked];

  Future<void> _pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<MarksToVerifyBloc>();
    final chosen = await showChoiceSheet(
      context,
      title: l10n.marksVerifyFilter,
      options: [for (final status in _listed) (id: '${status.code}', name: statusName(l10n, status))],
      selected: '${bloc.status.code}',
      keyPrefix: 'marksVerifyStatus',
    );
    if (chosen?.id case final id?) {
      final status = SheetStatus.fromCode(int.parse(id));
      if (status != bloc.status) bloc.add(VerifyStatusChosen(status));
    }
  }

  /// The sheet is read again on the way back: it may have been locked or cancelled there.
  Future<void> _open(BuildContext context, SheetSummary sheet) async {
    final bloc = context.read<MarksToVerifyBloc>();
    await context.push<void>(
      AppRoutes.marksSheet,
      extra: MarksSheetArgs(paperId: sheet.paperId, subject: sheet.subjectName, examName: sheet.examName),
    );
    bloc.add(const ListRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.watch<MarksToVerifyBloc>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.sm, AppSpacing.screenMargin, 0),
          child: AppFilterBar(
            clearLabel: l10n.examsFilterClear,
            pillHint: l10n.examsFilterHint,
            filters: [
              AppFilter(
                label: l10n.marksVerifyFilter,
                value: statusName(l10n, bloc.status),
                onTap: () => unawaited(_pick(context)),
              ),
            ],
          ),
        ),
        Expanded(
          child: BlocBuilder<MarksToVerifyBloc, ListState<SheetSummary>>(
            builder: (context, state) => switch (state) {
              ListLoading<SheetSummary>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [96, 96, 96]),
              ListFailed<SheetSummary>(:final failure) when failure.refused => StatePanel.forbidden(
                key: const Key('marksVerify.forbidden'),
                title: marksErrorText(l10n, failure),
              ),
              ListFailed<SheetSummary>(:final failure) => StatePanel.error(
                key: const Key('marksVerify.failed'),
                title: marksErrorText(l10n, failure),
                actionLabel: l10n.retry,
                onAction: () => context.read<MarksToVerifyBloc>().add(const ListRequested()),
              ),
              ListLoaded<SheetSummary>(:final items) when items.isEmpty => StatePanel.empty(
                key: const Key('marksVerify.empty'),
                title: l10n.marksVerifyEmptyTitle,
                message: l10n.marksVerifyEmptyMessage,
              ),
              ListLoaded<SheetSummary>(:final items) => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: [
                  for (final sheet in items) ...[
                    _SheetCard(sheet: sheet, onTap: () => unawaited(_open(context, sheet))),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              ),
            },
          ),
        ),
      ],
    );
  }
}

class _SheetCard extends StatelessWidget {
  const new({required this.sheet, required this.onTap});

  final SheetSummary sheet;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lines = [
      l10n.paperExamLine(sheet.examName),
      ?sheet.sectionLabel,
      l10n.marksVerifyPaperDay(Formatters.schoolDate(sheet.examDate)),
      l10n.marksVerifyStudents(sheet.studentCount, sheet.absentCount),
      if (sheet.enteredBy case final name?) l10n.marksVerifyEnteredBy(name),
      if (sheet.submittedBy case final name? when sheet.submittedAt != null)
        l10n.marksVerifySubmittedBy(name, Formatters.instant(DateTime.parse(sheet.submittedAt!))),
    ];
    return AppCard(
      key: ValueKey('marksVerify.sheet.${sheet.id}'),
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(sheet.subjectName, style: text.titleSmall),
              StatusChip(label: MarksToVerifyView.statusName(l10n, sheet.status), tone: _tone(sheet.status)),
            ],
          ),
          for (final line in lines) PaperLine(line),
        ],
      ),
    );
  }

  static StatusTone _tone(SheetStatus status) => switch (status) {
    SheetStatus.submitted => StatusTone.info,
    SheetStatus.draft => StatusTone.warning,
    SheetStatus.locked => StatusTone.success,
    SheetStatus.cancelled => StatusTone.error,
  };
}
