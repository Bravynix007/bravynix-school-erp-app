import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_dropdown_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/field_error_text.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcement.dart';
import 'package:bravynix_school_erp/features/announcements/domain/announcements_repository.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/bloc/send_notification_bloc.dart';
import 'package:bravynix_school_erp/features/announcements/presentation/view/send_error_text.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/institutions/domain/institutions_repository.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// The longest title and text an announcement takes (API design 10.23).
const maxAnnouncementTitle = 100;
const maxAnnouncementBody = 1000;

/// Send Notification (PRD 7.17): Send To → Title → Description → Send. With a [target] it is the "Notify Diya" of a
/// student's or a teacher's profile, which has no "Send to" to choose.
class SendNotificationPage extends StatelessWidget {
  const new({this.target, super.key});

  final NotifyTarget? target;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SendNotificationBloc(
      getIt<AnnouncementsRepository>(),
      getIt<InstitutionsRepository>(),
      SectionOptionsSource(
        years: getIt<AcademicYearsRepository>(),
        classes: getIt<ClassesRepository>(),
        sections: getIt<SectionsRepository>(),
      ),
      target: target,
    )..add(const SendNotificationStarted()),
    child: SendNotificationView(target: target),
  );
}

class SendNotificationView extends StatefulWidget {
  const new({this.target, super.key});

  final NotifyTarget? target;

  static String audienceLabel(AppLocalizations l10n, AudienceType type) => switch (type) {
    AudienceType.all => l10n.sendAudienceAll,
    AudienceType.teachers => l10n.sendAudienceTeachers,
    AudienceType.students => l10n.sendAudienceStudents,
    AudienceType.section => l10n.sendAudienceSection,
    AudienceType.student || AudienceType.staffMember => '',
  };

  @override
  State<SendNotificationView> createState() => _SendNotificationViewState();
}

/// The value of the Institution choice that means every Institution of the Society.
const _everyInstitution = '';

class _SendNotificationViewState extends State<SendNotificationView> {
  final _title = TextEditingController();
  final _body = TextEditingController();
  AudienceType? _audience;
  String? _institutionId;
  String? _sectionId;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  /// The audience in force: the one chosen, else the first offered.
  AudienceType? _audienceOf(SendOptions options) {
    final chosen = _audience;
    return chosen != null && options.audiences.contains(chosen) ? chosen : options.audiences.firstOrNull;
  }

  /// Whether the sender names the Institution: for the first three audiences, when there is more than one to name (an
  /// Owner may also name all of them).
  bool _asksInstitution(SendOptions options, AudienceType audience) =>
      audience != AudienceType.section && options.institutions.length > 1;

  /// The Institution to send to: the one chosen, the only one there is, or none (every Institution of an Owner's, or a
  /// teacher's own, which the server works out).
  String? _institutionOf(SendOptions options, AudienceType audience) {
    if (audience == AudienceType.section) return null;
    if (!_asksInstitution(options, audience)) return options.institutions.firstOrNull?.id;
    final chosen = _institutionId ?? (options.allInstitutions ? _everyInstitution : options.institutions.first.id);
    return chosen == _everyInstitution ? null : chosen;
  }

  void _submit(SendOptions options) {
    final target = widget.target;
    final audience = target?.audience ?? _audienceOf(options);
    if (audience == null) return;
    context.read<SendNotificationBloc>().add(
      SendNotificationSubmitted(
        AnnouncementDraft(
          audience: audience,
          institutionId: target == null ? _institutionOf(options, audience) : null,
          sectionId: audience == AudienceType.section ? _sectionId : null,
          studentId: audience == AudienceType.student ? target?.id : null,
          staffMemberId: audience == AudienceType.staffMember ? target?.id : null,
          title: _title.text,
          body: _body.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final target = widget.target;
    return BlocConsumer<SendNotificationBloc, SendNotificationState>(
      listenWhen: (previous, current) => current is SendNotificationSent,
      listener: (context, state) {
        if (state is! SendNotificationSent) return;
        AppSnackbar.show(
          context,
          message: l10n.sendSent(state.sent.recipientCount),
          kind: AppSnackbarKind.success,
        );
        context.pop();
      },
      builder: (context, state) {
        final editing = state is SendNotificationEditing ? state : null;
        final options = editing?.options;
        final canSend = options != null && (target != null || options.audiences.isNotEmpty);
        return Scaffold(
          body: Column(
            children: [
              AppTopBar(
                title: target == null ? l10n.sendNotificationTitle : l10n.sendNotifyTitle(target.name),
                onBack: () => context.pop(),
                backTooltip: l10n.back,
              ),
              Expanded(
                child: switch (state) {
                  SendNotificationLoading() || SendNotificationSent() => SkeletonCards(
                    semanticLabel: l10n.loading,
                    heights: const [64, 64, 64],
                  ),
                  SendNotificationLoadFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                    key: const Key('send.forbidden'),
                    title: sendErrorText(l10n, failure),
                  ),
                  SendNotificationLoadFailed(:final failure) => StatePanel.error(
                    key: const Key('send.failed'),
                    title: sendErrorText(l10n, failure),
                    actionLabel: l10n.retry,
                    onAction: () => context.read<SendNotificationBloc>().add(const SendNotificationStarted()),
                  ),
                  SendNotificationEditing(:final options) when target == null && options.audiences.isEmpty =>
                    StatePanel.empty(key: const Key('send.noAudiences'), title: l10n.sendNoAudiences),
                  SendNotificationEditing(:final options, :final failure) => _form(context, l10n, options, failure),
                },
              ),
            ],
          ),
          bottomNavigationBar: !canSend
              ? null
              : StickyBottomActions(
                  primaryLabel: l10n.sendAction,
                  primaryLoading: editing!.sending,
                  onPrimary: editing.sending ? null : () => _submit(options),
                  secondaryLabel: l10n.cancel,
                  onSecondary: () => context.pop(),
                ),
        );
      },
    );
  }

  Widget _form(BuildContext context, AppLocalizations l10n, SendOptions options, ApiFailure? failure) {
    final target = widget.target;
    final audience = target?.audience ?? _audienceOf(options);
    String? error(String field) => failure == null ? null : failureFieldText(l10n, failure, field);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        // A refusal that names none of the fields (an audience not allowed, a person gone) is said above them.
        if (failure != null && !failure.namesOnly(const {'title', 'body', 'targetSectionId', 'institutionId'})) ...[
          InlineMessage.error(sendErrorText(l10n, failure), key: const Key('send.error')),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (target != null)
          KeyValueRow(label: l10n.sendToPerson, value: target.name)
        else if (audience != null) ...[
          AppDropdownField<AudienceType>(
            key: const Key('send.audience'),
            label: l10n.sendTo,
            hint: l10n.sendToHint,
            required: true,
            requiredLabel: l10n.fieldRequired,
            value: audience,
            items: [
              for (final type in options.audiences)
                DropdownMenuItem(value: type, child: Text(SendNotificationView.audienceLabel(l10n, type))),
            ],
            onChanged: (type) => setState(() => _audience = type),
          ),
          if (_asksInstitution(options, audience)) ...[
            const SizedBox(height: AppSpacing.sm),
            AppDropdownField<String>(
              key: const Key('send.institution'),
              label: l10n.sendInstitution,
              required: true,
              requiredLabel: l10n.fieldRequired,
              value: _institutionId ?? (options.allInstitutions ? _everyInstitution : options.institutions.first.id),
              error: error('institutionId'),
              items: [
                if (options.allInstitutions)
                  DropdownMenuItem(value: _everyInstitution, child: Text(l10n.sendAllInstitutions)),
                for (final institution in options.institutions)
                  DropdownMenuItem(value: institution.id, child: Text(institution.name)),
              ],
              onChanged: (id) => setState(() => _institutionId = id),
            ),
          ],
          if (audience == AudienceType.section) ...[
            const SizedBox(height: AppSpacing.sm),
            if (options.sections.isEmpty)
              InlineMessage.info(l10n.sendNoSections, key: const Key('send.noSections'))
            else
              AppDropdownField<String>(
                key: const Key('send.section'),
                label: l10n.sendSection,
                hint: l10n.sendSectionHint,
                required: true,
                requiredLabel: l10n.fieldRequired,
                value: _sectionId,
                error: error('targetSectionId'),
                items: [
                  for (final section in options.sections)
                    DropdownMenuItem(value: section.id, child: Text(section.name)),
                ],
                onChanged: (id) => setState(() => _sectionId = id),
              ),
          ],
        ],
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('send.title'),
          label: l10n.sendFieldTitle,
          controller: _title,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('title'),
          inputFormatters: [LengthLimitingTextInputFormatter(maxAnnouncementTitle)],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('send.body'),
          label: l10n.sendFieldBody,
          controller: _body,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: error('body'),
          maxLines: 6,
          keyboardType: TextInputType.multiline,
          inputFormatters: [LengthLimitingTextInputFormatter(maxAnnouncementBody)],
        ),
      ],
    );
  }
}
