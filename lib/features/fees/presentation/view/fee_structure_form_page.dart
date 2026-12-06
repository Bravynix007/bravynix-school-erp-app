import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/amount_text.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_date_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_dropdown_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_segmented_control.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_year.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_form.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_structure_form_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_error_text.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which Institution the form adds a structure to, what the list behind it is narrowed to (the form starts on that class,
/// section and year), and the structure it edits (null to add).
class FeeFormArgs {
  const new({required this.institutionId, required this.filter, this.structure});

  final String institutionId;
  final StudentFilter filter;
  final FeeStructure? structure;
}

/// Manage Fees → Add Fees, or Edit on the Fees Breakdown card (FEE-02, FEE-04, PRD 8.2). Closes with `true` once saved,
/// so the screen behind it reads again.
class FeeStructureFormPage extends StatelessWidget {
  const new({required this.args, super.key});

  final FeeFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => FeeStructureFormBloc(
      getIt<FeesRepository>(),
      SectionOptionsSource(
        years: getIt<AcademicYearsRepository>(),
        classes: getIt<ClassesRepository>(),
        sections: getIt<SectionsRepository>(),
      ),
      args.institutionId,
      existing: args.structure,
    )..add(const FeeStructureFormStarted()),
    child: FeeStructureFormView(args: args),
  );
}

/// One category's three fields.
class _CategoryRow {
  new({this.id, String name = '', String amount = '', String discount = ''})
    : name = TextEditingController(text: name),
      amount = TextEditingController(text: amount),
      discount = TextEditingController(text: discount);

  final String? id;
  final TextEditingController name;
  final TextEditingController amount;
  final TextEditingController discount;

  FeeCategoryFields get fields =>
      FeeCategoryFields(id: id, name: name.text, amount: amount.text, discount: discount.text);

  void dispose() {
    name.dispose();
    amount.dispose();
    discount.dispose();
  }
}

class FeeStructureFormView extends StatefulWidget {
  const new({required this.args, super.key});

  final FeeFormArgs args;

  @override
  State<FeeStructureFormView> createState() => _FeeStructureFormViewState();
}

class _FeeStructureFormViewState extends State<FeeStructureFormView> {
  late final FeeStructure? _existing = widget.args.structure;
  late String? _yearId = _existing?.academicYearId ?? widget.args.filter.academicYearId;
  late String? _classId = _existing?.classId ?? widget.args.filter.classId;
  late FeeApplyTo _applyTo =
      _existing?.applyTo ?? (widget.args.filter.sectionId == null ? FeeApplyTo.wholeClass : FeeApplyTo.wholeSection);
  late String? _sectionId = _existing?.sectionId ?? widget.args.filter.sectionId;
  late final List<_CategoryRow> _categories = [
    for (final category in _existing?.categories ?? const <FeeCategory>[])
      _CategoryRow(
        id: category.id,
        name: category.name,
        amount: category.amount,
        discount: isZeroAmount(category.discountAmount) ? '' : category.discountAmount,
      ),
    if (_existing == null) _CategoryRow(),
  ];
  late final List<String?> _dates = _existing == null
      ? [null]
      : [for (final instalment in _existing.instalments) instalment.dueDate];
  FeeFormProblems _problems = const {};

  /// The year was not chosen by the filter: the current one is offered when the options arrive.
  bool _yearDefaulted = false;

  @override
  void dispose() {
    for (final category in _categories) {
      category.dispose();
    }
    super.dispose();
  }

  FeeFormFields get _fields => FeeFormFields(
    academicYearId: _yearId,
    classId: _classId,
    applyTo: _applyTo,
    sectionId: _applyTo == FeeApplyTo.wholeSection ? _sectionId : null,
    categories: [for (final category in _categories) category.fields],
    instalmentDates: _dates,
  );

  AcademicYear? _year(SectionOptions options) => options.years.where((year) => year.id == _yearId).firstOrNull;

  void _save(BuildContext context, SectionOptions options) {
    final year = _year(options);
    final problems = checkFeeForm(
      _fields,
      chooseScope: _existing == null,
      yearStart: year?.startDate,
      yearEnd: year?.endDate,
    );
    setState(() => _problems = problems);
    if (problems.isEmpty) context.read<FeeStructureFormBloc>().add(FeeStructureFormSubmitted(_fields));
  }

  Future<void> _pickDate(int index, SectionOptions options) async {
    final year = _year(options);
    final first = year == null ? null : Formatters.parseDay(year.startDate);
    final last = year == null ? null : Formatters.parseDay(year.endDate);
    final picked = await pickSchoolDay(
      context,
      day: _dates[index],
      initialDay: first,
      firstDay: first ?? DateTime(2000),
      lastDay: last ?? DateTime(2100),
    );
    if (picked != null && mounted) setState(() => _dates[index] = picked);
  }

  /// The edit touches accounts that have paid: asks, and saves again with the confirmation.
  Future<void> _confirmPaid(BuildContext context, ApiFailure failure) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<FeeStructureFormBloc>();
    final count = failure.details['paidAccountCount'];
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.feesConfirmPaidTitle,
      message: l10n.feesConfirmPaidMessage(count is int ? count : 1),
      confirmLabel: l10n.feesConfirmPaidSave,
      cancelLabel: l10n.cancel,
      icon: Icons.warning_amber_outlined,
    );
    if ((confirmed ?? false) && !bloc.isClosed) {
      bloc.add(FeeStructureFormSubmitted(_fields, confirmAffectsPaidAccounts: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isEdit = _existing != null;
    return BlocConsumer<FeeStructureFormBloc, FeeStructureFormState>(
      listenWhen: (previous, current) =>
          current is FeeStructureFormSaved ||
          (current is FeeStructureFormEditing && current.failure?.code == 'CONFIRMATION_REQUIRED') ||
          (current is FeeStructureFormEditing && previous is FeeStructureFormLoading),
      listener: (context, state) {
        switch (state) {
          case FeeStructureFormSaved():
            AppSnackbar.show(
              context,
              message: isEdit ? l10n.feesUpdated : l10n.feesAdded,
              kind: AppSnackbarKind.success,
            );
            context.pop(true);
          case FeeStructureFormEditing(:final failure?) when failure.code == 'CONFIRMATION_REQUIRED':
            unawaited(_confirmPaid(context, failure));
          case FeeStructureFormEditing(:final options):
            // The first look at the options: the current year is offered when the filter chose none.
            if (_yearId == null && !_yearDefaulted) {
              _yearDefaulted = true;
              setState(() => _yearId = options.firstYearId);
            }
          default:
        }
      },
      builder: (context, state) {
        final editing = state is FeeStructureFormEditing ? state : null;
        final failure = editing?.failure;
        final onFields = failure != null && feeFieldsShown(failure);
        final problems = {...feeProblemsOf(failure ?? const ApiFailure.invalid(<FieldError>[])), ..._problems};
        String? error(String field) {
          final problem = problems[field];
          return problem == null ? null : feeProblemText(l10n, field, problem);
        }

        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: isEdit ? l10n.feesFormEditTitle : l10n.feesFormAddTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: switch (state) {
                    FeeStructureFormLoading() || FeeStructureFormSaved() => SkeletonCards(
                      semanticLabel: l10n.loading,
                      heights: const [220, 180],
                    ),
                    FeeStructureFormFailed(:final failure) => StatePanel.error(
                      key: const Key('feeForm.failed'),
                      title: feeErrorText(l10n, failure),
                      actionLabel: failure.refused ? null : l10n.retry,
                      onAction: failure.refused
                          ? null
                          : () => context.read<FeeStructureFormBloc>().add(const FeeStructureFormStarted()),
                    ),
                    FeeStructureFormEditing(:final options) => ListView(
                      padding: const EdgeInsets.all(AppSpacing.screenMargin),
                      children: [
                        if (failure != null && !onFields && failure.code != 'CONFIRMATION_REQUIRED') ...[
                          // A structure changed meanwhile is read again by the screen behind.
                          InlineMessage.error(
                            feeErrorText(l10n, failure),
                            key: const Key('feeForm.error'),
                            actionLabel: failure.outdatesCopy ? l10n.backToList : null,
                            onAction: () => context.pop(true),
                            actionKey: const Key('feeForm.backToList'),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                        ],
                        ..._scope(l10n, options, error),
                        const SizedBox(height: AppSpacing.md),
                        ..._categorySection(l10n, error),
                        const SizedBox(height: AppSpacing.md),
                        ..._instalmentSection(l10n, options, error),
                      ],
                    ),
                  },
                ),
              ],
            ),
            bottomNavigationBar: editing == null
                ? null
                : StickyBottomActions(
                    primaryLabel: l10n.feesFormSave,
                    primaryLoading: editing.saving,
                    onPrimary: editing.saving ? null : () => _save(context, editing.options),
                    secondaryLabel: l10n.cancel,
                    onSecondary: () => Navigator.maybePop(context),
                  ),
          ),
        );
      },
    );
  }

  /// Year, class, apply to and section; for an edit they are shown and cannot be changed.
  List<Widget> _scope(AppLocalizations l10n, SectionOptions options, String? Function(String field) error) {
    if (_existing != null) {
      // A section's name already says its class.
      final className = options.classes.where((choice) => choice.id == _classId).map((choice) => choice.name);
      final sectionName = options.sections.nameOf(_sectionId);
      return [
        InlineMessage.info(l10n.feesFormScopeNote, key: const Key('feeForm.scopeNote')),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Text(
            [?_year(options)?.name, sectionName ?? className.firstOrNull].nonNulls.join(' · '),
            key: const Key('feeForm.scope'),
          ),
        ),
      ];
    }
    final sections = options.sections.inClass(_classId);
    return [
      AppDropdownField<String>(
        key: const Key('feeForm.year'),
        label: l10n.feesFormYear,
        value: options.years.any((year) => year.id == _yearId) ? _yearId : null,
        hint: l10n.feesFormChoose,
        required: true,
        requiredLabel: l10n.fieldRequired,
        error: error('academicYearId'),
        items: [for (final year in options.years) DropdownMenuItem(value: year.id, child: Text(year.name))],
        onChanged: (id) => setState(() => _yearId = id),
      ),
      const SizedBox(height: AppSpacing.sm),
      AppDropdownField<String>(
        key: const Key('feeForm.class'),
        label: l10n.feesFormClass,
        value: options.classes.any((choice) => choice.id == _classId) ? _classId : null,
        hint: l10n.feesFormChoose,
        required: true,
        requiredLabel: l10n.fieldRequired,
        error: error('classId'),
        items: [for (final choice in options.classes) DropdownMenuItem(value: choice.id, child: Text(choice.name))],
        onChanged: (id) => setState(() {
          _classId = id;
          _sectionId = null;
        }),
      ),
      const SizedBox(height: AppSpacing.sm),
      Text(l10n.feesFormApplyTo, style: Theme.of(context).textTheme.labelMedium),
      const SizedBox(height: AppSpacing.xxs),
      AppSegmentedControl<FeeApplyTo>(
        key: const Key('feeForm.applyTo'),
        options: FeeApplyTo.values,
        labelOf: (option) => option == FeeApplyTo.wholeClass ? l10n.feesAppliesToClass : l10n.feesAppliesToSection,
        selected: _applyTo,
        onChanged: (option) => setState(() => _applyTo = option),
      ),
      if (_applyTo == FeeApplyTo.wholeSection) ...[
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String>(
          key: const Key('feeForm.section'),
          label: l10n.feesFormSection,
          value: sections.any((section) => section.id == _sectionId) ? _sectionId : null,
          hint: l10n.feesFormChoose,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('sectionId'),
          items: [for (final section in sections) DropdownMenuItem(value: section.id, child: Text(section.name))],
          onChanged: (id) => setState(() => _sectionId = id),
        ),
      ],
    ];
  }

  List<Widget> _categorySection(AppLocalizations l10n, String? Function(String field) error) => [
    SectionHeader(title: l10n.feesFormCategories),
    for (final (index, category) in _categories.indexed) ...[
      AppCard(
        key: ValueKey('feeForm.category.$index'),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.feesFormCategoryTitle(index + 1), style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              key: ValueKey('feeForm.category.$index.name'),
              label: l10n.feesFormCategoryName,
              hint: l10n.feesFormCategoryNameHint,
              controller: category.name,
              required: true,
              requiredLabel: l10n.fieldRequired,
              maxLength: 60,
              error: error('categories[$index].categoryName'),
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              key: ValueKey('feeForm.category.$index.amount'),
              label: l10n.feesFormCategoryAmount,
              controller: category.amount,
              required: true,
              requiredLabel: l10n.fieldRequired,
              error: error('categories[$index].amount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: decimalInputFormatters(integerDigits: 10),
              textInputAction: TextInputAction.next,
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              key: ValueKey('feeForm.category.$index.discount'),
              label: l10n.feesFormCategoryDiscount,
              controller: category.discount,
              error: error('categories[$index].discountAmount'),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: decimalInputFormatters(integerDigits: 10),
              textInputAction: TextInputAction.done,
              onChanged: (_) => setState(() {}),
            ),
            if (_categories.length > 1)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: AppButton(
                  key: ValueKey('feeForm.category.$index.remove'),
                  label: l10n.feesFormRemoveCategory(index + 1),
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.medium,
                  onPressed: () => setState(() => _categories.removeAt(index).dispose()),
                ),
              ),
          ],
        ),
      ),
      const SizedBox(height: AppSpacing.xs),
    ],
    AppButton(
      key: const Key('feeForm.addCategory'),
      label: l10n.feesFormAddCategory,
      icon: Icons.add,
      variant: AppButtonVariant.secondary,
      onPressed: _categories.length >= maxFeeCategories ? null : () => setState(() => _categories.add(_CategoryRow())),
    ),
    const SizedBox(height: AppSpacing.xs),
    AmountSplitRow(label: l10n.feesFormTotal, amount: decimalOfPaise(_fields.totalPaise), emphasis: true),
  ];

  List<Widget> _instalmentSection(
    AppLocalizations l10n,
    SectionOptions options,
    String? Function(String field) error,
  ) => [
    SectionHeader(title: l10n.feesFormInstalments),
    Row(
      children: [
        Expanded(child: Text(l10n.feesFormInstalmentCount, style: Theme.of(context).textTheme.bodyLarge)),
        IconButton(
          key: const Key('feeForm.fewer'),
          tooltip: l10n.feesFormInstalmentFewer,
          icon: const Icon(Icons.remove_circle_outline),
          onPressed: _dates.length <= 1 ? null : () => setState(_dates.removeLast),
        ),
        Text('${_dates.length}', key: const Key('feeForm.count'), style: Theme.of(context).textTheme.titleMedium),
        IconButton(
          key: const Key('feeForm.more'),
          tooltip: l10n.feesFormInstalmentMore,
          icon: const Icon(Icons.add_circle_outline),
          onPressed: _dates.length >= maxFeeInstalments ? null : () => setState(() => _dates.add(null)),
        ),
      ],
    ),
    for (final (index, date) in _dates.indexed) ...[
      AppDateField(
        key: ValueKey('feeForm.date.$index'),
        label: l10n.feesFormInstalmentDue(index + 1),
        valueText: date == null ? '' : Formatters.schoolDate(date),
        hint: l10n.feesFormChoose,
        required: true,
        requiredLabel: l10n.fieldRequired,
        error: error('instalments[$index].dueDate'),
        onTap: () => unawaited(_pickDate(index, options)),
      ),
      const SizedBox(height: AppSpacing.xs),
    ],
  ];
}
