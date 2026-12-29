import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_dropdown_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/person_form_fields.dart';
import 'package:bravynix_school_erp/features/students/domain/student_draft.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_entry.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_names.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The names the API gives the fields of a guardian, so a form shows an error under the field it names: as they are for
/// one guardian (GDN-02, GDN-03), and after `guardians[1].` for a row of a new student (STU-02).
const guardianFields = [
  'firstName',
  'lastName',
  'relation',
  'phone',
  'phone.countryCode',
  'phone.number',
  'alternatePhone',
  'email',
  'occupation',
  'isPrimary',
  'isEmergencyContact',
];

/// The fields of one guardian. It owns the text controllers and reports what is typed, so the bloc of the form holds the
/// whole guardian while this is the only thing that touches the text fields.
class GuardianFields extends StatefulWidget {
  const new({
    required this.entry,
    required this.keyPrefix,
    required this.errorOf,
    required this.onTextsChanged,
    required this.onRelationChosen,
    required this.onPrimaryChanged,
    required this.onEmergencyChanged,
    super.key,
  });

  /// What the form holds; the text fields start from it.
  final GuardianEntry entry;

  /// Starts each field's widget key.
  final String keyPrefix;

  /// The error for a field (`firstName`), if any.
  final String? Function(String field) errorOf;

  final ValueChanged<GuardianTexts> onTextsChanged;
  final ValueChanged<GuardianRelation?> onRelationChosen;

  /// Null where the primary mark cannot be changed here: exactly one guardian is primary, and it is taken from one by
  /// giving it to another.
  final ValueChanged<bool>? onPrimaryChanged;
  final ValueChanged<bool> onEmergencyChanged;

  @override
  State<GuardianFields> createState() => _GuardianFieldsState();
}

class _GuardianFieldsState extends State<GuardianFields> {
  late final _firstName = TextEditingController(text: widget.entry.texts.firstName);
  late final _lastName = TextEditingController(text: widget.entry.texts.lastName);
  late final _code = TextEditingController(text: widget.entry.texts.countryCode);
  late final _number = TextEditingController(text: widget.entry.texts.number);
  late final _alternate = TextEditingController(text: widget.entry.texts.alternatePhone);
  late final _email = TextEditingController(text: widget.entry.texts.email);
  late final _occupation = TextEditingController(text: widget.entry.texts.occupation);

  @override
  void dispose() {
    for (final controller in [_firstName, _lastName, _code, _number, _alternate, _email, _occupation]) {
      controller.dispose();
    }
    super.dispose();
  }

  void _changed() => widget.onTextsChanged(
    GuardianTexts(
      firstName: _firstName.text,
      lastName: _lastName.text,
      countryCode: _code.text,
      number: _number.text,
      alternatePhone: _alternate.text,
      email: _email.text,
      occupation: _occupation.text,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = widget.entry;
    final prefix = widget.keyPrefix;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          key: Key('$prefix.firstName'),
          label: l10n.personFirstName,
          controller: _firstName,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: widget.errorOf('firstName'),
          onChanged: (_) => _changed(),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: Key('$prefix.lastName'),
          label: l10n.personLastName,
          controller: _lastName,
          error: widget.errorOf('lastName'),
          onChanged: (_) => _changed(),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppDropdownField<GuardianRelation?>(
          key: Key('$prefix.relation'),
          label: l10n.studentGuardianRelation,
          value: entry.relation,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: widget.errorOf('relation'),
          items: [
            DropdownMenuItem<GuardianRelation?>(child: Text(l10n.choiceNone)),
            for (final relation in GuardianRelation.values)
              DropdownMenuItem<GuardianRelation?>(value: relation, child: Text(relationName(l10n, relation))),
          ],
          onChanged: widget.onRelationChosen,
        ),
        const SizedBox(height: AppSpacing.sm),
        PhoneFields(
          keyPrefix: prefix,
          countryCode: _code,
          number: _number,
          alternate: _alternate,
          errorOf: widget.errorOf,
          phoneField: 'phone',
          alternateField: 'alternatePhone',
          onChanged: (_) => _changed(),
          lastAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: Key('$prefix.email'),
          label: l10n.studentGuardianEmail,
          controller: _email,
          helper: l10n.studentGuardianEmailHelper,
          required: entry.needsEmail,
          requiredLabel: l10n.fieldRequired,
          keyboardType: TextInputType.emailAddress,
          error: widget.errorOf('email'),
          onChanged: (_) => _changed(),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: Key('$prefix.occupation'),
          label: l10n.studentGuardianOccupation,
          controller: _occupation,
          error: widget.errorOf('occupation'),
          onChanged: (_) => _changed(),
          textInputAction: TextInputAction.done,
        ),
        AppSwitchTile(
          key: Key('$prefix.primary'),
          title: l10n.studentGuardianPrimary,
          value: entry.isPrimary,
          onChanged: widget.onPrimaryChanged,
        ),
        if (widget.errorOf('isPrimary') case final message?)
          Text(
            message,
            key: Key('$prefix.primaryError'),
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
          ),
        AppSwitchTile(
          key: Key('$prefix.emergency'),
          title: l10n.studentGuardianEmergency,
          value: entry.isEmergencyContact,
          onChanged: widget.onEmergencyChanged,
        ),
      ],
    );
  }
}
