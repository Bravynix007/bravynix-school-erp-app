import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_date_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_dropdown_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/clock_time_picker.dart';
import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_paper.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam_papers_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/paper_form_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/paper_text.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';
import 'package:bravynix_school_erp/features/subjects/domain/subjects_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The exam a paper is added to, the paper that is changed (null to add), and the section a new paper starts in.
class PaperFormArgs {
  const new({required this.exam, this.paper, this.sectionId});

  final Exam exam;
  final ExamPaper? paper;
  final String? sectionId;
}

/// Datesheet → Add paper, or Edit on one (EXM-06, EXM-07). Closes with `true` once saved, so the datesheet behind it reads
/// again.
class PaperFormPage extends StatelessWidget {
  const new({required this.args, super.key});

  final PaperFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => PaperFormBloc(
      getIt<ExamPapersRepository>(),
      SectionOptionsSource(
        years: getIt<AcademicYearsRepository>(),
        classes: getIt<ClassesRepository>(),
        sections: getIt<SectionsRepository>(),
      ),
      getIt<SubjectsRepository>(),
      getIt<StaffRepository>(),
      exam: args.exam,
      existing: args.paper,
    )..add(const PaperFormStarted()),
    child: PaperFormView(exam: args.exam, paper: args.paper, sectionId: args.sectionId),
  );
}

class PaperFormView extends StatefulWidget {
  const new({required this.exam, this.paper, this.sectionId, super.key});

  final Exam exam;
  final ExamPaper? paper;
  final String? sectionId;

  @override
  State<PaperFormView> createState() => _PaperFormViewState();
}

class _PaperFormViewState extends State<PaperFormView> {
  late String? _sectionId = widget.paper?.sectionId ?? widget.sectionId;
  late String? _subjectId = widget.paper?.subjectId;
  late String _date = widget.paper?.examDate ?? '';
  late String _start = widget.paper?.startTime ?? '';
  late String _end = widget.paper?.endTime ?? '';
  late final TextEditingController _room = TextEditingController(text: widget.paper?.roomName);
  late final TextEditingController _max = TextEditingController(text: (widget.paper?.maxMarks ?? 100).toString());
  late final TextEditingController _passing = TextEditingController(
    text: (widget.paper?.passingMarks ?? 35).toString(),
  );
  late String? _teacherId = widget.paper?.subjectTeacher?.id;
  late String? _invigilatorId = widget.paper?.invigilator?.id;

  /// The fields a refusal can name; a refusal that names anything else is said above the form.
  static const _fields = {
    'sectionId',
    'subjectId',
    'examDate',
    'startTime',
    'endTime',
    'roomName',
    'maxMarks',
    'passingMarks',
    'subjectTeacherStaffMemberId',
    'invigilatorStaffMemberId',
  };

  /// The marks of a paper have at most four digits (1 to 1,000).
  static final List<TextInputFormatter> _marksFormatters = [
    FilteringTextInputFormatter.digitsOnly,
    LengthLimitingTextInputFormatter(4),
  ];

  @override
  void dispose() {
    _room.dispose();
    _max.dispose();
    _passing.dispose();
    super.dispose();
  }

  /// [chosen] if the form offers it, else null: a section, subject or person no longer offered must be chosen again.
  static String? _offered(String? chosen, Iterable<String> ids) => ids.contains(chosen) ? chosen : null;

  /// The staff the form offers, and the paper's own teacher and invigilator when they are not among them (blocked or
  /// moved since): a change of room must not take them off the paper (EXM-07), so they stay chosen under their name.
  List<PaperStaff> _people(PaperOptions options) => [
    for (final member in options.staff) PaperStaff(id: member.id, name: member.fullName),
    for (final own in {?widget.paper?.subjectTeacher, ?widget.paper?.invigilator})
      if (!options.staff.any((member) => member.id == own.id)) own,
  ];

  Future<void> _pickDay() async {
    final picked = await pickSchoolDay(
      context,
      day: _date.isEmpty ? null : _date,
      firstDay: DateTime.parse(widget.exam.startDate),
      lastDay: DateTime.parse(widget.exam.endDate),
      initialDay: DateTime.parse(widget.exam.startDate),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime(String current, ValueChanged<String> chosen) async {
    final picked = await pickClockTime(context, current: current);
    if (picked != null) setState(() => chosen(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final paper = widget.paper;
    return BlocConsumer<PaperFormBloc, PaperFormState>(
      listenWhen: (previous, current) => current is PaperFormSaved,
      listener: (context, _) {
        AppSnackbar.show(context, message: l10n.paperSaved, kind: AppSnackbarKind.success);
        context.pop(true);
      },
      builder: (context, state) {
        final editing = state is PaperFormEditing ? state : null;
        final failure = editing?.failure;
        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: paper == null ? l10n.paperAddTitle : l10n.paperEditTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: switch (state) {
                    PaperFormLoading() || PaperFormSaved() => SkeletonCards(
                      semanticLabel: l10n.loading,
                      heights: const [64, 64, 64],
                    ),
                    PaperFormLoadFailed(:final failure) when failure.refused => StatePanel.forbidden(
                      key: const Key('paperForm.forbidden'),
                      title: paperErrorText(l10n, failure),
                    ),
                    PaperFormLoadFailed(:final failure) => StatePanel.error(
                      key: const Key('paperForm.failed'),
                      title: paperErrorText(l10n, failure),
                      actionLabel: l10n.retry,
                      onAction: () => context.read<PaperFormBloc>().add(const PaperFormStarted()),
                    ),
                    PaperFormEditing(:final options)
                        when paper == null && (options.sections.isEmpty || options.subjects.isEmpty) =>
                      StatePanel.empty(
                        key: const Key('paperForm.noOptions'),
                        title: l10n.paperNoOptionsTitle,
                        message: l10n.paperNoOptionsMessage,
                      ),
                    PaperFormEditing(:final options) => _form(context, l10n, options, failure),
                  },
                ),
              ],
            ),
            bottomNavigationBar:
                editing == null ||
                    (paper == null && (editing.options.sections.isEmpty || editing.options.subjects.isEmpty))
                ? null
                : StickyBottomActions(
                    primaryLabel: l10n.paperSave,
                    primaryLoading: editing.saving,
                    onPrimary: editing.saving ? null : () => _submit(context, editing.options),
                    secondaryLabel: l10n.cancel,
                    onSecondary: () => Navigator.maybePop(context),
                  ),
          ),
        );
      },
    );
  }

  void _submit(BuildContext context, PaperOptions options) => context.read<PaperFormBloc>().add(
    PaperFormSubmitted(
      PaperFields(
        sectionId: _offered(_sectionId, [for (final section in options.sections) section.id]),
        subjectId: _offered(_subjectId, [for (final subject in options.subjects) subject.id]),
        examDate: _date,
        startTime: _start,
        endTime: _end,
        maxMarks: _max.text,
        passingMarks: _passing.text,
        roomName: _room.text,
        subjectTeacherId: _offered(_teacherId, [for (final member in _people(options)) member.id]),
        invigilatorId: _offered(_invigilatorId, [for (final member in _people(options)) member.id]),
      ),
    ),
  );

  Widget _form(BuildContext context, AppLocalizations l10n, PaperOptions options, ApiFailure? failure) {
    final paper = widget.paper;
    final exam = widget.exam;
    String? error(String field) => failure == null ? null : paperFieldError(l10n, failure, field);
    // A refused field is shown under it; any other refusal (a stale paper, marks already entered) is said above.
    final onFields = failure != null && failure.namesOnly(_fields);
    final staff = _people(options);
    final staffIds = [for (final member in staff) member.id];
    List<DropdownMenuItem<String?>> people() => [
      DropdownMenuItem<String?>(child: Text(l10n.paperNone)),
      for (final member in staff) DropdownMenuItem<String?>(value: member.id, child: Text(member.name)),
    ];
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        if (failure != null && !onFields) ...[
          // The paper was changed or removed meanwhile and no endpoint reads one paper, so the datesheet is read again.
          InlineMessage.error(
            paperErrorText(l10n, failure),
            key: const Key('paperForm.error'),
            actionLabel: failure.outdatesCopy ? l10n.backToList : null,
            onAction: () => context.pop(true),
            actionKey: const Key('paperForm.backToList'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        InlineMessage.info(
          l10n.paperExamNote(exam.name, Formatters.schoolDate(exam.startDate), Formatters.schoolDate(exam.endDate)),
          key: const Key('paperForm.examNote'),
        ),
        if (paper != null) ...[
          const SizedBox(height: AppSpacing.xs),
          InlineMessage.info(l10n.paperFixedNote, key: const Key('paperForm.fixedNote')),
        ],
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String>(
          key: const Key('paperForm.section'),
          label: l10n.paperSection,
          value: _offered(_sectionId, [for (final section in options.sections) section.id]),
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('sectionId'),
          items: [
            for (final section in options.sections) DropdownMenuItem(value: section.id, child: Text(section.name)),
          ],
          // The section and the subject are fixed once the paper is added.
          onChanged: paper == null ? (value) => setState(() => _sectionId = value) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String>(
          key: const Key('paperForm.subject'),
          label: l10n.paperSubject,
          value: _offered(_subjectId, [for (final subject in options.subjects) subject.id]),
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('subjectId'),
          items: [
            for (final subject in options.subjects) DropdownMenuItem(value: subject.id, child: Text(subject.name)),
          ],
          onChanged: paper == null ? (value) => setState(() => _subjectId = value) : null,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDateField(
          key: const Key('paperForm.date'),
          label: l10n.paperDate,
          valueText: Formatters.schoolDate(_date),
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('examDate'),
          onTap: _pickDay,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDateField(
          key: const Key('paperForm.start'),
          label: l10n.paperStart,
          valueText: _start,
          icon: Icons.schedule_outlined,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('startTime'),
          onTap: () => _pickTime(_start, (time) => _start = time),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDateField(
          key: const Key('paperForm.end'),
          label: l10n.paperEnd,
          valueText: _end,
          icon: Icons.schedule_outlined,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('endTime'),
          onTap: () => _pickTime(_end, (time) => _end = time),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('paperForm.room'),
          label: l10n.paperRoomLabel,
          controller: _room,
          error: error('roomName'),
          inputFormatters: [LengthLimitingTextInputFormatter(50)],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('paperForm.max'),
          label: l10n.paperMaxMarks,
          controller: _max,
          helper: l10n.paperMaxMarksHelper,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('maxMarks'),
          keyboardType: TextInputType.number,
          inputFormatters: _marksFormatters,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('paperForm.passing'),
          label: l10n.paperPassingMarks,
          controller: _passing,
          helper: l10n.paperPassingMarksHelper,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('passingMarks'),
          keyboardType: TextInputType.number,
          inputFormatters: _marksFormatters,
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String?>(
          key: const Key('paperForm.teacher'),
          label: l10n.paperTeacherLabel,
          value: _offered(_teacherId, staffIds),
          error: error('subjectTeacherStaffMemberId'),
          items: people(),
          onChanged: (value) => setState(() => _teacherId = value),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String?>(
          key: const Key('paperForm.invigilator'),
          label: l10n.paperInvigilatorLabel,
          value: _offered(_invigilatorId, staffIds),
          error: error('invigilatorStaffMemberId'),
          items: people(),
          onChanged: (value) => setState(() => _invigilatorId = value),
        ),
      ],
    );
  }
}
