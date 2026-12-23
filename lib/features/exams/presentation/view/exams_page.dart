import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_years_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exams_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_form_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_text.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Exams: the exam names of the chosen Institution's academic year, the earliest start first (EXM-01).
/// Owners and Institution Admins reach School setup, and both may add, change and deactivate (API design 10.4).
class ExamsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.examsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              builder: (context, institution) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => ExamsBloc(getIt<ExamsRepository>(), institution.id)..add(const ListRequested()),
                  ),
                  BlocProvider(
                    create: (_) =>
                        ExamYearsBloc(getIt<AcademicYearsRepository>(), institution.id)..add(const ListRequested()),
                  ),
                ],
                child: const ExamsView(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The exams of one Institution's year, under the switcher and the year picker.
class ExamsView extends StatelessWidget {
  const new({super.key});

  /// The year the list is read in: the one chosen, else the Institution's current one.
  static AcademicYear? yearShown(ExamsBloc exams, List<AcademicYear> years) {
    final chosen = exams.academicYearId;
    for (final year in years) {
      if (chosen == null ? year.isCurrent : year.id == chosen) return year;
    }
    return null;
  }

  Future<void> _openForm(BuildContext context, {Exam? exam}) async {
    final bloc = context.read<ExamsBloc>();
    final years = context.read<ExamYearsBloc>().state;
    final all = years is ListLoaded<AcademicYear> ? years.items : const <AcademicYear>[];
    // An exam is changed in its own year; a new one is added to the year shown.
    final year = exam == null
        ? yearShown(bloc, all)
        : all.where((candidate) => candidate.id == exam.academicYearId).firstOrNull;
    final saved = await context.push<bool>(
      AppRoutes.examForm,
      extra: ExamFormArgs(institutionId: bloc.institutionId, exam: exam, year: year),
    );
    if (saved ?? false) bloc.add(const ListRequested());
  }

  /// The datesheet is read in the Exams list's own list again on the way back: publishing it changes the exam.
  Future<void> _openDatesheet(BuildContext context, Exam exam) async {
    final bloc = context.read<ExamsBloc>();
    await context.push<void>(AppRoutes.datesheet, extra: exam);
    bloc.add(const ListRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ExamsBloc, ListState<Exam>>(
      listenWhen: (previous, current) => current is ListLoaded<Exam> && current.changed != null,
      listener: (context, state) =>
          AppSnackbar.show(context, message: l10n.examDeactivated, kind: AppSnackbarKind.success),
      builder: (context, state) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _YearFilter(),
          Expanded(
            child: switch (state) {
              ListLoading<Exam>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [96, 96]),
              ListFailed<Exam>(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                key: const Key('exams.forbidden'),
                title: examErrorText(l10n, failure),
              ),
              ListFailed<Exam>(:final failure) => StatePanel.error(
                key: const Key('exams.failed'),
                title: examErrorText(l10n, failure),
                actionLabel: l10n.retry,
                onAction: () => context.read<ExamsBloc>().add(const ListRequested()),
              ),
              ListLoaded<Exam>(:final items) when items.isEmpty => StatePanel.empty(
                title: l10n.examsEmptyTitle,
                message: l10n.examsEmptyMessage,
                actionLabel: l10n.examAdd,
                onAction: () => _openForm(context),
              ),
              ListLoaded<Exam>() => ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: [
                  if (state.actionFailure case final failure?) ...[
                    InlineMessage.error(examErrorText(l10n, failure), key: const Key('exams.actionFailed')),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  AppButton(
                    key: const Key('exams.add'),
                    label: l10n.examAdd,
                    icon: Icons.add,
                    variant: AppButtonVariant.secondary,
                    onPressed: () => _openForm(context),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  for (final exam in state.items) ...[
                    _ExamCard(
                      exam: exam,
                      busy: state.busyId == exam.id,
                      locked: state.busyId != null,
                      onEdit: () => _openForm(context, exam: exam),
                      onDatesheet: () => _openDatesheet(context, exam),
                      onResults: () => unawaited(context.push<void>(AppRoutes.examResults, extra: exam)),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                ],
              ),
            },
          ),
        ],
      ),
    );
  }
}

/// The academic year pill, once the years are read: it opens a sheet of the Institution's years.
class _YearFilter extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exams = context.read<ExamsBloc>();
    // The pill follows the list: a year chosen is shown as soon as the list starts to read it.
    context.watch<ExamsBloc>();
    return BlocBuilder<ExamYearsBloc, ListState<AcademicYear>>(
      builder: (context, state) {
        const padding = EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.sm, AppSpacing.screenMargin, 0);
        if (state is ListLoading<AcademicYear>) {
          return const Padding(padding: padding, child: AppFilterBarSkeleton(pills: 1));
        }
        if (state is! ListLoaded<AcademicYear> || state.items.isEmpty) return const SizedBox.shrink();
        final shown = ExamsView.yearShown(exams, state.items);
        return Padding(
          padding: padding,
          child: AppFilterBar(
            clearLabel: l10n.examsFilterClear,
            pillHint: l10n.examsFilterHint,
            filters: [
              AppFilter(
                label: l10n.examsFilterYear,
                value: shown?.name,
                onTap: () => unawaited(_pick(context, exams, state.items, shown)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pick(BuildContext context, ExamsBloc exams, List<AcademicYear> years, AcademicYear? shown) async {
    final chosen = await showChoiceSheet(
      context,
      title: AppLocalizations.of(context).examsFilterYear,
      options: [for (final year in years) (id: year.id, name: year.name)],
      selected: shown?.id,
      keyPrefix: 'examYear',
    );
    if (chosen?.id case final id? when id != shown?.id) exams.add(ExamYearChosen(id));
  }
}

class _ExamCard extends StatelessWidget {
  const new({
    required this.exam,
    required this.busy,
    required this.locked,
    required this.onEdit,
    required this.onDatesheet,
    required this.onResults,
  });

  final Exam exam;

  /// A change to this exam is on its way.
  final bool busy;

  /// A change to any exam is on its way, so no card starts another.
  final bool locked;
  final VoidCallback onEdit;
  final VoidCallback onDatesheet;
  final VoidCallback onResults;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppCard(
      key: ValueKey('exam.${exam.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xxs,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(exam.name, style: text.titleMedium),
              StatusChip(label: examTypeName(l10n, exam.type)),
              if (exam.datesheetPublishedAt != null) StatusChip(label: l10n.examDatesheetPublished),
            ],
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(
            l10n.examDates(Formatters.schoolDate(exam.startDate), Formatters.schoolDate(exam.endDate)),
            style: text.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                key: ValueKey('exam.datesheet.${exam.id}'),
                label: l10n.examDatesheet,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: locked ? null : onDatesheet,
              ),
              AppButton(
                key: ValueKey('exam.results.${exam.id}'),
                label: l10n.examResults,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: locked ? null : onResults,
              ),
              AppButton(
                key: ValueKey('exam.edit.${exam.id}'),
                label: l10n.examEdit,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: locked ? null : onEdit,
              ),
              AppButton(
                key: ValueKey('exam.deactivate.${exam.id}'),
                label: l10n.examDeactivate,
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
    final bloc = context.read<ExamsBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.examDeactivateTitle(exam.name),
      message: l10n.examDeactivateMessage,
      confirmLabel: l10n.examDeactivate,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed ?? false) bloc.add(ExamDeactivated(exam));
  }
}
