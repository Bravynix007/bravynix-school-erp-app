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
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/core/widgets/timetable_day_card.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_publish_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_sections_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_form_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_text.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/timetable/presentation/view/day_name.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Exams → Datesheet: the papers of one exam by day (EXM-05), which an Owner or an Institution Admin adds,
/// changes and removes (EXM-06 to EXM-08) and then publishes to parents and teachers (EXM-09).
class DatesheetPage extends StatelessWidget {
  const new({required this.exam, super.key});

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.datesheetTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: RepositoryProvider(
              // The section pill and the paper form choose among the same sections: read once.
              create: (_) => SectionOptionsSource(
                years: getIt<AcademicYearsRepository>(),
                classes: getIt<ClassesRepository>(),
                sections: getIt<SectionsRepository>(),
              ),
              child: MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) => DatesheetBloc(getIt<ExamPapersRepository>(), exam.id)..add(const ListRequested()),
                  ),
                  BlocProvider(
                    create: (context) =>
                        DatesheetSectionsBloc(context.read<SectionOptionsSource>(), exam.institutionId)
                          ..add(const ListRequested()),
                  ),
                  BlocProvider(create: (_) => DatesheetPublishBloc(getIt<ExamsRepository>(), exam)),
                ],
                child: DatesheetView(exam: exam),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The papers of one exam, under the section pill.
class DatesheetView extends StatelessWidget {
  const new({required this.exam, super.key});

  final Exam exam;

  Future<void> _openForm(BuildContext context, {ExamPaper? paper}) async {
    final bloc = context.read<DatesheetBloc>();
    final saved = await context.push<bool>(
      AppRoutes.examPaperForm,
      // A new paper starts in the section the list is narrowed to.
      extra: PaperFormArgs(exam: exam, paper: paper, sectionId: bloc.sectionId),
    );
    if (saved ?? false) bloc.add(const ListRequested());
  }

  Future<void> _confirmPublish(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<DatesheetPublishBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.datesheetPublishTitle,
      message: l10n.datesheetPublishMessage,
      confirmLabel: l10n.datesheetPublish,
      cancelLabel: l10n.cancel,
    );
    if (confirmed ?? false) bloc.add(const DatesheetPublishRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return MultiBlocListener(
      listeners: [
        BlocListener<DatesheetBloc, ListState<ExamPaper>>(
          listenWhen: (previous, current) => current is ListLoaded<ExamPaper> && current.changed != null,
          listener: (context, state) =>
              AppSnackbar.show(context, message: l10n.paperRemoved, kind: AppSnackbarKind.success),
        ),
        BlocListener<DatesheetPublishBloc, DatesheetPublishState>(
          listenWhen: (previous, current) => current is DatesheetPublished && previous is DatesheetUnpublished,
          listener: (context, state) =>
              AppSnackbar.show(context, message: l10n.examDatesheetPublished, kind: AppSnackbarKind.success),
        ),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.xs, AppSpacing.screenMargin, 0),
            child: Text(
              l10n.datesheetExamLine(
                exam.name,
                Formatters.schoolDate(exam.startDate),
                Formatters.schoolDate(exam.endDate),
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const _SectionFilter(),
          Expanded(
            child: _Papers(
              exam: exam,
              openForm: (paper) => _openForm(context, paper: paper),
              confirmPublish: () => _confirmPublish(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// The section pill, once the sections are read: it opens a sheet of the Institution's sections.
class _SectionFilter extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final papers = context.read<DatesheetBloc>();
    // The pill follows the list: a section chosen is shown as soon as the list starts to read it.
    context.watch<DatesheetBloc>();
    return BlocBuilder<DatesheetSectionsBloc, ListState<SectionChoice>>(
      builder: (context, state) {
        if (state is! ListLoaded<SectionChoice> || state.items.isEmpty) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.sm, AppSpacing.screenMargin, 0),
          child: AppFilterBar(
            clearLabel: l10n.examsFilterClear,
            pillHint: l10n.examsFilterHint,
            onClear: () => papers.add(const DatesheetSectionChosen(null)),
            filters: [
              AppFilter(
                label: l10n.datesheetFilterSection,
                value: state.items.nameOf(papers.sectionId),
                onTap: () => unawaited(_pick(context, papers, state.items)),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _pick(BuildContext context, DatesheetBloc papers, List<SectionChoice> sections) async {
    final chosen = await showChoiceSheet(
      context,
      title: AppLocalizations.of(context).datesheetFilterSection,
      options: [for (final section in sections) (id: section.id, name: section.name)],
      selected: papers.sectionId,
      keyPrefix: 'datesheetSection',
      anyLabel: AppLocalizations.of(context).studentsFilterAny,
    );
    // A sheet dismissed without a choice answers null itself; "Any" answers an ID of null.
    if (chosen != null && chosen.id != papers.sectionId) papers.add(DatesheetSectionChosen(chosen.id));
  }
}

class _Papers extends StatelessWidget {
  const new({required this.exam, required this.openForm, required this.confirmPublish});

  final Exam exam;
  final void Function(ExamPaper? paper) openForm;
  final VoidCallback confirmPublish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = Localizations.localeOf(context).toString();
    return BlocBuilder<DatesheetBloc, ListState<ExamPaper>>(
      builder: (context, state) => switch (state) {
        ListLoading<ExamPaper>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [72, 72, 72]),
        ListFailed<ExamPaper>(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('datesheet.forbidden'),
          title: datesheetErrorText(l10n, failure),
        ),
        ListFailed<ExamPaper>(:final failure) => StatePanel.error(
          key: const Key('datesheet.failed'),
          title: datesheetErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<DatesheetBloc>().add(const ListRequested()),
        ),
        ListLoaded<ExamPaper>(:final items) when items.isEmpty =>
          context.read<DatesheetBloc>().sectionId == null
              ? StatePanel.empty(
                  title: l10n.datesheetEmptyTitle,
                  message: l10n.datesheetEmptyMessage,
                  actionLabel: l10n.paperAdd,
                  onAction: () => openForm(null),
                )
              : StatePanel.empty(
                  key: const Key('datesheet.noMatch'),
                  title: l10n.datesheetNoMatchTitle,
                  message: l10n.datesheetNoMatchMessage,
                ),
        ListLoaded<ExamPaper>(:final items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          children: [
            if (state.actionFailure case final failure?) ...[
              InlineMessage.error(paperErrorText(l10n, failure), key: const Key('datesheet.actionFailed')),
              const SizedBox(height: AppSpacing.sm),
            ],
            _PublishBar(confirmPublish: confirmPublish),
            AppButton(
              key: const Key('datesheet.add'),
              label: l10n.paperAdd,
              icon: Icons.add,
              variant: AppButtonVariant.secondary,
              onPressed: () => openForm(null),
            ),
            const SizedBox(height: AppSpacing.sm),
            for (final day in {for (final paper in items) paper.examDate}) ...[
              _dayCard(context, l10n, locale, day, [
                for (final paper in items)
                  if (paper.examDate == day) paper,
              ], state),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      },
    );
  }

  Widget _dayCard(
    BuildContext context,
    AppLocalizations l10n,
    String locale,
    String day,
    List<ExamPaper> papers,
    ListLoaded<ExamPaper> state,
  ) => TimetableDayCard(
    key: ValueKey('datesheet.day.$day'),
    title: l10n.datesheetDayDate(dayName(locale, Formatters.parseDay(day)!.weekday), Formatters.schoolDate(day)),
    summary: l10n.datesheetDayCount(papers.length),
    initiallyOpen: true,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final paper in papers) ...[
          _PaperTile(
            paper: paper,
            busy: state.busyId == paper.id,
            // A change to any paper is on its way, so no tile starts another.
            locked: state.busyId != null,
            onEdit: () => openForm(paper),
          ),
          if (paper != papers.last) const SizedBox(height: AppSpacing.xs),
        ],
      ],
    ),
  );
}

/// Publish datesheet, or the word that it is out.
class _PublishBar extends StatelessWidget {
  const new({required this.confirmPublish});

  final VoidCallback confirmPublish;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<DatesheetPublishBloc, DatesheetPublishState>(
      builder: (context, state) => switch (state) {
        DatesheetPublished() => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(key: const Key('datesheet.published'), label: l10n.examDatesheetPublished),
          ),
        ),
        DatesheetUnpublished(:final publishing, :final failure) => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (failure != null) ...[
                InlineMessage.error(datesheetErrorText(l10n, failure), key: const Key('datesheet.publishFailed')),
                const SizedBox(height: AppSpacing.xs),
              ],
              AppButton(
                key: const Key('datesheet.publish'),
                label: l10n.datesheetPublish,
                loading: publishing,
                onPressed: publishing ? null : confirmPublish,
              ),
            ],
          ),
        ),
      },
    );
  }
}

class _PaperTile extends StatelessWidget {
  const new({required this.paper, required this.busy, required this.locked, required this.onEdit});

  final ExamPaper paper;

  /// A change to this paper is on its way.
  final bool busy;
  final bool locked;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final lines = [
      ?paper.sectionLabel,
      l10n.timeSlotTimes(paper.startTime, paper.endTime),
      if (paper.roomName case final room?) l10n.paperRoom(room),
      l10n.paperMarks(paper.maxMarks, paper.passingMarks),
      if (paper.subjectTeacher case final teacher?) l10n.paperTeacher(teacher.name),
      if (paper.invigilator case final invigilator?) l10n.paperInvigilator(invigilator.name),
    ];
    return AppCard(
      key: ValueKey('datesheet.paper.${paper.id}'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(paper.subjectName, style: text.titleSmall),
          for (final line in lines) _Line(line),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              AppButton(
                key: ValueKey('datesheet.edit.${paper.id}'),
                label: l10n.paperEdit,
                variant: AppButtonVariant.secondary,
                size: AppButtonSize.medium,
                onPressed: locked ? null : onEdit,
              ),
              AppButton(
                key: ValueKey('datesheet.remove.${paper.id}'),
                label: l10n.paperRemove,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                loading: busy,
                onPressed: locked ? null : () => _confirmRemove(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmRemove(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<DatesheetBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.paperRemoveTitle(paper.subjectName),
      message: l10n.paperRemoveMessage,
      confirmLabel: l10n.paperRemove,
      cancelLabel: l10n.cancel,
      destructive: true,
    );
    if (confirmed ?? false) bloc.add(PaperRemoved(paper));
  }
}

/// One line of a paper. A word wider than the card at a large text size is drawn smaller, never broken in half.
class _Line extends StatelessWidget {
  const new(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.bodyMedium;
    return LayoutBuilder(
      builder: (context, constraints) =>
          Text(text, style: style, textScaler: fitWordScaler(context, text, style, constraints.maxWidth)),
    );
  }
}
