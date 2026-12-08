import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/model/gender.dart';
import 'package:bravynix_school_erp/core/model/phone.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_dropdown_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/optional_date_field.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_form_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_error_text.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_text.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/person_form_fields.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/person_names.dart';
import 'package:bravynix_school_erp/features/staff/domain/staff_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What the form needs: the Institution a new enquiry is added to, and the [enquiry] to change, or null to add one.
class EnquiryFormArgs {
  const new({required this.institutionId, this.enquiry});

  final String institutionId;
  final Enquiry? enquiry;
}

/// Admissions → Add enquiry, or Edit on one (ADM-02, ADM-04). The quick add of the PRD is the first four fields; the full
/// enquiry is the rest. Closes with `true` once saved, so the list reads again.
class EnquiryFormPage extends StatelessWidget {
  const new({required this.args, this.clock = DateTime.now, super.key});

  final EnquiryFormArgs args;

  /// What "today" is, for the dates the form allows.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => EnquiryFormBloc(
      getIt<AdmissionsRepository>(),
      getIt<ClassesRepository>(),
      getIt<StaffRepository>(),
      institutionId: args.institutionId,
      existing: args.enquiry,
    )..add(const EnquiryFormStarted()),
    child: EnquiryFormView(enquiry: args.enquiry, today: Formatters.parseDay(Formatters.schoolDay(clock()))!),
  );
}

class EnquiryFormView extends StatefulWidget {
  const new({required this.today, this.enquiry, super.key});

  final Enquiry? enquiry;

  /// The school day: a follow-up is today or later, a birth date before it.
  final DateTime today;

  @override
  State<EnquiryFormView> createState() => _EnquiryFormViewState();
}

class _EnquiryFormViewState extends State<EnquiryFormView> {
  late final _firstName = TextEditingController(text: widget.enquiry?.firstName);
  late final _lastName = TextEditingController(text: widget.enquiry?.lastName);
  late final _phoneCode = TextEditingController(text: widget.enquiry?.phone.countryCode ?? Phone.indiaDialCode);
  late final _phoneNumber = TextEditingController(text: widget.enquiry?.phone.number);
  late final _alternate = TextEditingController(text: widget.enquiry?.alternateContact);
  late final _email = TextEditingController(text: widget.enquiry?.email);
  late final _fatherName = TextEditingController(text: widget.enquiry?.fatherName);
  late final _motherName = TextEditingController(text: widget.enquiry?.motherName);
  late final _fatherPhone = TextEditingController(text: widget.enquiry?.fatherPhone);
  late final _motherPhone = TextEditingController(text: widget.enquiry?.motherPhone);
  late final _fatherOccupation = TextEditingController(text: widget.enquiry?.fatherOccupation);
  late final _motherOccupation = TextEditingController(text: widget.enquiry?.motherOccupation);
  late final _address = TextEditingController(text: widget.enquiry?.address);
  late final _previousSchool = TextEditingController(text: widget.enquiry?.previousSchool);
  late final _sourceDetail = TextEditingController(text: widget.enquiry?.sourceDetail);
  late final _remarks = TextEditingController(text: widget.enquiry?.remarks);
  late String? _classId = widget.enquiry?.classId;
  late Gender? _gender = widget.enquiry?.gender;
  late String? _dateOfBirth = widget.enquiry?.dateOfBirth;
  late EnquirySource? _source = widget.enquiry?.source;
  late String? _followUpDate = widget.enquiry?.followUpDate;
  late String? _staffId = widget.enquiry?.assignedStaff?.id;

  /// The fields a refusal can name; a refusal that names anything else is said above the form.
  static const _fields = {
    'studentFirstName',
    'studentLastName',
    'classId',
    'studentPhone',
    'studentPhone.countryCode',
    'studentPhone.number',
    'email',
    'gender',
    'dateOfBirth',
    'fatherName',
    'motherName',
    'fatherPhone',
    'motherPhone',
    'alternateContactNumber',
    'fatherOccupation',
    'motherOccupation',
    'residentialAddress',
    'previousSchoolName',
    'enquirySource',
    'enquirySourceDetail',
    'followUpDate',
    'remarks',
    'assignedStaffMemberId',
  };

  @override
  void dispose() {
    for (final controller in [
      _firstName,
      _lastName,
      _phoneCode,
      _phoneNumber,
      _alternate,
      _email,
      _fatherName,
      _motherName,
      _fatherPhone,
      _motherPhone,
      _fatherOccupation,
      _motherOccupation,
      _address,
      _previousSchool,
      _sourceDetail,
      _remarks,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  /// [chosen] if the form offers it, else null: a class or person no longer offered must be chosen again.
  static String? _offered(String? chosen, Iterable<String> ids) => ids.contains(chosen) ? chosen : null;

  /// The staff the form offers, and the one the enquiry is given to when they are not among them (blocked or moved
  /// since): a change of remarks must not take the enquiry off them, so they stay chosen under their name.
  List<EnquiryStaff> _people(EnquiryOptions options) => [
    ...options.staff,
    if (widget.enquiry?.assignedStaff case final own? when !options.staff.any((member) => member.id == own.id)) own,
  ];

  void _submit(EnquiryOptions options) => context.read<EnquiryFormBloc>().add(
    EnquiryFormSubmitted(
      EnquiryFields(
        firstName: _firstName.text,
        lastName: _lastName.text,
        classId: _offered(_classId, [for (final item in options.classes) item.id]),
        phoneCode: _phoneCode.text,
        phoneNumber: _phoneNumber.text,
        email: _email.text,
        gender: _gender,
        dateOfBirth: _dateOfBirth,
        fatherName: _fatherName.text,
        motherName: _motherName.text,
        fatherPhone: _fatherPhone.text,
        motherPhone: _motherPhone.text,
        alternateContact: _alternate.text,
        fatherOccupation: _fatherOccupation.text,
        motherOccupation: _motherOccupation.text,
        address: _address.text,
        previousSchool: _previousSchool.text,
        source: _source,
        sourceDetail: _sourceDetail.text,
        followUpDate: _followUpDate,
        remarks: _remarks.text,
        assignedStaffId: _offered(_staffId, [for (final member in _people(options)) member.id]),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final adding = widget.enquiry == null;
    return BlocConsumer<EnquiryFormBloc, EnquiryFormState>(
      listenWhen: (previous, current) => current is EnquiryFormSaved,
      listener: (context, state) {
        if (state is EnquiryFormSaved) {
          AppSnackbar.show(
            context,
            message: l10n.enquirySaved(state.enquiry.fullName),
            kind: AppSnackbarKind.success,
          );
          context.pop(true);
        }
      },
      builder: (context, state) {
        final editing = state is EnquiryFormEditing ? state : null;
        final failure = editing?.failure;
        final noClasses = editing != null && editing.options.classes.isEmpty;
        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: adding ? l10n.enquiryAddTitle : l10n.enquiryEditTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: switch (state) {
                    EnquiryFormLoading() || EnquiryFormSaved() => SkeletonCards(
                      semanticLabel: l10n.loading,
                      heights: const [64, 64, 64],
                    ),
                    EnquiryFormLoadFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                      key: const Key('enquiryForm.forbidden'),
                      title: enquiryErrorText(l10n, failure),
                    ),
                    EnquiryFormLoadFailed(:final failure) => StatePanel.error(
                      key: const Key('enquiryForm.failed'),
                      title: enquiryErrorText(l10n, failure),
                      actionLabel: l10n.retry,
                      onAction: () => context.read<EnquiryFormBloc>().add(const EnquiryFormStarted()),
                    ),
                    EnquiryFormEditing() when noClasses => StatePanel.empty(
                      key: const Key('enquiryForm.noClasses'),
                      title: l10n.errorEnquiryNoClasses,
                    ),
                    EnquiryFormEditing(:final options) => _form(context, l10n, options, failure),
                  },
                ),
              ],
            ),
            bottomNavigationBar: editing == null || noClasses
                ? null
                : StickyBottomActions(
                    primaryLabel: l10n.enquirySave,
                    primaryLoading: editing.saving,
                    onPrimary: editing.saving ? null : () => _submit(editing.options),
                    secondaryLabel: l10n.cancel,
                    onSecondary: () => Navigator.maybePop(context),
                  ),
          ),
        );
      },
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, EnquiryOptions options, ApiFailure? failure) {
    String? error(String field) => failure == null ? null : enquiryFieldError(l10n, failure, field);
    final staff = _people(options);
    final today = widget.today;
    final classId = _offered(_classId, [for (final item in options.classes) item.id]);
    final staffId = _offered(_staffId, [for (final member in staff) member.id]);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        // A refused field is shown under it; any other refusal (a stale enquiry, one that became a student) is said above.
        if (failure != null && !failure.namesOnly(_fields)) ...[
          // The enquiry was changed or removed meanwhile, so what is behind this form reads it again.
          InlineMessage.error(
            enquiryErrorText(l10n, failure),
            key: const Key('enquiryForm.error'),
            actionLabel: failure.outdatesCopy || failure.code == 'ENQUIRY_ALREADY_CONVERTED' ? l10n.backToList : null,
            onAction: () => context.pop(true),
            actionKey: const Key('enquiryForm.backToList'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        SectionHeader(title: l10n.enquirySectionQuick),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('enquiryForm.firstName'),
          label: l10n.enquiryFieldStudent,
          controller: _firstName,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('studentFirstName'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String>(
          key: const Key('enquiryForm.class'),
          label: l10n.enquiryFieldClass,
          value: classId,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('classId'),
          items: [
            for (final item in options.classes) DropdownMenuItem(value: item.id, child: Text(item.displayName)),
          ],
          onChanged: (id) => setState(() => _classId = id),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.email'),
          label: l10n.enquiryFieldEmail,
          controller: _email,
          required: true,
          requiredLabel: l10n.fieldRequired,
          keyboardType: TextInputType.emailAddress,
          error: error('email'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        PhoneFields(
          keyPrefix: 'enquiryForm',
          countryCode: _phoneCode,
          number: _phoneNumber,
          alternate: _alternate,
          errorOf: error,
          phoneField: 'studentPhone',
          alternateField: 'alternateContactNumber',
        ),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.enquirySectionMore),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('enquiryForm.lastName'),
          label: l10n.personLastName,
          controller: _lastName,
          error: error('studentLastName'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<Gender?>(
          key: const Key('enquiryForm.gender'),
          label: l10n.personGender,
          value: _gender,
          error: error('gender'),
          items: [
            DropdownMenuItem<Gender?>(child: Text(l10n.choiceNone)),
            for (final option in Gender.values)
              DropdownMenuItem<Gender?>(value: option, child: Text(genderName(l10n, option))),
          ],
          onChanged: (gender) => setState(() => _gender = gender),
        ),
        const SizedBox(height: AppSpacing.sm),
        OptionalDateField(
          key: const Key('enquiryForm.dateOfBirth'),
          label: l10n.personDateOfBirth,
          day: _dateOfBirth,
          hint: l10n.chooseDate,
          clearLabel: l10n.clearDate(l10n.personDateOfBirth),
          firstDay: DateTime(today.year - 30),
          lastDay: today,
          initialDay: DateTime(today.year - 5),
          error: error('dateOfBirth'),
          onChanged: (day) => setState(() => _dateOfBirth = day),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.address'),
          label: l10n.enquiryFieldAddress,
          controller: _address,
          maxLines: 3,
          error: error('residentialAddress'),
          inputFormatters: [LengthLimitingTextInputFormatter(1000)],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.previousSchool'),
          label: l10n.enquiryFieldPreviousSchool,
          controller: _previousSchool,
          error: error('previousSchoolName'),
          inputFormatters: [LengthLimitingTextInputFormatter(200)],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.enquirySectionParents),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('enquiryForm.fatherName'),
          label: l10n.enquiryFieldFatherName,
          controller: _fatherName,
          error: error('fatherName'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.fatherPhone'),
          label: l10n.enquiryFieldFatherPhone,
          controller: _fatherPhone,
          mono: true,
          keyboardType: TextInputType.phone,
          error: error('fatherPhone'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.fatherOccupation'),
          label: l10n.enquiryFieldFatherOccupation,
          controller: _fatherOccupation,
          error: error('fatherOccupation'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.motherName'),
          label: l10n.enquiryFieldMotherName,
          controller: _motherName,
          error: error('motherName'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.motherPhone'),
          label: l10n.enquiryFieldMotherPhone,
          controller: _motherPhone,
          mono: true,
          keyboardType: TextInputType.phone,
          error: error('motherPhone'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.motherOccupation'),
          label: l10n.enquiryFieldMotherOccupation,
          controller: _motherOccupation,
          error: error('motherOccupation'),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.enquirySectionFollowUp),
        const SizedBox(height: AppSpacing.xs),
        AppDropdownField<EnquirySource?>(
          key: const Key('enquiryForm.source'),
          label: l10n.enquiryFieldSource,
          value: _source,
          error: error('enquirySource'),
          items: [
            DropdownMenuItem<EnquirySource?>(child: Text(l10n.choiceNone)),
            for (final source in EnquirySource.values)
              DropdownMenuItem<EnquirySource?>(value: source, child: Text(EnquiryText.source(l10n, source))),
          ],
          onChanged: (source) => setState(() => _source = source),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.sourceDetail'),
          label: l10n.enquiryFieldSourceDetail,
          controller: _sourceDetail,
          error: error('enquirySourceDetail'),
          inputFormatters: [LengthLimitingTextInputFormatter(150)],
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        OptionalDateField(
          key: const Key('enquiryForm.followUpDate'),
          label: l10n.enquiryFieldFollowUpDate,
          day: _followUpDate,
          hint: l10n.chooseDate,
          clearLabel: l10n.clearDate(l10n.enquiryFieldFollowUpDate),
          // A date already past stays shown, and is let go by clearing or choosing another.
          firstDay: [today, ?_followUpDate == null ? null : Formatters.parseDay(_followUpDate!)].reduce(
            (a, b) => a.isBefore(b) ? a : b,
          ),
          lastDay: DateTime(today.year + 2, today.month, today.day),
          error: error('followUpDate'),
          onChanged: (day) => setState(() => _followUpDate = day),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<String?>(
          key: const Key('enquiryForm.staff'),
          label: l10n.enquiryFieldAssignedTo,
          value: staffId,
          error: error('assignedStaffMemberId'),
          items: [
            DropdownMenuItem<String?>(child: Text(l10n.enquiryUnassigned)),
            for (final member in staff) DropdownMenuItem<String?>(value: member.id, child: Text(member.name)),
          ],
          onChanged: (id) => setState(() => _staffId = id),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('enquiryForm.remarks'),
          label: l10n.enquiryFieldRemarks,
          controller: _remarks,
          maxLines: 4,
          error: error('remarks'),
          inputFormatters: [LengthLimitingTextInputFormatter(2000)],
        ),
      ],
    );
  }
}
