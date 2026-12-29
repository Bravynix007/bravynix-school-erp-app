import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_form_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/guardian_fields.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// One guardian of a new student: the [GuardianFields], told to the [StudentFormBloc], with the row's number and Remove.
class GuardianRow extends StatelessWidget {
  const new({required this.entry, required this.index, required this.canRemove, required this.errorOf, super.key});

  final GuardianEntry entry;

  /// The row's place in the list, from 0: how the API names it.
  final int index;

  /// A student keeps at least one guardian.
  final bool canRemove;

  /// The error the API gave for a field of this row (`firstName`), if any.
  final String? Function(String field) errorOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<StudentFormBloc>();
    final number = index + 1;
    final id = entry.id;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(l10n.studentGuardianRow(number), style: Theme.of(context).textTheme.titleMedium),
          ),
          const SizedBox(height: AppSpacing.xs),
          GuardianFields(
            entry: entry,
            keyPrefix: 'studentForm.guardian.$id',
            errorOf: errorOf,
            onTextsChanged: (texts) => bloc.add(StudentGuardianEdited(id, texts)),
            onRelationChosen: (relation) => bloc.add(StudentGuardianRelationChosen(id, relation)),
            // Another is chosen to take the mark, so it is never switched off.
            onPrimaryChanged: entry.isPrimary ? null : (_) => bloc.add(StudentGuardianPrimaryChosen(id)),
            onEmergencyChanged: (value) => bloc.add(StudentGuardianEmergencyChosen(id, isEmergencyContact: value)),
          ),
          if (canRemove) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: Key('studentForm.guardian.$id.remove'),
              label: l10n.studentRemoveGuardian(number),
              icon: Icons.delete_outline,
              variant: AppButtonVariant.text,
              size: AppButtonSize.medium,
              onPressed: () => bloc.add(StudentGuardianRemoved(id)),
            ),
          ],
        ],
      ),
    );
  }
}
