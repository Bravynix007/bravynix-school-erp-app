import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/list_bloc.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/whole_word_text.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/view/child_panel.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/child_datesheet_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/child_exams_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/my_papers_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_sheet_page.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_widgets.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Exams" on the home of a teacher and of a parent. A teacher reads their papers to mark and to invigilate (EXM-10),
/// under the Institution switcher; a parent reads the published datesheet of their child's section (EXM-05), under the
/// child shown at the top, for the exam they pick.
class ExamSchedulePage extends StatelessWidget {
  const new({this.clock = DateTime.now, this.examId, super.key});

  /// What "today" is, for the exam a parent's list opens on.
  final DateTime Function() clock;

  /// The exam a parent's list opens on, as a notice about it names it; the one running or next when null or unknown.
  final String? examId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final parent = context.read<SessionBloc>().state.activeRole == RoleCode.studentParent;
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: parent ? l10n.examScheduleTitle : l10n.myPapersTitle,
            onBack: () => context.pop(),
            backTooltip: l10n.back,
          ),
          if (parent) ...[
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
              child: ChildPanel(),
            ),
            const SizedBox(height: AppSpacing.xs),
          ],
          Expanded(
            child: parent
                ? BlocBuilder<ActiveChildBloc, ActiveChildState>(
                    builder: (context, child) => child is ActiveChildReady
                        // A new key per child reads that child's exams again, so the last child's never shows.
                        ? BlocProvider(
                            key: ValueKey(child.selected.studentId),
                            create: (_) =>
                                ChildExamsBloc(getIt<ExamsRepository>(), child.selected.studentId)
                                  ..add(const ListRequested()),
                            child: ChildExamsView(studentId: child.selected.studentId, today: clock(), examId: examId),
                          )
                        : const SizedBox.shrink(),
                  )
                : InstitutionScope(
                    // The scope builds its child again for each Institution, so the papers are those of the one chosen.
                    builder: (context, institution) => BlocProvider(
                      create: (_) =>
                          MyPapersBloc(getIt<ExamPapersRepository>(), institution.id)..add(const ListRequested()),
                      child: const MyPapersView(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

/// A teacher's papers by day, each saying its exam and what the teacher does on it.
class MyPapersView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<MyPapersBloc, ListState<MyPaper>>(
      builder: (context, state) => switch (state) {
        ListLoading<MyPaper>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [72, 72, 72]),
        ListFailed<MyPaper>(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('myPapers.forbidden'),
          title: myPapersErrorText(l10n, failure),
        ),
        ListFailed<MyPaper>(:final failure) => StatePanel.error(
          key: const Key('myPapers.failed'),
          title: myPapersErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<MyPapersBloc>().add(const ListRequested()),
        ),
        ListLoaded<MyPaper>(:final items) when items.isEmpty => StatePanel.empty(
          key: const Key('myPapers.empty'),
          title: l10n.myPapersEmptyTitle,
          message: l10n.myPapersEmptyMessage,
        ),
        ListLoaded<MyPaper>(:final items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          children: [
            for (final day in {for (final item in items) item.paper.examDate}) ...[
              PaperDayCard(
                key: ValueKey('myPapers.day.$day'),
                day: day,
                papers: [
                  for (final item in items)
                    if (item.paper.examDate == day) _MyPaperTile(item: item),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      },
    );
  }
}

class _MyPaperTile extends StatelessWidget {
  const new({required this.item});

  final MyPaper item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final paper = item.paper;
    final lines = [
      l10n.paperExamLine(item.examName),
      ?paper.sectionLabel,
      l10n.timeSlotTimes(paper.startTime, paper.endTime),
      if (paper.roomName case final room?) l10n.paperRoom(room),
      l10n.paperMarks(paper.maxMarks, paper.passingMarks),
    ];
    return AppCard(
      key: ValueKey('myPapers.paper.${paper.id}'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(paper.subjectName, style: Theme.of(context).textTheme.titleSmall),
          for (final line in lines) WholeWordText(line),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.xs,
            runSpacing: AppSpacing.xs,
            children: [
              for (final duty in item.duties)
                StatusChip(
                  key: ValueKey('myPapers.duty.${paper.id}.${duty.name}'),
                  label: switch (duty) {
                    PaperDuty.marks => l10n.paperDutyMarks,
                    PaperDuty.invigilate => l10n.paperDutyInvigilate,
                  },
                  tone: StatusTone.info,
                ),
            ],
          ),
          // The marks are the subject teacher's to enter; an invigilator only watches.
          if (item.duties.contains(PaperDuty.marks)) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: ValueKey('myPapers.marks.${paper.id}'),
              label: l10n.paperMarksEnter,
              variant: AppButtonVariant.secondary,
              size: AppButtonSize.medium,
              onPressed: () => context.push(
                AppRoutes.marksSheet,
                extra: MarksSheetArgs(paperId: paper.id, subject: paper.subjectName, examName: item.examName),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A parent's child's exams: the one chosen under the Exam pill (the one running or next, to start with) and its papers.
class ChildExamsView extends StatefulWidget {
  const new({required this.studentId, required this.today, this.examId, super.key});

  final String studentId;

  /// The school day (IST) of this instant picks the exam to open on.
  final DateTime today;

  /// The exam to open on, as a notice names it.
  final String? examId;

  @override
  State<ChildExamsView> createState() => _ChildExamsViewState();
}

class _ChildExamsViewState extends State<ChildExamsView> {
  /// The exam the parent picked, or the one a notice named; null until either, when the one running or next shows.
  late String? _picked = widget.examId;

  /// The exam running today or the next to start, else the last: what a parent opens the screen to read.
  Exam _opening(List<Exam> exams) {
    final today = Formatters.schoolDay(widget.today);
    return exams.firstWhere((exam) => exam.endDate.compareTo(today) >= 0, orElse: () => exams.last);
  }

  Future<void> _pick(BuildContext context, List<Exam> exams, Exam shown) async {
    final chosen = await showChoiceSheet(
      context,
      title: AppLocalizations.of(context).childExamFilter,
      options: [for (final exam in exams) (id: exam.id, name: exam.name)],
      selected: shown.id,
      keyPrefix: 'childExam',
    );
    if (chosen?.id != null && mounted) setState(() => _picked = chosen!.id);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ChildExamsBloc, ListState<Exam>>(
      builder: (context, state) => switch (state) {
        ListLoading<Exam>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [72, 72, 72]),
        ListFailed<Exam>(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('childExams.forbidden'),
          title: examErrorText(l10n, failure),
        ),
        ListFailed<Exam>(:final failure) => StatePanel.error(
          key: const Key('childExams.failed'),
          title: examErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<ChildExamsBloc>().add(const ListRequested()),
        ),
        ListLoaded<Exam>(:final items) when items.isEmpty => StatePanel.empty(
          key: const Key('childExams.empty'),
          title: l10n.childExamsEmptyTitle,
          message: l10n.childExamsEmptyMessage,
        ),
        ListLoaded<Exam>(:final items) => _loaded(context, l10n, items),
      },
    );
  }

  Widget _loaded(BuildContext context, AppLocalizations l10n, List<Exam> exams) {
    final shown = exams.where((exam) => exam.id == _picked).firstOrNull ?? _opening(exams);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, AppSpacing.xs, AppSpacing.screenMargin, 0),
          child: AppFilterBar(
            clearLabel: l10n.examsFilterClear,
            pillHint: l10n.examsFilterHint,
            filters: [
              AppFilter(
                label: l10n.childExamFilter,
                value: shown.name,
                onTap: () => unawaited(_pick(context, exams, shown)),
              ),
            ],
          ),
        ),
        Expanded(
          child: shown.datesheetPublishedAt == null
              ? StatePanel.empty(
                  key: const Key('childExams.notOut'),
                  title: l10n.childDatesheetNotOutTitle,
                  message: l10n.childDatesheetNotOutMessage,
                )
              : BlocProvider(
                  // One bloc per exam and child, so a pick reads that exam's papers and none of the last one's shows.
                  key: ValueKey('${widget.studentId}.${shown.id}'),
                  create: (_) =>
                      ChildDatesheetBloc(getIt<ExamPapersRepository>(), shown.id, widget.studentId)
                        ..add(const ListRequested()),
                  child: const ChildDatesheetView(),
                ),
        ),
      ],
    );
  }
}

/// The papers of the exam shown for a child's section, by day. A parent reads when and where, not who.
class ChildDatesheetView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<ChildDatesheetBloc, ListState<ExamPaper>>(
      builder: (context, state) => switch (state) {
        ListLoading<ExamPaper>() => SkeletonCards(semanticLabel: l10n.loading, heights: const [72, 72, 72]),
        ListFailed<ExamPaper>(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('childDatesheet.forbidden'),
          title: datesheetErrorText(l10n, failure),
        ),
        ListFailed<ExamPaper>(:final failure) => StatePanel.error(
          key: const Key('childDatesheet.failed'),
          title: datesheetErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<ChildDatesheetBloc>().add(const ListRequested()),
        ),
        ListLoaded<ExamPaper>(:final items) when items.isEmpty => StatePanel.empty(
          key: const Key('childDatesheet.empty'),
          title: l10n.childDatesheetNoPapersTitle,
          message: l10n.childDatesheetNoPapersMessage,
        ),
        ListLoaded<ExamPaper>(:final items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.screenMargin),
          children: [
            for (final day in {for (final paper in items) paper.examDate}) ...[
              PaperDayCard(
                key: ValueKey('childDatesheet.day.$day'),
                day: day,
                papers: [
                  for (final paper in items)
                    if (paper.examDate == day) _ChildPaperTile(paper: paper),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          ],
        ),
      },
    );
  }
}

class _ChildPaperTile extends StatelessWidget {
  const new({required this.paper});

  final ExamPaper paper;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lines = [
      l10n.timeSlotTimes(paper.startTime, paper.endTime),
      if (paper.roomName case final room?) l10n.paperRoom(room),
      l10n.paperMarks(paper.maxMarks, paper.passingMarks),
    ];
    return AppCard(
      key: ValueKey('childDatesheet.paper.${paper.id}'),
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(paper.subjectName, style: Theme.of(context).textTheme.titleSmall),
          for (final line in lines) WholeWordText(line),
        ],
      ),
    );
  }
}
