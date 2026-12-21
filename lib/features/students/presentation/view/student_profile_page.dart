import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/photos/photo_links.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/theme/app_text_styles.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_tag.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/bloc/send_notification_bloc.dart'
    show NotifyTarget;
import 'package:bravynix_school_erp/features/attendance/presentation/view/student_attendance_tile.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/exams/presentation/view/student_results_tile.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/student_fees_tile.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/masters/domain/masters_repository.dart';
import 'package:bravynix_school_erp/features/people/presentation/bloc/access_block_bloc.dart';
import 'package:bravynix_school_erp/features/people/presentation/bloc/profile_photo_bloc.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/person_names.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/personal_rows.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/profile_photo_section.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student_profile.dart';
import 'package:bravynix_school_erp/features/students/domain/students_repository.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_deactivation_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_profile_bloc.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_access_section.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_error_text.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_frame.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_identity_section.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_manage_section.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_names.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Students → one student (STU-03): their photo, who they are, where they sit, their guardians and the
/// identity numbers, the Aadhaar masked.
class StudentProfilePage extends StatelessWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => StudentProfileBloc(
      getIt<StudentsRepository>(),
      getIt<MastersRepository>(),
      getIt<ClassesRepository>(),
      getIt<SectionsRepository>(),
      id,
    )..add(const StudentProfileRequested()),
    child: const StudentProfileView(),
  );
}

class StudentProfileView extends StatelessWidget {
  const new({super.key});

  /// A saved change shows here, so the profile is read again when the form closes with true.
  static Future<void> _openEditForm(BuildContext context) async {
    final bloc = context.read<StudentProfileBloc>();
    final saved = await context.push<bool>(AppRoutes.studentForm, extra: StudentFormArgs.edit(bloc.id));
    if (saved ?? false) bloc.add(const StudentProfileRequested());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<StudentProfileBloc, StudentProfileState>(
      builder: (context, state) => StudentFrame(
        title: l10n.studentProfileTitle,
        actions: [
          if (state case StudentProfileLoaded(:final profile))
            AppIconButton(
              key: const Key('studentProfile.notify'),
              icon: Icons.campaign_outlined,
              tooltip: l10n.sendNotifyTitle(profile.record.fullName),
              onPressed: () => unawaited(
                context.push(
                  AppRoutes.sendNotification,
                  extra: NotifyTarget.student(id: profile.record.id, name: profile.record.fullName),
                ),
              ),
            ),
          // A deactivated student cannot be edited (STU-04 is 404).
          if (state case StudentProfileLoaded(:final profile) when profile.record.isActive)
            AppIconButton(
              key: const Key('studentProfile.edit'),
              icon: Icons.edit_outlined,
              tooltip: l10n.studentEditTitle,
              onPressed: () => _openEditForm(context),
            ),
        ],
        child: switch (state) {
          StudentProfileLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [160, 112]),
          StudentProfileFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
            key: const Key('studentProfile.forbidden'),
            title: studentProfileErrorText(l10n, failure),
          ),
          StudentProfileFailed(:final failure) when failure.code == 'NOT_FOUND' => StatePanel.empty(
            key: const Key('studentProfile.notFound'),
            title: studentProfileErrorText(l10n, failure),
          ),
          StudentProfileFailed(:final failure) => StatePanel.error(
            key: const Key('studentProfile.failed'),
            title: studentProfileErrorText(l10n, failure),
            actionLabel: l10n.retry,
            onAction: () => context.read<StudentProfileBloc>().add(const StudentProfileRequested()),
          ),
          // The profile reads again (Try again, an edit) with a new record, so the blocs are made anew with it.
          StudentProfileLoaded(:final profile) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (_) => AccessBlockBloc<StudentRecord>(
                  profile.record,
                  isBlocked: (record) => record.isBlocked,
                  block: (record) => getIt<StudentsRepository>().block(record.id),
                  unblock: (record) => getIt<StudentsRepository>().unblock(record.id),
                  read: (record) => getIt<StudentsRepository>().student(record.id),
                ),
              ),
              // The photo of a deactivated student is not changed (STU-04 is 404).
              BlocProvider(
                create: (context) => ProfilePhotoBloc<StudentRecord>(
                  context.read<PhotoLinks>(),
                  profile.record,
                  photoOf: (record) => record.photoFileId,
                  save: profile.record.isActive
                      ? (record, fileId) => getIt<StudentsRepository>().setPhoto(record.id, record.version, fileId)
                      : null,
                  read: (record) => getIt<StudentsRepository>().student(record.id),
                )..add(const ProfilePhotoRequested()),
              ),
              if (profile.record.isActive)
                BlocProvider(
                  create: (_) => StudentDeactivationBloc(getIt<StudentsRepository>(), profile.record.id),
                ),
              if (profile.record.isActive)
                BlocProvider(
                  create: (_) => FileUploadBloc(
                    getIt<FilesRepository>(),
                    purpose: FilePurpose.studentPhoto,
                    institutionId: profile.record.institutionId,
                  ),
                ),
            ],
            child: _Details(profile: profile),
          ),
        },
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const new({required this.profile});

  final StudentProfile profile;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final record = profile.record;
    final muted = text.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant);
    final address = addressText(record.address, profile.places);
    final where = [
      ?profile.placeName,
      if (record.placement case final placement?) l10n.studentsRoll(placement.rollNumber),
    ].join(' · ');
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfilePhotoSection<StudentRecord>(
                name: record.fullName,
                editing: ProfilePhotoEditing(
                  picking: getIt<FilePicking>(),
                  errorText: (failure) => apiErrorText(l10n, failure, notFound: l10n.errorStudentNotFound),
                  onChanged: (context, record) =>
                      context.read<StudentProfileBloc>().add(StudentProfileRecordChanged(record)),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              // The head of the card, as Board H draws it: the name, who they are in the school, then the facts.
              Semantics(
                header: true,
                child: Text(record.fullName, style: text.headlineSmall, textAlign: TextAlign.center),
              ),
              if (record.admissionNo case final id?) ...[
                const SizedBox(height: AppSpacing.xxs),
                // One token: at a very large text size on a small phone it shrinks to the card rather than breaking.
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(l10n.studentsAdmissionId(id), style: muted?.merge(AppTextStyles.code)),
                ),
              ],
              if (where.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(where, style: muted, textAlign: TextAlign.center),
              ],
              if (!record.isActive || record.isBlocked) ...[
                const SizedBox(height: AppSpacing.xs),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xxs,
                  children: [
                    if (!record.isActive) StatusChip(label: l10n.studentProfileDeactivated),
                    if (record.isBlocked) StatusChip(label: l10n.studentsBlocked, tone: StatusTone.error),
                  ],
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              if (record.admissionDate case final day?)
                KeyValueRow(label: l10n.studentAdmissionDate, value: Formatters.schoolDate(day)),
              PersonalRows(
                gender: record.gender,
                dateOfBirth: record.dateOfBirth,
                bloodGroup: record.bloodGroup,
                nationality: record.nationality,
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        StudentAttendanceTile(studentId: record.id, name: record.fullName),
        const SizedBox(height: AppSpacing.xs),
        StudentResultsTile(studentId: record.id, name: record.fullName),
        const SizedBox(height: AppSpacing.xs),
        StudentFeesTile(studentId: record.id, name: record.fullName, institutionId: record.institutionId),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.personFormContact),
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (record.contactEmail case final email?) KeyValueRow(label: l10n.studentContactEmail, value: email),
              if (record.mobile case final mobile?) KeyValueRow(label: l10n.personMobile, value: mobile.display),
              if (record.alternateNumber case final number?)
                KeyValueRow(label: l10n.personAlternateNumber, value: number),
              if (address.isNotEmpty) KeyValueRow(label: l10n.personFormAddress, value: address),
              if (record.contactEmail == null &&
                  record.mobile == null &&
                  record.alternateNumber == null &&
                  address.isEmpty)
                Text(l10n.studentProfileNoContact, style: text.bodyMedium),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.studentFormGuardians),
        const SizedBox(height: AppSpacing.xs),
        for (final guardian in record.guardians) ...[
          _GuardianCard(guardian: guardian),
          const SizedBox(height: AppSpacing.xs),
        ],
        const SizedBox(height: AppSpacing.xs),
        // A deactivated student's access is not changed (STU-06 is 404).
        if (record.isActive) ...[const StudentAccessSection(), StudentManageSection(profile: profile)],
        StudentIdentitySection(record: record),
      ],
    );
  }
}

class _GuardianCard extends StatelessWidget {
  const new({required this.guardian});

  final Guardian guardian;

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
        ],
      ),
    );
  }
}
