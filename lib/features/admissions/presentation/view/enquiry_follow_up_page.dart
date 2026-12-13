import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/optional_date_field.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/stale_copy_guard.dart';
import 'package:bravynix_school_erp/core/widgets/sticky_bottom_actions.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/follow_up_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_error_text.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Opened on an enquiry: Record follow-up (ADM-05). Closes with `true` once saved, so the enquiry is read again.
class EnquiryFollowUpPage extends StatelessWidget {
  const new({required this.enquiry, this.clock = DateTime.now, super.key});

  final Enquiry enquiry;

  /// What "today" is, for the dates the form allows.
  final DateTime Function() clock;

  @override
  Widget build(BuildContext context) {
    final today = Formatters.schoolDay(clock());
    return BlocProvider(
      create: (_) => FollowUpBloc(getIt<AdmissionsRepository>(), enquiry, today: today),
      child: EnquiryFollowUpView(enquiry: enquiry, today: Formatters.parseDay(today)!),
    );
  }
}

class EnquiryFollowUpView extends StatefulWidget {
  const new({required this.enquiry, required this.today, super.key});

  final Enquiry enquiry;

  /// The school day: the next follow-up is today or later.
  final DateTime today;

  @override
  State<EnquiryFollowUpView> createState() => _EnquiryFollowUpViewState();
}

class _EnquiryFollowUpViewState extends State<EnquiryFollowUpView> {
  late final _remarks = TextEditingController(text: widget.enquiry.remarks);

  /// The fields a refusal can name; any other refusal is said above the form.
  static const _fields = {'enquiryStatus', 'followUpDate', 'remarks'};

  @override
  void dispose() {
    _remarks.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<FollowUpBloc>();
    return BlocConsumer<FollowUpBloc, FollowUpState>(
      listenWhen: (previous, current) => current is FollowUpSaved,
      listener: (context, state) {
        if (state is FollowUpSaved) {
          AppSnackbar.show(
            context,
            message: l10n.enquiryFollowUpSaved(state.enquiry.fullName),
            kind: AppSnackbarKind.success,
          );
          context.pop(true);
        }
      },
      builder: (context, state) {
        final editing = state is FollowUpEditing ? state : null;
        final failure = editing?.failure;
        String? error(String field) => failure == null ? null : enquiryFieldError(l10n, failure, field);
        final today = widget.today;
        return StaleCopyGuard(
          stale: failure?.outdatesCopy ?? false,
          child: Scaffold(
            body: Column(
              children: [
                AppTopBar(
                  title: l10n.enquiryFollowUpTitle,
                  onBack: () => Navigator.maybePop(context),
                  backTooltip: l10n.back,
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.all(AppSpacing.screenMargin),
                    children: [
                      Text(widget.enquiry.fullName, style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: AppSpacing.sm),
                      // A refused field is shown under it; any other refusal (a stale enquiry, one that became a
                      // student) is said above.
                      if (failure != null && !failure.namesOnly(_fields)) ...[
                        InlineMessage.error(
                          enquiryErrorText(l10n, failure),
                          key: const Key('enquiryFollowUp.error'),
                          actionLabel: failure.outdatesCopy || failure.code == 'ENQUIRY_ALREADY_CONVERTED'
                              ? l10n.backToList
                              : null,
                          onAction: () => context.pop(true),
                          actionKey: const Key('enquiryFollowUp.back'),
                        ),
                        const SizedBox(height: AppSpacing.sm),
                      ],
                      SectionHeader(title: l10n.enquiryFollowUpStatus),
                      const SizedBox(height: AppSpacing.xs),
                      IgnorePointer(
                        ignoring: editing?.saving ?? false,
                        child: ChoiceChipGroup<EnquiryStatus>(
                          key: const Key('enquiryFollowUp.status'),
                          options: EnquiryStatus.values,
                          labelOf: (status) => EnquiryText.status(l10n, status),
                          selected: editing?.status,
                          onSelected: (status) => bloc.add(FollowUpStatusChosen(status)),
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (editing?.asksForDate ?? true)
                              OptionalDateField(
                                key: const Key('enquiryFollowUp.date'),
                                label: l10n.enquiryFieldFollowUpDate,
                                day: editing?.followUpDate,
                                hint: l10n.chooseDate,
                                clearLabel: l10n.clearDate(l10n.enquiryFieldFollowUpDate),
                                firstDay: today,
                                lastDay: DateTime(today.year + 2, today.month, today.day),
                                error: error('followUpDate'),
                                onChanged: (day) => bloc.add(FollowUpDateChosen(day)),
                              )
                            else
                              Text(
                                l10n.enquiryFollowUpNoDate,
                                key: const Key('enquiryFollowUp.noDate'),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            const SizedBox(height: AppSpacing.sm),
                            AppTextField(
                              key: const Key('enquiryFollowUp.remarks'),
                              label: l10n.enquiryFieldRemarks,
                              controller: _remarks,
                              maxLines: 4,
                              error: error('remarks'),
                              inputFormatters: [LengthLimitingTextInputFormatter(maxFollowUpRemarks)],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottomNavigationBar: editing == null
                ? null
                : StickyBottomActions(
                    primaryLabel: l10n.enquiryFollowUpSave,
                    primaryLoading: editing.saving,
                    onPrimary: editing.saving ? null : () => bloc.add(FollowUpSubmitted(_remarks.text)),
                    secondaryLabel: l10n.cancel,
                    onSecondary: () => Navigator.maybePop(context),
                  ),
          ),
        );
      },
    );
  }
}
