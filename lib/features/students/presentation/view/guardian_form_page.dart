import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/guardian_form_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/guardian_fields.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_error_text.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_frame.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Whose guardians the form changes: it adds one to the student, or edits one of theirs.
class GuardianFormArgs {
  const new add(this.studentId) : guardianId = null;

  const new edit(this.studentId, String this.guardianId);

  final String studentId;

  /// The guardian being edited; null when adding one.
  final String? guardianId;
}

/// A student's profile → Add guardian (GDN-02), or Edit on a guardian (GDN-03). It closes with true when the profile
/// behind has to be read again.
class GuardianFormPage extends StatelessWidget {
  const new({required this.args, super.key});

  final GuardianFormArgs args;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => GuardianFormBloc(
      getIt<StudentsRepository>(),
      studentId: args.studentId,
      guardianId: args.guardianId,
    )..add(const GuardianFormStarted()),
    child: const GuardianFormView(),
  );
}

class GuardianFormView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final adding = context.read<GuardianFormBloc>().guardianId == null;
    final title = adding ? l10n.studentAddGuardian : l10n.guardianEditTitle;
    return BlocConsumer<GuardianFormBloc, GuardianFormState>(
      listener: (context, state) {
        if (state is GuardianFormSaved) {
          AppSnackbar.show(
            context,
            message: adding ? l10n.guardianAdded(state.name) : l10n.studentSaved(state.name),
            kind: AppSnackbarKind.success,
          );
          context.pop(true);
        }
      },
      builder: (context, state) => switch (state) {
        // A read of another version builds new fields, so no typed text outlives the record it was typed on.
        GuardianFormReady() => _Form(key: ValueKey(state.existing?.version), state: state, title: title),
        GuardianFormFailed(:final failure) when failure.refused => StudentFrame(
          title: title,
          child: StatePanel.forbidden(
            key: const Key('guardianForm.forbidden'),
            title: guardianErrorText(l10n, failure),
          ),
        ),
        // Removed meanwhile, or the student deactivated: the profile behind reads again.
        GuardianFormFailed(:final failure) when failure.code == 'NOT_FOUND' => StaleCopyGuard(
          stale: true,
          child: StudentFrame(
            title: title,
            child: StatePanel.empty(key: const Key('guardianForm.notFound'), title: guardianErrorText(l10n, failure)),
          ),
        ),
        GuardianFormFailed(:final failure) => StudentFrame(
          title: title,
          child: StatePanel.error(
            key: const Key('guardianForm.failed'),
            title: guardianErrorText(l10n, failure),
            actionLabel: l10n.retry,
            onAction: () => context.read<GuardianFormBloc>().add(const GuardianFormStarted()),
          ),
        ),
        GuardianFormLoading() || GuardianFormSaved() => StudentFrame(
          title: title,
          child: SkeletonCards(semanticLabel: l10n.loading, heights: const [280]),
        ),
      },
    );
  }
}

class _Form extends StatelessWidget {
  const new({required this.state, required this.title, super.key});

  final GuardianFormReady state;
  final String title;

  /// A save that changes the login signs that person out and mails them, so it is asked first.
  Future<void> _save(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GuardianFormBloc>();
    if (state.problems == null && state.changesLogin) {
      final email = state.entry.texts.email.trim();
      final removes = email.isEmpty;
      final confirmed = await showConfirmDialog(
        context: context,
        title: removes ? l10n.guardianLoginRemoveTitle : l10n.guardianLoginChangeTitle,
        message: removes ? l10n.guardianLoginRemoveMessage : l10n.guardianLoginChangeMessage(email),
        confirmLabel: removes ? l10n.guardianLoginRemoveConfirm : l10n.guardianLoginChangeConfirm,
        cancelLabel: l10n.cancel,
        destructive: removes,
      );
      if (confirmed != true) return;
    }
    bloc.add(const GuardianFormSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<GuardianFormBloc>();
    final failure = state.failure;
    // A save that failed on fields of this form is shown under them; any other failure is said above Save.
    final banner = failure != null && !failure.namesOnly(guardianFields.toSet())
        ? guardianErrorText(l10n, failure)
        : null;
    return StaleCopyGuard(
      // The record is not as the screen behind shows it (changed or removed meanwhile, or the list full), so it reads
      // again.
      stale: state.outdated || (failure != null && (failure.outdatesCopy || failure.code == 'GUARDIAN_LIMIT_REACHED')),
      child: Scaffold(
        body: Column(
          children: [
            AppTopBar(title: title, onBack: () => Navigator.maybePop(context), backTooltip: l10n.back),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.screenMargin),
                children: [
                  AppCard(
                    child: GuardianFields(
                      entry: state.entry,
                      keyPrefix: 'guardianForm',
                      errorOf: (field) => failure == null ? null : failureFieldText(l10n, failure, field),
                      onTextsChanged: (texts) => bloc.add(GuardianFormEdited(texts)),
                      onRelationChosen: (relation) => bloc.add(GuardianFormRelationChosen(relation)),
                      // The primary mark is taken away only by giving it to another guardian.
                      onPrimaryChanged: state.existing?.isPrimary ?? false
                          ? null
                          : (value) => bloc.add(GuardianFormPrimaryChosen(isPrimary: value)),
                      onEmergencyChanged: (value) => bloc.add(GuardianFormEmergencyChosen(isEmergencyContact: value)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: StickyBottomActions(
          primaryLabel: l10n.formSave,
          primaryLoading: state.saving,
          onPrimary: state.saving ? null : () => unawaited(_save(context)),
          secondaryLabel: l10n.cancel,
          onSecondary: () => Navigator.maybePop(context),
          notice: banner == null
              ? null
              : InlineMessage.error(
                  banner,
                  key: const Key('guardianForm.error'),
                  // Someone else saved first, so the guardian is read again before another Save can succeed.
                  actionLabel: failure?.code == 'VERSION_CONFLICT' ? l10n.institutionReload : null,
                  onAction: failure?.code == 'VERSION_CONFLICT' ? () => bloc.add(const GuardianFormStarted()) : null,
                  actionKey: const Key('guardianForm.reload'),
                ),
        ),
      ),
    );
  }
}
