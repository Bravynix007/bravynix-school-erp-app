import 'dart:async';

import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_deactivation_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_profile_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_error_text.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_leaving_sheet.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_move_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_promote_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// What an Owner or Admin does with one active student from their profile: Move (STU-08), Promote (STU-09) and
/// Deactivate (STU-05). Move and Promote need the placement the student holds now. Each ends with the profile reading
/// again, so it shows what changed. Needs a [StudentProfileBloc] and a [StudentDeactivationBloc] above it.
class StudentManageSection extends StatelessWidget {
  const new({required this.profile, super.key});

  final StudentProfile profile;

  /// A form that closes with true changed the student: the profile reads again.
  Future<void> _open(BuildContext context, String route, Object args) async {
    final bloc = context.read<StudentProfileBloc>();
    final saved = await context.push<bool>(route, extra: args);
    if (saved ?? false) bloc.add(const StudentProfileRequested());
  }

  Future<void> _confirmDeactivate(BuildContext context) async {
    final bloc = context.read<StudentDeactivationBloc>();
    final reason = await showStudentLeavingSheet(context, name: profile.record.fullName);
    if (reason != null) bloc.add(StudentDeactivationConfirmed(reason));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final entry = profile.listEntry;
    return BlocConsumer<StudentDeactivationBloc, StudentDeactivationState>(
      listenWhen: (previous, current) =>
          current is StudentDeactivationDone ||
          (current is StudentDeactivationRefused && current.failure.code == 'NOT_FOUND'),
      listener: (context, state) {
        if (state is StudentDeactivationDone) {
          AppSnackbar.show(
            context,
            message: l10n.studentsDeactivated(profile.record.fullName),
            kind: AppSnackbarKind.success,
          );
        }
        // Done, or deactivated meanwhile: the profile reads again and shows them so, without this section.
        context.read<StudentProfileBloc>().add(const StudentProfileRequested());
      },
      builder: (context, state) {
        final working = state is StudentDeactivationWorking;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SectionHeader(title: l10n.studentManageTitle),
            const SizedBox(height: AppSpacing.xs),
            AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (state case StudentDeactivationRefused(:final failure)) ...[
                    InlineMessage.error(studentErrorText(l10n, failure), key: const Key('studentManage.error')),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                  if (entry != null) ...[
                    AppButton(
                      key: const Key('studentManage.move'),
                      label: l10n.studentsMove,
                      icon: Icons.swap_horiz,
                      variant: AppButtonVariant.secondary,
                      onPressed: working
                          ? null
                          : () => unawaited(_open(context, AppRoutes.studentMove, StudentMoveArgs(entry))),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    AppButton(
                      key: const Key('studentManage.promote'),
                      label: l10n.studentsPromote,
                      icon: Icons.trending_up,
                      variant: AppButtonVariant.secondary,
                      onPressed: working
                          ? null
                          : () => unawaited(_open(context, AppRoutes.studentPromote, StudentPromoteArgs.one(entry))),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                  ],
                  AppButton(
                    key: const Key('studentManage.deactivate'),
                    label: l10n.studentsDeactivate,
                    variant: AppButtonVariant.danger,
                    loading: working,
                    onPressed: working ? null : () => unawaited(_confirmDeactivate(context)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
        );
      },
    );
  }
}
