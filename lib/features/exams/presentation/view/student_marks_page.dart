import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_result.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheet.dart';
import 'package:bravynix_school_erp/features/exams/domain/marks_sheets_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/student_marks_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/marks_text.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/result_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which student's marks the screen opens for: the exam, the student, what to call them, and the marks they hold on each
/// paper of the exam now.
class StudentMarksArgs {
  const new({required this.examId, required this.studentId, required this.name, required this.papers});

  final String examId;
  final String studentId;
  final String name;
  final List<PaperMark> papers;
}

/// Exams → Results → a student → Edit marks: one student's marks on each paper of the exam, corrected together by an
/// Owner or an Admin (EXM-18). A Locked paper is verified and final, so it is shown and not edited. Goes back with `true`
/// once the marks are saved, so the results read the section again.
class StudentMarksPage extends StatelessWidget {
  const new({required this.args, super.key});

  final StudentMarksArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.studentMarksTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocProvider(
              create: (_) => StudentMarksBloc(getIt<MarksSheetsRepository>(), args.examId, args.studentId, args.papers),
              child: _MarksForm(args: args),
            ),
          ),
        ],
      ),
    );
  }
}

/// The marks as typed, kept while the save is refused so nothing typed is lost.
class _MarksForm extends StatefulWidget {
  const new({required this.args});

  final StudentMarksArgs args;

  @override
  State<_MarksForm> createState() => _MarksFormState();
}

class _MarksFormState extends State<_MarksForm> {
  late final Map<String, TextEditingController> _marks = {
    for (final paper in widget.args.papers) paper.paperId: TextEditingController(text: _typed(paper.marks)),
  };
  late final Set<String> _absent = {
    for (final paper in widget.args.papers)
      if (paper.isAbsent) paper.paperId,
  };

  /// 40.0 as "40" and 87.5 as "87.5".
  static String _typed(double? marks) {
    if (marks == null) return '';
    return marks == marks.roundToDouble() ? marks.toInt().toString() : marks.toString();
  }

  @override
  void initState() {
    super.initState();
    for (final controller in _marks.values) {
      controller.addListener(() => setState(() {}));
    }
  }

  @override
  void dispose() {
    for (final controller in _marks.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Whether what is typed for the paper is not what the student holds on it: "40.0" and "40" are the same mark.
  bool _changed(PaperMark paper) {
    final text = _marks[paper.paperId]!.text.trim();
    if (_absent.contains(paper.paperId) != paper.isAbsent) return true;
    if (paper.isAbsent) return false;
    if (text.isEmpty || paper.marks == null) return text.isEmpty != (paper.marks == null);
    return double.tryParse(text) != paper.marks;
  }

  /// The papers whose marks were changed; only these are sent, so no other paper is touched.
  List<PaperEntry> get _entries => [
    for (final paper in widget.args.papers)
      if (!paper.locked && _changed(paper))
        PaperEntry(
          paperId: paper.paperId,
          marks: _marks[paper.paperId]!.text,
          isAbsent: _absent.contains(paper.paperId),
        ),
  ];

  void _setAbsent(String paperId, {required bool absent}) => setState(() {
    if (absent) {
      _absent.add(paperId);
      _marks[paperId]!.clear();
    } else {
      _absent.remove(paperId);
    }
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<StudentMarksBloc, StudentMarksState>(
      listenWhen: (_, state) => state is StudentMarksSaved,
      listener: (context, _) => context.pop(true),
      builder: (context, state) {
        final working = state is StudentMarksSaving;
        final failure = state is StudentMarksEditing ? state.failure : null;
        final entries = _entries;
        return Scaffold(
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.screenMargin),
            children: [
              Text(widget.args.name, style: Theme.of(context).textTheme.titleMedium),
              for (final paper in widget.args.papers)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.xs),
                  child: AppCard(
                    key: ValueKey('studentMarks.paper.${paper.paperId}'),
                    padding: const EdgeInsets.all(AppSpacing.sm),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xxs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(paper.subjectName, style: Theme.of(context).textTheme.titleSmall),
                            StatusChip(
                              label: openPaperStatus(l10n, paper.status),
                              tone: paper.locked ? StatusTone.success : StatusTone.neutral,
                            ),
                          ],
                        ),
                        if (paper.locked)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xxs),
                            child: Text(l10n.studentMarksLockedNote, style: Theme.of(context).textTheme.bodyMedium),
                          ),
                        const SizedBox(height: AppSpacing.xs),
                        AppTextField(
                          key: ValueKey('studentMarks.field.${paper.paperId}'),
                          label: l10n.marksFieldLabel,
                          controller: _marks[paper.paperId],
                          enabled: !paper.locked && !_absent.contains(paper.paperId) && !working,
                          // A suffix sits where an icon does: centred on the field's line and kept off its border.
                          suffix: Padding(
                            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
                            child: Center(widthFactor: 1, child: Text(l10n.marksOutOf(paper.maxMarks))),
                          ),
                          keyboardType: const TextInputType.numberWithOptions(decimal: true),
                          inputFormatters: decimalInputFormatters(integerDigits: 4),
                          error: failure == null ? null : marksFieldError(l10n, failure, paper.paperId, paper.maxMarks),
                        ),
                        AppSwitchTile(
                          key: ValueKey('studentMarks.absent.${paper.paperId}'),
                          title: l10n.marksAbsent,
                          value: _absent.contains(paper.paperId),
                          onChanged: paper.locked || working
                              ? null
                              : (value) => _setAbsent(paper.paperId, absent: value),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: StickyBottomActions(
            primaryLabel: l10n.studentMarksSave,
            primaryLoading: working,
            onPrimary: working || entries.isEmpty
                ? null
                : () => context.read<StudentMarksBloc>().add(StudentMarksSaveRequested(entries)),
            notice: failure == null
                ? null
                : InlineMessage.error(marksErrorText(l10n, failure), key: const Key('studentMarks.error')),
          ),
        );
      },
    );
  }
}
