import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/bloc/paged_list_bloc.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/paged_list_view.dart';
import 'package:bravynix_school_erp/core/widgets/ring_ink_well.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_access.dart';
import 'package:bravynix_school_erp/features/admissions/domain/admissions_repository.dart';
import 'package:bravynix_school_erp/features/admissions/domain/enquiry.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiries_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/bloc/enquiry_filters_bloc.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_error_text.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_form_page.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_links.dart';
import 'package:bravynix_school_erp/features/admissions/presentation/view/enquiry_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Admission Follow Up → "Manage Admissions" (PRD 7.13): the enquiries of the chosen Institution (ADM-01), by year and
/// status, with Call, WhatsApp, Edit and Delete on each and Add enquiry above. Owners and Institution Admins manage them;
/// a teacher is shown the enquiries given to them (ADM-01) to call, follow up and open, and changes none (PRD 6.2, D8).
class EnquiriesPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = context.watch<SessionBloc>().state;
    final role = session is SessionAuthenticated ? session.session.activeContext?.role : null;
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.admissionsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              builder: (context, institution) => MultiBlocProvider(
                providers: [
                  BlocProvider(
                    create: (_) =>
                        EnquiriesBloc(getIt<AdmissionsRepository>(), institution.id)..add(const PagedListRequested()),
                  ),
                  BlocProvider(
                    create: (_) =>
                        EnquiryFiltersBloc(getIt<AcademicYearsRepository>(), institution.id)
                          ..add(const EnquiryFiltersStarted()),
                  ),
                ],
                child: EnquiriesView(
                  institutionName: institution.name,
                  opening: getIt<FileOpening>(),
                  canManage: canManageAdmissions(role),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the form that adds an enquiry to this Institution, or changes [enquiry]; one saved moves the list, so it is read
/// again when the form closes with true.
Future<void> _openForm(BuildContext context, {Enquiry? enquiry}) async {
  final bloc = context.read<EnquiriesBloc>();
  final saved = await context.push<bool>(
    AppRoutes.enquiryForm,
    extra: EnquiryFormArgs(institutionId: bloc.institutionId, enquiry: enquiry),
  );
  if ((saved ?? false) && !bloc.isClosed) bloc.add(const PagedListRequested());
}

/// The enquiries of one Institution: a search box, the status groups and the year, and the pages read so far.
class EnquiriesView extends StatelessWidget {
  const new({required this.institutionName, required this.opening, required this.canManage, super.key});

  /// Named in the WhatsApp message.
  final String institutionName;

  /// An Owner or an Admin adds, edits and deletes enquiries; a teacher only reads the ones given to them.
  final bool canManage;

  /// Hands the call and the message to the phone.
  final FileOpening opening;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<EnquiriesBloc>();
    return BlocListener<EnquiryFiltersBloc, EnquiryFiltersState>(
      listenWhen: (previous, current) =>
          current is EnquiryFiltersReady && (previous is! EnquiryFiltersReady || previous.filter != current.filter),
      listener: (context, state) {
        if (state is EnquiryFiltersReady) bloc.add(EnquiriesFiltered(state.filter));
      },
      child: PagedListView<Enquiry>(
        bloc: bloc,
        keyPrefix: 'admissions',
        searchHint: l10n.admissionsSearchHint,
        searchClearTooltip: l10n.admissionsSearchClear,
        loadMoreLabel: l10n.admissionsLoadMore,
        errorText: (failure) => enquiryErrorText(l10n, failure),
        onRetry: () {
          bloc.add(const PagedListRequested());
          // The filters read the years with the list, so they try again with it when they failed; a chosen one stays.
          final filters = context.read<EnquiryFiltersBloc>();
          if (filters.state is EnquiryFiltersFailed) filters.add(const EnquiryFiltersStarted());
        },
        belowSearch: (context, {required idle}) => _Filters(enabled: idle),
        empty: (context, query) => _Empty(query: query, canManage: canManage),
        leading: (context, {required idle}) => [
          if (canManage) ...[
            LayoutBuilder(
              // The room the label has, so a long word is drawn smaller at the largest text sizes, not broken.
              builder: (context, constraints) => AppButton(
                key: const Key('admissions.add'),
                label: l10n.admissionsAdd,
                icon: Icons.add,
                variant: AppButtonVariant.secondary,
                labelRoom: constraints.maxWidth - 2 * AppSpacing.md - 20 - AppSpacing.xs,
                onPressed: idle ? () => unawaited(_openForm(context)) : null,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
        ],
        grouped: true,
        idOf: (enquiry) => enquiry.id,
        itemBuilder: (context, enquiry, {required busy, required locked}) => _EnquiryRow(
          enquiry: enquiry,
          institutionName: institutionName,
          opening: opening,
          canManage: canManage,
          busy: busy,
          locked: locked,
        ),
        changedMessage: (enquiry) => l10n.admissionsDeleted(enquiry.fullName),
      ),
    );
  }
}

/// What an empty list says: nothing at all yet, nothing for the search, or nothing for the filters.
class _Empty extends StatelessWidget {
  const new({required this.query, required this.canManage});

  final String query;
  final bool canManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filtered = switch (context.watch<EnquiryFiltersBloc>().state) {
      EnquiryFiltersReady(:final filter) => !filter.isEmpty,
      _ => false,
    };
    if (query.isNotEmpty) {
      return StatePanel.empty(
        key: const Key('admissions.noMatch'),
        title: l10n.admissionsNoMatchTitle(query),
        message: l10n.admissionsNoMatchMessage,
      );
    }
    if (filtered) {
      return StatePanel.empty(
        key: const Key('admissions.noFilterMatch'),
        title: l10n.admissionsNoFilterMatchTitle,
        message: l10n.admissionsNoFilterMatchMessage,
      );
    }
    return StatePanel.empty(
      key: const Key('admissions.empty'),
      title: l10n.admissionsEmptyTitle,
      message: canManage ? l10n.admissionsEmptyMessage : l10n.admissionsEmptyTeacherMessage,
      actionLabel: canManage ? l10n.admissionsAdd : null,
      onAction: canManage ? () => unawaited(_openForm(context)) : null,
    );
  }
}

/// The status groups as chips, and the year as a pill that opens its choices. They wait for the years and while a
/// deletion goes.
class _Filters extends StatelessWidget {
  const new({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<EnquiryFiltersBloc>();
    return BlocBuilder<EnquiryFiltersBloc, EnquiryFiltersState>(
      builder: (context, state) {
        if (state is! EnquiryFiltersReady) return const SizedBox.shrink();
        final filter = state.filter;
        final years = [for (final year in state.years) (id: year.id, name: year.name)];
        Future<void> pickYear() async {
          final chosen = await showChoiceSheet(
            context,
            title: l10n.admissionsFilterYear,
            options: years,
            selected: filter.academicYearId,
            keyPrefix: 'admissions.year',
            anyLabel: l10n.admissionsFilterAnyYear,
          );
          if (chosen != null) bloc.add(EnquiryFiltersYearChosen(chosen.id));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // The chips wait while a deletion goes, so its outcome is not lost to a new list.
            IgnorePointer(
              ignoring: !enabled,
              child: ChoiceChipGroup<EnquiryGroup>(
                key: const Key('admissions.groups'),
                options: EnquiryGroup.values,
                labelOf: (group) => EnquiryText.group(l10n, group),
                selected: filter.group,
                onSelected: (group) => bloc.add(EnquiryFiltersGroupChosen(group)),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppFilterBar(
              clearLabel: l10n.studentsFiltersClear,
              pillHint: l10n.admissionsFiltersHint,
              onClear: enabled && filter.academicYearId != null
                  ? () => bloc.add(const EnquiryFiltersYearChosen(null))
                  : null,
              filters: [
                AppFilter(
                  label: l10n.admissionsFilterYear,
                  value: years.where((year) => year.id == filter.academicYearId).map((year) => year.name).firstOrNull,
                  onTap: () {
                    if (enabled) unawaited(pickYear());
                  },
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _EnquiryRow extends StatelessWidget {
  const new({
    required this.enquiry,
    required this.institutionName,
    required this.opening,
    required this.canManage,
    required this.busy,
    required this.locked,
  });

  final Enquiry enquiry;
  final String institutionName;
  final FileOpening opening;
  final bool canManage;

  /// A change to this enquiry is on its way.
  final bool busy;

  /// A change to any enquiry is on its way, so no card starts another.
  final bool locked;

  /// Hands [url] to the phone; says the number when the phone has nothing that opens it.
  Future<void> _open(BuildContext context, Uri url) async {
    final l10n = AppLocalizations.of(context);
    final number = enquiry.phone.display;
    if (!await opening.open(url) && context.mounted) {
      AppSnackbar.show(context, message: l10n.admissionsCannotOpen(number));
    }
  }

  /// Opens the enquiry; whatever was recorded on it moves the list, so it is read again when the enquiry closes.
  Future<void> _openDetail(BuildContext context) async {
    final bloc = context.read<EnquiriesBloc>();
    await context.push<void>(AppRoutes.enquiry(enquiry.id));
    if (!bloc.isClosed) bloc.add(const PagedListRequested());
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<EnquiriesBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.admissionsDeleteTitle,
      message: l10n.admissionsDeleteMessage(enquiry.fullName),
      confirmLabel: l10n.admissionsDeleteConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (confirmed ?? false) bloc.add(EnquiryRemoved(enquiry));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final phone = enquiry.phone;
    final message = l10n.admissionsWhatsAppMessage(institutionName, enquiry.fullName, enquiry.className);
    return KeyedSubtree(
      key: ValueKey('admissions.${enquiry.id}'),
      child: Semantics(
        button: true,
        child: RingInkWell(
          onTap: locked ? null : () => unawaited(_openDetail(context)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(enquiry.fullName, style: text.titleSmall),
              const SizedBox(height: AppSpacing.xxs),
              Text(l10n.admissionsClassAndNumber(enquiry.className, enquiry.enquiryNo), style: text.bodySmall),
              const SizedBox(height: AppSpacing.xs),
              Wrap(
                spacing: AppSpacing.xs,
                runSpacing: AppSpacing.xxs,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  StatusChip(label: EnquiryText.status(l10n, enquiry.status), tone: EnquiryText.tone(enquiry.status)),
                  if (enquiry.nextFollowUp case final day?)
                    Text(l10n.admissionsFollowUpOn(Formatters.schoolDate(day)), style: text.bodySmall),
                  if (enquiry.assignedStaff case final staff?)
                    Text(l10n.admissionsAssignedTo(staff.name), style: text.bodySmall),
                ],
              ),
              LayoutBuilder(
                // The room a label has, so a long word is drawn smaller at the largest text sizes, not broken.
                builder: (context, constraints) {
                  final withIcon = constraints.maxWidth - 2 * AppSpacing.md - 20 - AppSpacing.xs;
                  final plain = constraints.maxWidth - 2 * AppSpacing.md;
                  return Wrap(
                    alignment: WrapAlignment.end,
                    children: [
                      AppButton(
                        key: ValueKey('admissions.call.${enquiry.id}'),
                        label: l10n.admissionsCall,
                        icon: Icons.call_outlined,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.medium,
                        labelRoom: withIcon,
                        onPressed: locked
                            ? null
                            : () => unawaited(
                                _open(context, EnquiryLinks.call(phone)),
                              ),
                      ),
                      AppButton(
                        key: ValueKey('admissions.whatsapp.${enquiry.id}'),
                        label: l10n.admissionsWhatsApp,
                        icon: Icons.chat_outlined,
                        variant: AppButtonVariant.text,
                        size: AppButtonSize.medium,
                        labelRoom: withIcon,
                        onPressed: locked
                            ? null
                            : () => unawaited(
                                _open(context, EnquiryLinks.whatsApp(phone, text: message)),
                              ),
                      ),
                      if (canManage && enquiry.convertedStudentId == null) ...[
                        AppButton(
                          key: ValueKey('admissions.edit.${enquiry.id}'),
                          label: l10n.admissionsEdit,
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.medium,
                          labelRoom: plain,
                          onPressed: locked ? null : () => unawaited(_openForm(context, enquiry: enquiry)),
                        ),
                        AppButton(
                          key: ValueKey('admissions.delete.${enquiry.id}'),
                          label: l10n.admissionsDelete,
                          variant: AppButtonVariant.text,
                          size: AppButtonSize.medium,
                          labelRoom: plain,
                          loading: busy,
                          onPressed: locked ? null : () => unawaited(_confirmDelete(context)),
                        ),
                      ],
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
