import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_error_text.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_form_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_links.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_text.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/people/presentation/view/person_names.dart';
import 'package:bravynix_school_erp/features/students/presentation/view/student_form_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// One admission enquiry (ADM-03): what it holds, with Call and WhatsApp, Record follow-up, and for an Owner or an
/// Institution Admin Edit and, once it is Admitted, Convert to student. A teacher reaches it from the notice of a
/// follow-up that is due and may record a follow-up on the enquiries given to them (D8).
class EnquiryPage extends StatelessWidget {
  const new({required this.id, super.key});

  final String id;

  @override
  Widget build(BuildContext context) {
    final session = context.watch<SessionBloc>().state;
    final role = session is SessionAuthenticated ? session.session.activeContext?.role : null;
    return BlocProvider(
      create: (_) => EnquiryBloc(getIt<AdmissionsRepository>(), id)..add(const EnquiryStarted()),
      child: EnquiryView(
        canManage: role == RoleCode.societyOwner || role == RoleCode.institutionAdmin,
        opening: getIt<FileOpening>(),
      ),
    );
  }
}

class EnquiryView extends StatelessWidget {
  const new({required this.canManage, required this.opening, super.key});

  /// An Owner or an Institution Admin: may change the enquiry and convert it.
  final bool canManage;

  /// Hands the call and the message to the phone.
  final FileOpening opening;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<EnquiryBloc>();
    return BlocListener<EnquiryBloc, EnquiryState>(
      listenWhen: (previous, current) => current is EnquiryShown && current.prefill != null,
      listener: (context, state) async {
        if (state is! EnquiryShown || state.prefill == null) return;
        bloc.add(const EnquiryPrefillTaken());
        final converted = await context.push<bool>(
          AppRoutes.studentForm,
          extra: StudentFormArgs.convert(state.enquiry.institutionId, state.prefill!),
        );
        if ((converted ?? false) && !bloc.isClosed) bloc.add(const EnquiryStarted());
      },
      child: Scaffold(
        body: Column(
          children: [
            AppTopBar(title: l10n.enquiryDetailTitle, onBack: () => context.pop(), backTooltip: l10n.back),
            Expanded(
              child: BlocBuilder<EnquiryBloc, EnquiryState>(
                builder: (context, state) => switch (state) {
                  EnquiryLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [120, 200]),
                  EnquiryFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                    key: const Key('enquiry.forbidden'),
                    title: enquiryErrorText(l10n, failure),
                  ),
                  EnquiryFailed(:final failure) when failure.code == 'NOT_FOUND' => StatePanel.empty(
                    key: const Key('enquiry.notFound'),
                    title: enquiryErrorText(l10n, failure),
                  ),
                  EnquiryFailed(:final failure) => StatePanel.error(
                    key: const Key('enquiry.failed'),
                    title: enquiryErrorText(l10n, failure),
                    actionLabel: l10n.retry,
                    onAction: () => bloc.add(const EnquiryStarted()),
                  ),
                  EnquiryShown() => _Body(state: state, canManage: canManage, opening: opening),
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const new({required this.state, required this.canManage, required this.opening});

  final EnquiryShown state;
  final bool canManage;
  final FileOpening opening;

  Future<void> _open(BuildContext context, Uri url) async {
    final l10n = AppLocalizations.of(context);
    final number = state.enquiry.phone.display;
    if (!await opening.open(url) && context.mounted) {
      AppSnackbar.show(context, message: l10n.admissionsCannotOpen(number));
    }
  }

  /// Opens the follow-up form, then reads the enquiry again when one was recorded.
  Future<void> _followUp(BuildContext context) async {
    final bloc = context.read<EnquiryBloc>();
    final recorded = await context.push<bool>(AppRoutes.enquiryFollowUp, extra: state.enquiry);
    if ((recorded ?? false) && !bloc.isClosed) bloc.add(const EnquiryStarted());
  }

  Future<void> _edit(BuildContext context) async {
    final bloc = context.read<EnquiryBloc>();
    final enquiry = state.enquiry;
    final saved = await context.push<bool>(
      AppRoutes.enquiryForm,
      extra: EnquiryFormArgs(institutionId: enquiry.institutionId, enquiry: enquiry),
    );
    if ((saved ?? false) && !bloc.isClosed) bloc.add(const EnquiryStarted());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final enquiry = state.enquiry;
    final bloc = context.read<EnquiryBloc>();
    final converted = enquiry.convertedStudentId != null;
    final working = state.converting;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        if (state.failure case final failure?) ...[
          InlineMessage.error(
            enquiryErrorText(l10n, failure),
            key: const Key('enquiry.error'),
            actionLabel: failure.outdatesCopy || failure.code == 'ENQUIRY_ALREADY_CONVERTED' ? l10n.retry : null,
            onAction: () => bloc.add(const EnquiryStarted()),
            actionKey: const Key('enquiry.reload'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(enquiry.fullName, key: const Key('enquiry.name'), style: text.titleMedium),
              const SizedBox(height: AppSpacing.xxs),
              Text(l10n.admissionsClassAndNumber(enquiry.className, enquiry.enquiryNo), style: text.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(label: EnquiryText.status(l10n, enquiry.status), tone: EnquiryText.tone(enquiry.status)),
                  if (enquiry.followUpDate case final day?)
                    Text(l10n.admissionsFollowUpOn(Formatters.schoolDate(day)), style: text.bodySmall),
                ],
              ),
              LayoutBuilder(
                // The room a label has, so a long word is drawn smaller at the largest text sizes, not broken.
                builder: (context, constraints) {
                  final room = constraints.maxWidth - 2 * AppSpacing.md - 20 - AppSpacing.xs;
                  return Wrap(
                    children: [
                      AppButton(
                        key: const Key('enquiry.call'),
                        label: l10n.admissionsCall,
                        icon: Icons.call_outlined,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.medium,
                        labelRoom: room,
                        onPressed: () => unawaited(_open(context, EnquiryLinks.call(enquiry.phone))),
                      ),
                      AppButton(
                        key: const Key('enquiry.whatsapp'),
                        label: l10n.admissionsWhatsApp,
                        icon: Icons.chat_outlined,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.medium,
                        labelRoom: room,
                        onPressed: () => unawaited(_open(context, EnquiryLinks.whatsApp(enquiry.phone))),
                      ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.enquirySectionQuick),
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _rows([
              (l10n.enquiryDetailPhone, enquiry.phone.display),
              (l10n.enquiryFieldEmail, enquiry.email),
              (l10n.enquiryDetailAlternate, enquiry.alternateContact),
              (l10n.personGender, enquiry.gender == null ? null : genderName(l10n, enquiry.gender!)),
              (
                l10n.personDateOfBirth,
                enquiry.dateOfBirth == null ? null : Formatters.schoolDate(enquiry.dateOfBirth!),
              ),
              (l10n.enquiryFieldAddress, enquiry.address),
              (l10n.enquiryFieldPreviousSchool, enquiry.previousSchool),
            ], text),
          ),
        ),
        if (_hasParents(enquiry)) ...[
          const SizedBox(height: AppSpacing.md),
          SectionHeader(title: l10n.enquirySectionParents),
          const SizedBox(height: AppSpacing.xs),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: _rows([
                (l10n.enquiryFieldFatherName, enquiry.fatherName),
                (l10n.enquiryFieldFatherPhone, enquiry.fatherPhone),
                (l10n.enquiryFieldFatherOccupation, enquiry.fatherOccupation),
                (l10n.enquiryFieldMotherName, enquiry.motherName),
                (l10n.enquiryFieldMotherPhone, enquiry.motherPhone),
                (l10n.enquiryFieldMotherOccupation, enquiry.motherOccupation),
              ], text),
            ),
          ),
        ],
        const SizedBox(height: AppSpacing.md),
        SectionHeader(title: l10n.enquirySectionFollowUp),
        const SizedBox(height: AppSpacing.xs),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _rows([
              (l10n.enquiryFieldSource, enquiry.source == null ? null : EnquiryText.source(l10n, enquiry.source!)),
              (l10n.enquiryFieldSourceDetail, enquiry.sourceDetail),
              (
                l10n.enquiryFieldFollowUpDate,
                enquiry.followUpDate == null ? null : Formatters.schoolDate(enquiry.followUpDate!),
              ),
              (l10n.enquiryFieldAssignedTo, enquiry.assignedStaff?.name),
              (l10n.enquiryFieldRemarks, enquiry.remarks),
            ], text),
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        if (converted)
          InlineMessage.info(l10n.enquiryConvertedNote, key: const Key('enquiry.converted'))
        else ...[
          AppButton(
            key: const Key('enquiry.followUp'),
            label: l10n.enquiryFollowUpAction,
            icon: Icons.event_repeat_outlined,
            onPressed: working ? null : () => unawaited(_followUp(context)),
          ),
          if (canManage && enquiry.canConvert) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const Key('enquiry.convert'),
              label: l10n.enquiryConvert,
              icon: Icons.school_outlined,
              variant: AppButtonVariant.secondary,
              loading: working,
              onPressed: working ? null : () => bloc.add(const EnquiryConvertRequested()),
            ),
          ],
          if (canManage) ...[
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const Key('enquiry.edit'),
              label: l10n.admissionsEdit,
              icon: Icons.edit_outlined,
              variant: AppButtonVariant.text,
              onPressed: working ? null : () => unawaited(_edit(context)),
            ),
          ],
        ],
      ],
    );
  }

  static bool _hasParents(Enquiry enquiry) => [
    enquiry.fatherName,
    enquiry.fatherPhone,
    enquiry.fatherOccupation,
    enquiry.motherName,
    enquiry.motherPhone,
    enquiry.motherOccupation,
  ].any((value) => value != null);

  /// A label and its value for each of [rows] that has one, a line apart.
  static List<Widget> _rows(List<(String, String?)> rows, TextTheme text) => [
    for (final (label, value) in rows)
      if (value != null && value.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: text.labelMedium),
              Text(value, style: text.bodyMedium),
            ],
          ),
        ),
  ];
}
