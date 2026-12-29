import 'dart:async';

import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_tag.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_entry.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_removal_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_profile_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/guardian_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_error_text.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_names.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The parents and guardians on a student's profile. For an active student an Owner or Admin adds one (GDN-02, up to
/// five), edits one (GDN-03) and removes one that is not the primary (GDN-04); the profile then reads again. Needs a
/// [StudentProfileBloc] above it, and for an active student a [GuardianRemovalBloc].
class StudentGuardiansSection extends StatelessWidget {
  const new({required this.record, super.key});

  final StudentRecord record;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(title: l10n.studentFormGuardians),
        const SizedBox(height: AppSpacing.xs),
        // A deactivated student's guardians are not changed (GDN-03 and GDN-04 are 404).
        if (record.isActive)
          _Editable(record: record)
        else
          for (final guardian in record.guardians) ...[
            _GuardianCard(guardian: guardian),
            const SizedBox(height: AppSpacing.xs),
          ],
      ],
    );
  }
}

class _Editable extends StatelessWidget {
  const new({required this.record});

  final StudentRecord record;

  /// A form that closes with true changed the guardians, or found them changed: the profile reads again.
  Future<void> _open(BuildContext context, GuardianFormArgs args) async {
    final bloc = context.read<StudentProfileBloc>();
    final changed = await context.push<bool>(AppRoutes.studentGuardian, extra: args);
    if (changed ?? false) bloc.add(const StudentProfileRequested());
  }

  Future<void> _confirmRemove(BuildContext context, Guardian guardian) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GuardianRemovalBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.guardianRemoveTitle(guardian.fullName),
      message: l10n.guardianRemoveMessage,
      confirmLabel: l10n.guardianRemove,
      cancelLabel: l10n.cancel,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (confirmed ?? false) bloc.add(GuardianRemovalConfirmed(guardian.id, guardian.fullName));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final full = record.guardians.length >= maxGuardians;
    return BlocConsumer<GuardianRemovalBloc, GuardianRemovalState>(
      listener: (context, state) {
        if (state is GuardianRemovalDone) {
          AppSnackbar.show(context, message: l10n.guardianRemoved(state.name), kind: AppSnackbarKind.success);
        } else if (state is GuardianRemovalRefused) {
          AppSnackbar.show(
            context,
            message: guardianErrorText(l10n, state.failure),
            kind: AppSnackbarKind.error,
            dismissLabel: l10n.dismiss,
          );
        }
        // Removed, or refused because the guardians are not as shown: the profile reads again.
        if (state is GuardianRemovalDone ||
            (state is GuardianRemovalRefused && (state.failure.outdatesCopy || state.failure.statusCode == 422))) {
          context.read<StudentProfileBloc>().add(const StudentProfileRequested());
        }
      },
      builder: (context, state) {
        final working = state is GuardianRemovalWorking;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final guardian in record.guardians) ...[
              _GuardianCard(
                guardian: guardian,
                children: [
                  if (guardian.email == null) ...[
                    const SizedBox(height: AppSpacing.xs),
                    InlineMessage.info(l10n.guardianNoLogin),
                  ],
                  if (guardian.isPrimary && record.guardians.length > 1) ...[
                    const SizedBox(height: AppSpacing.xs),
                    Text(l10n.guardianKeepPrimary, style: Theme.of(context).textTheme.bodySmall),
                  ],
                  const SizedBox(height: AppSpacing.xs),
                  Wrap(
                    spacing: AppSpacing.xs,
                    children: [
                      AppButton(
                        key: Key('studentProfile.guardian.${guardian.id}.edit'),
                        label: l10n.guardianEdit,
                        icon: Icons.edit_outlined,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.medium,
                        onPressed: working
                            ? null
                            : () => unawaited(_open(context, GuardianFormArgs.edit(record.id, guardian.id))),
                      ),
                      if (!guardian.isPrimary)
                        AppButton(
                          key: Key('studentProfile.guardian.${guardian.id}.remove'),
                          label: l10n.guardianRemove,
                          icon: Icons.delete_outline,
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.medium,
                          loading: state is GuardianRemovalWorking && state.guardianId == guardian.id,
                          onPressed: working ? null : () => unawaited(_confirmRemove(context, guardian)),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppButton(
              key: const Key('studentProfile.addGuardian'),
              label: l10n.studentAddGuardian,
              icon: Icons.add,
              variant: AppButtonVariant.secondary,
              onPressed: full || working ? null : () => unawaited(_open(context, GuardianFormArgs.add(record.id))),
            ),
            if (full) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(l10n.errorGuardianLimit, style: Theme.of(context).textTheme.bodySmall),
            ],
          ],
        );
      },
    );
  }
}

/// One guardian as the record holds them, with [children] under the details.
class _GuardianCard extends StatelessWidget {
  const new({required this.guardian, this.children = const []});

  final Guardian guardian;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final relation = guardian.relation;
    return AppCard(
      key: ValueKey('studentProfile.guardian.${guardian.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(guardian.fullName, style: text.titleMedium),
          if (relation != null) Text(relationName(l10n, relation), style: text.bodySmall),
          const SizedBox(height: AppSpacing.xxs),
          KeyValueRow(label: l10n.personMobile, value: guardian.phone.display),
          if (guardian.alternatePhone case final number?) KeyValueRow(label: l10n.personAlternateNumber, value: number),
          if (guardian.email case final email?) KeyValueRow(label: l10n.studentGuardianEmail, value: email),
          if (guardian.occupation case final occupation?)
            KeyValueRow(label: l10n.studentGuardianOccupation, value: occupation),
          if (guardian.isPrimary || guardian.isEmergencyContact) ...[
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              children: [
                if (guardian.isPrimary) AppTag(l10n.studentGuardianPrimary),
                if (guardian.isEmergencyContact) AppTag(l10n.studentGuardianEmergency),
              ],
            ),
          ],
          ...children,
        ],
      ),
    );
  }
}
