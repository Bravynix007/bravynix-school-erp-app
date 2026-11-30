import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_date_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_dropdown_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/exams/domain/exam.dart';
import 'package:bravynix_school_erp/features/exams/domain/exams_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/bloc/exam_form_bloc.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/exam_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which Institution the form adds an exam to, the exam it edits (null to add) and the academic year it sits in. The
/// year bounds the days that can be picked and is the one a new exam is added to; null when the list could not name it
/// (the days are then bounded by the server alone, and a new exam goes to the current year).
class ExamFormArgs {
  const new({required this.institutionId, this.exam, this.year});

  final String institutionId;
  final Exam? exam;
  final AcademicYear? year;
}

/// School setup → Exams → Add, or Edit on one exam (EXM-02, EXM-03). Closes with `true` once saved, so the list behind
/// it reads again.
class ExamFormPage extends StatelessWidget {
  const new({required this.args, super.key});

  final ExamFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => ExamFormBloc(
      getIt<ExamsRepository>(),
      args.institutionId,
      academicYearId: args.exam == null ? args.year?.id : null,
      existing: args.exam,
    ),
    child: ExamFormView(exam: args.exam, year: args.year),
  );
}

class ExamFormView extends StatefulWidget {
  const new({this.exam, this.year, super.key});

  final Exam? exam;
  final AcademicYear? year;

  @override
  State<ExamFormView> createState() => _ExamFormViewState();
}

class _ExamFormViewState extends State<ExamFormView> {
  late final TextEditingController _name = TextEditingController(text: widget.exam?.name);
  late ExamType? _type = widget.exam?.type;
  late String _start = widget.exam?.startDate ?? '';
  late String _end = widget.exam?.endDate ?? '';

  /// The fields a refusal can name; a refusal that names anything else is said above the form.
  static const _fields = {'name', 'examType', 'startDate', 'endDate'};

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// The days of the year when it is known, else a wide range the server judges.
  Future<void> _pick(String current, ValueChanged<String> chosen) async {
    final year = widget.year;
    final first = year == null ? DateTime(2000) : DateTime.parse(year.startDate);
    final last = year == null ? DateTime(2100) : DateTime.parse(year.endDate);
    final picked = await pickSchoolDay(context, day: current, firstDay: first, lastDay: last);
    if (picked != null) setState(() => chosen(picked));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final exam = widget.exam;
    return BlocConsumer<ExamFormBloc, ExamFormState>(
      listenWhen: (previous, current) => current is ExamFormSaved,
      listener: (context, _) {
        AppSnackbar.show(context, message: l10n.examSaved, kind: AppSnackbarKind.success);
        context.pop(true);
      },
      builder: (context, state) {
        final editing = state is ExamFormEditing ? state : const ExamFormEditing(saving: true);
        final failure = editing.failure;
        String? error(String field) => failure == null ? null : examFieldError(l10n, failure, field);
        // A refused field is shown under it; any other refusal (a paper outside, a stale exam) is said above.
        final onFields = failure != null && failure.namesOnly(_fields);
        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: exam == null ? l10n.examAddTitle : l10n.examEditTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenMargin),
                    children: [
                      if (failure != null && !onFields) ...[
                        // The exam was changed meanwhile and no endpoint reads one exam, so the list is read again.
                        InlineMessage.error(
                          examErrorText(l10n, failure),
                          key: const Key('examForm.error'),
                          actionLabel: failure.code == 'VERSION_CONFLICT' ? l10n.backToList : null,
                          onAction: () => context.pop(true),
                          actionKey: const Key('examForm.backToList'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      if (widget.year case final year?) ...[
                        InlineMessage.info(l10n.examYearNote(year.name), key: const Key('examForm.year')),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      AppTextField(
                        key: const Key('examForm.name'),
                        label: l10n.examName,
                        controller: _name,
                        helper: l10n.examNameHelper,
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('name'),
                        inputFormatters: [LengthLimitingTextInputFormatter(100)],
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppDropdownField<ExamType>(
                        key: const Key('examForm.type'),
                        label: l10n.examType,
                        value: _type,
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('examType'),
                        items: [
                          for (final type in ExamType.values)
                            DropdownMenuItem(value: type, child: Text(examTypeName(l10n, type))),
                        ],
                        onChanged: (value) => setState(() => _type = value),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppDateField(
                        key: const Key('examForm.start'),
                        label: l10n.examStart,
                        valueText: Formatters.schoolDate(_start),
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('startDate'),
                        onTap: () => _pick(_start, (day) => _start = day),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppDateField(
                        key: const Key('examForm.end'),
                        label: l10n.examEnd,
                        valueText: Formatters.schoolDate(_end),
                        required: true,
                        requiredLabel: l10n.fieldRequired,
                        error: error('endDate'),
                        onTap: () => _pick(_end, (day) => _end = day),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: StickyBottomActions(
              primaryLabel: l10n.examSave,
              primaryLoading: editing.saving,
              onPrimary: editing.saving
                  ? null
                  : () => context.read<ExamFormBloc>().add(
                      ExamFormSubmitted(ExamFields(name: _name.text, type: _type, startDate: _start, endDate: _end)),
                    ),
              secondaryLabel: l10n.cancel,
              onSecondary: () => Navigator.maybePop(context),
            ),
          ),
        );
      },
    );
  }
}
