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
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/reason_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/results_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/datesheet_sections_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_results_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/result_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_marks_page.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Exams → Results: one section's students with their marks as they stand, what publishing the result
/// would do, and publishing it to the parents or withdrawing it (EXM-19 to EXM-22). An Owner or an Institution Admin.
class ExamResultsPage extends StatelessWidget {
  const new({required this.exam, super.key});

  final Exam exam;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.resultsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocProvider(
              create: (_) => DatesheetSectionsBloc(
                SectionOptionsSource(
                  years: getIt<AcademicYearsRepository>(),
                  classes: getIt<ClassesRepository>(),
                  sections: getIt<SectionsRepository>(),
                ),
                exam.institutionId,
              )..add(const ListRequested()),
              child: ExamResultsView(exam: exam),
            ),
          ),
        ],
      ),
    );
  }
}

/// The exam and its section pill, and the results of the section chosen. A result is one section's, so none is shown
/// until a section is chosen.
class ExamResultsView extends StatefulWidget {
  const new({required this.exam, super.key});

  final Exam exam;

  @override
  State<ExamResultsView> createState() => _ExamResultsViewState();
}

class _ExamResultsViewState extends State<ExamResultsView> {
  String? _sectionId;

  Future<void> _pick(BuildContext context, List<SectionChoice> sections) async {
    final l10n = AppLocalizations.of(context);
    final chosen = await showChoiceSheet(
      context,
      title: l10n.datesheetFilterSection,
      options: [for (final section in sections) (id: section.id, name: section.name)],
      selected: _sectionId,
      keyPrefix: 'resultsSection',
    );
    if (chosen?.id case final id? when id != _sectionId && mounted) setState(() => _sectionId = id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exam = widget.exam;
    return Column(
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
        BlocBuilder<DatesheetSectionsBloc, ListState<SectionChoice>>(
          builder: (context, state) {
            const padding = EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.sm, AppSpacing.screenMargin, 0);
            if (state is ListLoading<SectionChoice>) {
              return const Padding(padding: padding, child: AppFilterBarSkeleton(pills: 1));
            }
            if (state is! ListLoaded<SectionChoice> || state.items.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: padding,
              child: AppFilterBar(
                clearLabel: l10n.examsFilterClear,
                pillHint: l10n.examsFilterHint,
                filters: [
                  AppFilter(
                    label: l10n.datesheetFilterSection,
                    value: state.items.nameOf(_sectionId),
                    onTap: () => unawaited(_pick(context, state.items)),
                  ),
                ],
              ),
            );
          },
        ),
        Expanded(
          child: _sectionId == null
              ? StatePanel.empty(
                  key: const Key('results.choose'),
                  title: l10n.resultsChooseTitle,
                  message: l10n.resultsChooseMessage,
                )
              : BlocProvider(
                  // One bloc per section, so a pick reads that section's results and none of the last one's shows.
                  key: ValueKey(_sectionId),
                  create: (_) =>
                      ExamResultsBloc(getIt<ResultsRepository>(), exam.id, _sectionId!)..add(const ResultsRequested()),
                  child: const SectionResultsView(),
                ),
        ),
      ],
    );
  }
}

/// The results of the section chosen, with the summary, what stands in the way, and Publish or Withdraw.
class SectionResultsView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<ExamResultsBloc, ExamResultsState>(
      listenWhen: (previous, current) =>
          current is ExamResultsReady &&
          current.notice != null &&
          (previous is! ExamResultsReady || previous != current),
      listener: (context, state) {
        if (state is! ExamResultsReady) return;
        AppSnackbar.show(
          context,
          message: state.notice == ResultsNotice.published ? l10n.resultsPublishedDone : l10n.resultsWithdrawnDone,
          kind: AppSnackbarKind.success,
        );
      },
      builder: (context, state) => switch (state) {
        ExamResultsLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [88, 88, 88]),
        ExamResultsFailed(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('results.forbidden'),
          title: resultsErrorText(l10n, failure),
        ),
        ExamResultsFailed(:final failure) => StatePanel.error(
          key: const Key('results.failed'),
          title: resultsErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<ExamResultsBloc>().add(const ResultsRequested()),
        ),
        // A section with no paper in the exam has no roll either, so it is said before an empty roll would be.
        ExamResultsReady(:final result) when result.papers.isEmpty => StatePanel.empty(
          key: const Key('results.noPapers'),
          title: l10n.errorResultsNoPapers,
          message: l10n.resultsNoPapersMessage,
        ),
        ExamResultsReady(:final result) when result.students.isEmpty => StatePanel.empty(
          key: const Key('results.empty'),
          title: l10n.resultsEmptyTitle,
          message: l10n.resultsEmptyMessage,
        ),
        ExamResultsReady() => _Loaded(ready: state),
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const new({required this.ready});

  final ExamResultsReady ready;

  Future<void> _publish(BuildContext context, AppLocalizations l10n) async {
    final bloc = context.read<ExamResultsBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.resultsPublishTitle,
      message: l10n.resultsPublishMessage,
      confirmLabel: l10n.resultsPublish,
      cancelLabel: l10n.cancel,
    );
    if (confirmed ?? false) bloc.add(const ResultsPublishRequested());
  }

  Future<void> _withdraw(BuildContext context, AppLocalizations l10n) async {
    final bloc = context.read<ExamResultsBloc>();
    final reason = await showReasonSheet(
      context,
      title: l10n.resultsWithdrawTitle,
      message: l10n.resultsWithdrawMessage,
      fieldLabel: l10n.resultsWithdrawReason,
      tooShort: l10n.resultsWithdrawTooShort,
      confirmLabel: l10n.resultsWithdraw,
      cancelLabel: l10n.cancel,
      keyPrefix: 'resultsWithdraw',
    );
    if (reason != null) bloc.add(ResultsWithdrawRequested(reason));
  }

  /// The student's marks on the papers of the exam open for correcting; the section is read again once they are saved.
  Future<void> _edit(BuildContext context, ResultStudent student) async {
    final bloc = context.read<ExamResultsBloc>();
    final saved = await context.push<bool>(
      AppRoutes.studentMarks,
      extra: StudentMarksArgs(
        examId: bloc.examId,
        studentId: student.studentId,
        name: student.name,
        papers: ready.result.marksOf(student),
      ),
    );
    if (saved ?? false) {
      bloc.add(const ResultsRequested());
      if (context.mounted) {
        AppSnackbar.show(context, message: AppLocalizations.of(context).marksSaved, kind: AppSnackbarKind.success);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final preview = ready.preview;
    final working = ready.work != ResultsWork.none;
    final failure = ready.failure;
    final published = preview.publication;
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.screenMargin),
        children: [
          _Summary(preview: preview),
          const SizedBox(height: AppSpacing.sm),
          for (final blocker in preview.blockers)
            if (blockerText(l10n, blocker) case final text?) ...[
              _BlockerCard(blocker: blocker, text: text),
              const SizedBox(height: AppSpacing.xs),
            ],
          for (final student in ready.result.students) ...[
            _StudentCard(
              student: student,
              // A paper not yet Locked can still be corrected; once every one is, the marks are final.
              onEdit: working || ready.result.marksOf(student).every((paper) => paper.locked)
                  ? null
                  : () => unawaited(_edit(context, student)),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
        ],
      ),
      bottomNavigationBar: StickyBottomActions(
        key: const Key('results.bar'),
        primaryLabel: published == null ? l10n.resultsPublish : l10n.resultsWithdraw,
        primaryLoading: ready.work == (published == null ? ResultsWork.publishing : ResultsWork.withdrawing),
        onPrimary: working || (published == null && !preview.canPublish)
            ? null
            : () => unawaited(published == null ? _publish(context, l10n) : _withdraw(context, l10n)),
        notice: failure == null
            ? null
            : InlineMessage.error(resultsErrorText(l10n, failure), key: const Key('results.refused')),
      ),
    );
  }
}

/// How many passed and the class average, and whether the result is out.
class _Summary extends StatelessWidget {
  const new({required this.preview});

  final PublishPreview preview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final published = preview.publication;
    final average = preview.classAveragePercentage;
    return AppCard(
      key: const Key('results.summary'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.resultsSummary(preview.passedStudents, preview.totalStudents), style: text.titleMedium),
          if (average != null) ...[
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.resultsAverage(plainNumber(average)), style: text.bodyMedium),
          ],
          if (published != null) ...[
            const SizedBox(height: AppSpacing.xs),
            StatusChip(
              key: const Key('results.published'),
              label: l10n.resultsPublishedOn(Formatters.instant(DateTime.parse(published.publishedAt))),
              tone: StatusTone.success,
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(l10n.resultsPublishedNote, style: text.bodyMedium),
          ],
        ],
      ),
    );
  }
}

class _BlockerCard extends StatelessWidget {
  const new({required this.blocker, required this.text});

  final Blocker blocker;
  final String text;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      key: ValueKey('results.blocker.${blocker.code.code}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InlineMessage.warning(text),
        for (final paper in blocker.papers)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.xxs, left: AppSpacing.sm),
            child: Text(
              l10n.resultsBlockerPaper(paper.subjectName, openPaperStatus(l10n, paper.sheetStatus)),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
      ],
    );
  }
}

/// One student: the roll number and name, and "Marks: 580/620, Percentage: 92%" with the grade and pass.
class _StudentCard extends StatelessWidget {
  const new({required this.student, required this.onEdit});

  final ResultStudent student;

  /// Correcting the student's marks; null when every paper is final or the section is busy.
  final VoidCallback? onEdit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final percentage = student.percentage;
    return AppCard(
      key: ValueKey('results.student.${student.studentId}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          PersonListTile(
            name: student.name,
            photoFileId: student.photoFileId,
            subtitle: l10n.studentsRoll(student.rollNumber),
            onTap: () => unawaited(context.push(AppRoutes.student(student.studentId))),
          ),
          const SizedBox(height: AppSpacing.xxs),
          if (percentage == null)
            Text(l10n.resultsNoMarks, style: text.bodyMedium)
          else ...[
            Text(
              l10n.resultsStudentMarks(
                plainNumber(student.totalObtained),
                plainNumber(student.totalMax),
                plainNumber(percentage),
              ),
              style: text.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (student.gradeName case final grade?) StatusChip(label: l10n.resultsGrade(grade)),
                StatusChip(
                  label: student.isPassed ?? false ? l10n.resultsPassed : l10n.resultsFailed,
                  tone: student.isPassed ?? false ? StatusTone.success : StatusTone.error,
                ),
              ],
            ),
          ],
          if (onEdit != null)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppButton(
                key: ValueKey('results.edit.${student.studentId}'),
                label: l10n.studentMarksEdit,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                onPressed: onEdit,
              ),
            ),
        ],
      ),
    );
  }
}
