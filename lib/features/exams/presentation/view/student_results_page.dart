import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/view/child_panel.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_years_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/student_results_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/result_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_result_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which student the results screen opens for, what to call them, and whose years it offers.
class StudentResultsArgs {
  const new({required this.studentId, required this.name, required this.institutionId});

  final String studentId;
  final String name;
  final String institutionId;
}

/// A parent's "Results": the published results of the child shown at the top (EXM-23).
class ChildResultsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.resultsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
            child: ChildPanel(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: BlocBuilder<ActiveChildBloc, ActiveChildState>(
              builder: (context, child) => child is ActiveChildReady
                  // A new key per child reads that child's results again, so the last child's never shows.
                  ? BlocProvider(
                      key: ValueKey(child.selected.studentId),
                      create: (_) =>
                          StudentResultsBloc(getIt<ResultsRepository>(), child.selected.studentId)
                            ..add(const ListRequested()),
                      child: const StudentResultsView(),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

/// A student's "Results" for an Owner, an Admin or a teacher, from the student's profile: the year, and each exam's
/// result as the marks stand, published or not.
class StudentResultsPage extends StatelessWidget {
  const new({required this.args, super.key});

  final StudentResultsArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.resultsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.xs,
              AppSpacing.screenMargin,
              AppSpacing.xs,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(args.name, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          Expanded(
            child: MultiBlocProvider(
              providers: [
                BlocProvider(
                  create: (_) =>
                      StudentResultsBloc(getIt<ResultsRepository>(), args.studentId)..add(const ListRequested()),
                ),
                BlocProvider(
                  create: (_) =>
                      ExamYearsBloc(getIt<AcademicYearsRepository>(), args.institutionId)..add(const ListRequested()),
                ),
              ],
              child: const StudentResultsView(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The result cards of a student, under the year pill when the years are offered.
class StudentResultsView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _YearFilter(),
        Expanded(
          child: BlocBuilder<StudentResultsBloc, ListState<ResultCard>>(
            builder: (context, state) => switch (state) {
              ListLoading<ResultCard>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [120, 120]),
              ListFailed<ResultCard>(:final failure) when failure.refused => StatePanel.forbidden(
                key: const Key('studentResults.forbidden'),
                title: studentResultsErrorText(l10n, failure),
              ),
              ListFailed<ResultCard>(:final failure) => StatePanel.error(
                key: const Key('studentResults.failed'),
                title: studentResultsErrorText(l10n, failure),
                actionLabel: l10n.retry,
                onAction: () => context.read<StudentResultsBloc>().add(const ListRequested()),
              ),
              ListLoaded<ResultCard>(:final items) when items.isEmpty => StatePanel.empty(
                key: const Key('studentResults.empty'),
                title: l10n.studentResultsEmptyTitle,
                message: l10n.studentResultsEmptyMessage,
              ),
              ListLoaded<ResultCard>(:final items) => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: [
                  for (final (index, card) in items.indexed) ...[
                    _Card(key: ValueKey('studentResults.card.$index'), card: card),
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

/// The year pill, for staff, once the years are read; a parent has no years to choose among.
class _YearFilter extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = context.read<StudentResultsBloc>();
    // The pill follows the list: a year chosen is shown as soon as the list starts to read it.
    context.watch<StudentResultsBloc>();
    final years = context.watch<ExamYearsBloc?>();
    if (years == null) return const SizedBox.shrink();
    return BlocBuilder<ExamYearsBloc, ListState<AcademicYear>>(
      builder: (context, state) {
        if (state is! ListLoaded<AcademicYear> || state.items.isEmpty) return const SizedBox.shrink();
        final shown =
            state.items.where((year) => year.id == results.yearId).firstOrNull ??
            state.items.where((year) => year.isCurrent).firstOrNull;
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.xs, AppSpacing.screenMargin, 0),
          child: AppFilterBar(
            clearLabel: l10n.examsFilterClear,
            pillHint: l10n.examsFilterHint,
            filters: [
              AppFilter(
                label: l10n.examsFilterYear,
                value: shown?.name,
                onTap: () => unawaited(_pick(context, results, state.items, shown)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pick(
    BuildContext context,
    StudentResultsBloc results,
    List<AcademicYear> years,
    AcademicYear? shown,
  ) async {
    final chosen = await showChoiceSheet(
      context,
      title: AppLocalizations.of(context).examsFilterYear,
      options: [for (final year in years) (id: year.id, name: year.name)],
      selected: shown?.id,
      keyPrefix: 'resultYear',
    );
    if (chosen?.id case final id? when id != shown?.id) results.add(ResultYearChosen(id));
  }
}

/// One exam's result: the totals, the grade and pass, whether it is published, and each subject's marks.
class _Card extends StatelessWidget {
  const new({required this.card, super.key});

  final ResultCard card;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final published = card.publishedAt;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.examName, style: text.titleMedium),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.resultsStudentMarks(
              plainNumber(card.totalObtained),
              plainNumber(card.totalMax),
              plainNumber(card.percentage),
            ),
            style: text.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            children: [
              if (card.gradeName case final grade?) StatusChip(label: l10n.resultsGrade(grade)),
              if (card.isPassed case final passed?)
                StatusChip(
                  label: passed ? l10n.resultsPassed : l10n.resultsFailed,
                  tone: passed ? StatusTone.success : StatusTone.error,
                ),
              if (published == null)
                StatusChip(label: l10n.studentResultsNotPublished, tone: StatusTone.warning)
              else
                StatusChip(label: l10n.resultsPublishedOn(Formatters.instant(DateTime.parse(published)))),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final subject in card.subjects) _Subject(subject: subject),
        ],
      ),
    );
  }
}

class _Subject extends StatelessWidget {
  const new({required this.subject});

  final SubjectResult subject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final verifiedBy = subject.verifiedBy;
    final obtained = subject.obtainedMarks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        KeyValueRow(
          label: subject.subjectName,
          value: subject.isAbsent || obtained == null
              ? l10n.studentResultsAbsent
              : l10n.studentResultsSubjectMarks(plainNumber(obtained), subject.maxMarks),
        ),
        if (verifiedBy != null)
          Text(
            l10n.studentResultsVerifiedBy(verifiedBy),
            style: Theme.of(context).textTheme.bodySmall,
          ),
      ],
    );
  }
}
