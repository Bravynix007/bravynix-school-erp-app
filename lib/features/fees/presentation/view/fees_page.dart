import 'dart:async';
import 'dart:math' as math;

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/amount_text.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_fab.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/fee_totals_tiles.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/core/widgets/person_list_tile.dart';
import 'package:bravynix_school_erp/core/widgets/row_card.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/academic_years/domain/academic_years_repository.dart';
import 'package:bravynix_school_erp/features/classes/domain/classes_repository.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fees_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_error_text.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_payment_chip.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_structure_form_page.dart';
import 'package:bravynix_school_erp/features/institutions/presentation/view/institution_scope.dart';
import 'package:bravynix_school_erp/features/sections/domain/section_options.dart';
import 'package:bravynix_school_erp/features/sections/domain/sections_repository.dart';
import 'package:bravynix_school_erp/features/students/domain/student.dart';
import 'package:bravynix_school_erp/features/students/presentation/bloc/student_filters_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// School setup → Manage Fees (PRD 8.1): the fees structure of a class or section, the tiles over its students, and what
/// each student has paid. Owners and Institution Admins reach School setup and both manage fees.
class FeesPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // A Material and not a Scaffold: the list below has its own, so that a snackbar is lifted above its floating button,
    // and the scope's panels still need a Material for their text style.
    return Material(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        children: [
          AppTopBar(title: l10n.feesTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: InstitutionScope(
              builder: (context, institution) => RepositoryProvider(
                // The filters read the options once for the page; the form is its own route and reads its own.
                create: (_) => SectionOptionsSource(
                  years: getIt<AcademicYearsRepository>(),
                  classes: getIt<ClassesRepository>(),
                  sections: getIt<SectionsRepository>(),
                ),
                child: MultiBlocProvider(
                  providers: [
                    BlocProvider(create: (_) => FeesBloc(getIt<FeesRepository>(), institution.id)),
                    BlocProvider(
                      create: (context) =>
                          StudentFiltersBloc(context.read<SectionOptionsSource>(), institution.id)
                            ..add(const StudentFiltersStarted()),
                    ),
                  ],
                  child: const FeesView(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Opens the Add form, or the Edit form of [structure]; a saved structure changes the tiles, so they are read again when
/// the form closes with true.
Future<void> _openForm(BuildContext context, {FeeStructure? structure}) async {
  final bloc = context.read<FeesBloc>();
  final filter = switch (context.read<StudentFiltersBloc>().state) {
    StudentFiltersReady(:final filter) => filter,
    _ => const StudentFilter(),
  };
  final saved = await context.push<bool>(
    AppRoutes.feeForm,
    extra: FeeFormArgs(institutionId: bloc.institutionId, filter: filter, structure: structure),
  );
  if ((saved ?? false) && !bloc.isClosed) bloc.add(const FeesRefreshed());
}

/// The filters, the Fees Breakdown card, the tiles and the students of the chosen class or section.
class FeesView extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<FeesBloc>();
    return MultiBlocListener(
      listeners: [
        BlocListener<StudentFiltersBloc, StudentFiltersState>(
          listenWhen: (previous, current) =>
              current is StudentFiltersReady && (previous is! StudentFiltersReady || previous.filter != current.filter),
          listener: (context, state) {
            if (state is StudentFiltersReady) bloc.add(FeesFiltered(state.filter));
          },
        ),
        BlocListener<FeesBloc, FeesState>(
          listenWhen: (previous, current) => current is FeesLoaded && current.deactivated,
          listener: (context, _) => AppSnackbar.show(context, message: l10n.feesDeleted, kind: AppSnackbarKind.success),
        ),
      ],
      child: BlocBuilder<FeesBloc, FeesState>(
        builder: (context, state) => Scaffold(
          backgroundColor: Colors.transparent,
          // Always there, as every filter change goes through Loading and the button would flicker; a form saved while
          // the page reads is read for again.
          floatingActionButton: AppFab(
            key: const Key('fees.add'),
            icon: Icons.add,
            label: l10n.feesAdd,
            onPressed: () => unawaited(_openForm(context)),
          ),
          body: Builder(
            builder: (context) => ListView(
              padding: EdgeInsets.fromLTRB(
                AppSpacing.screenMargin,
                AppSpacing.screenMargin,
                AppSpacing.screenMargin,
                AppFab.listClearance(context, l10n.feesAdd),
              ),
              children: [
                _Filters(enabled: !(state is FeesLoaded && state.deleting)),
                const SizedBox(height: AppSpacing.sm),
                ..._body(context, state),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, FeesState state) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<FeesBloc>();
    return switch (state) {
      FeesChooseClass() => [
        StatePanel.empty(
          key: const Key('fees.chooseClass'),
          title: l10n.feesChooseClassTitle,
          message: l10n.feesChooseClassMessage,
        ),
      ],
      FeesLoading() => [
        // Boxes and not SkeletonCards, which is a list of its own: this sits in the screen's list.
        Semantics(
          label: l10n.loading,
          liveRegion: true,
          child: ExcludeSemantics(
            child: Column(
              key: const Key('fees.loading'),
              children: [
                for (final (index, height) in const [180.0, 96.0, 72.0, 72.0].indexed) ...[
                  if (index > 0) const SizedBox(height: AppSpacing.sm),
                  SkeletonBox(height: height, radius: AppRadius.card),
                ],
              ],
            ),
          ),
        ),
      ],
      FeesFailed(:final failure) => [
        StatePanel.error(
          key: const Key('fees.failed'),
          title: feeErrorText(l10n, failure),
          actionLabel: failure.refused ? null : l10n.retry,
          onAction: failure.refused
              ? null
              : () {
                  bloc.add(const FeesRefreshed());
                  // The filters read the same options, so they try again with it when they failed.
                  final filters = context.read<StudentFiltersBloc>();
                  if (filters.state is StudentFiltersFailed) filters.add(const StudentFiltersStarted());
                },
        ),
      ],
      final FeesLoaded loaded => [
        // The totals come first, as the board has them; the structure they are over follows.
        _Tiles(summary: loaded.summary),
        const SizedBox(height: AppSpacing.md),
        if (loaded.deleteFailure case final failure?) ...[
          InlineMessage.error(feeErrorText(l10n, failure), key: const Key('fees.deleteError')),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (loaded.structure case final structure?)
          _BreakdownCard(structure: structure, deleting: loaded.deleting)
        else
          StatePanel.empty(
            key: const Key('fees.noStructure'),
            title: l10n.feesNoStructureTitle,
            message: l10n.feesNoStructureMessage,
          ),
        const SizedBox(height: AppSpacing.md),
        if (loaded.summary.studentCount > 0) ...[
          _StatusChips(loaded: loaded),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (loaded.statusFailure case final failure?) ...[
          InlineMessage.error(feeErrorText(l10n, failure), key: const Key('fees.statusError')),
          const SizedBox(height: AppSpacing.sm),
        ],
        if (loaded.students.isEmpty && loaded.status == null)
          StatePanel.empty(
            key: const Key('fees.noStudents'),
            title: l10n.feesNoStudentsTitle,
            message: l10n.feesNoStudentsMessage,
          )
        else if (loaded.students.isEmpty)
          StatePanel.empty(
            key: const Key('fees.noneWithStatus'),
            title: l10n.feesStatusFilterNoneTitle,
            message: l10n.feesStatusFilterNoneMessage,
          )
        else
          // The list of the status before stays, dimmed, until the one chosen is read.
          Opacity(
            opacity: loaded.changingStatus ? 0.5 : 1,
            child: Column(
              key: const Key('fees.list'),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (loaded.status == null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.xs),
                    child: Text(
                      l10n.feesStudentCount(loaded.summary.studentCount),
                      key: const Key('fees.count'),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                RowCard(
                  key: const Key('fees.students'),
                  flush: true,
                  rows: [for (final student in loaded.students) _StudentRow(student: student)],
                ),
                const SizedBox(height: AppSpacing.xs),
                if (loaded.moreFailure case final failure?)
                  InlineMessage.error(feeErrorText(l10n, failure), key: const Key('fees.moreError')),
                if (loaded.hasMore)
                  AppButton(
                    key: const Key('fees.loadMore'),
                    label: l10n.feesLoadMore,
                    variant: AppButtonVariant.secondary,
                    loading: loaded.loadingMore,
                    onPressed: loaded.loadingMore || loaded.changingStatus
                        ? null
                        : () => bloc.add(const FeesMoreRequested()),
                  ),
              ],
            ),
          ),
      ],
    };
  }
}

/// The year, class and section pills, which open a sheet of choices each. A class is needed before anything is read.
class _Filters extends StatelessWidget {
  const new({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<StudentFiltersBloc>();
    return BlocBuilder<StudentFiltersBloc, StudentFiltersState>(
      builder: (context, state) {
        if (state is StudentFiltersLoading) return const AppFilterBarSkeleton(pills: 3);
        if (state is! StudentFiltersReady) return const SizedBox.shrink();
        final options = state.options;
        final filter = state.filter;
        final years = [for (final year in options.years) (id: year.id, name: year.name)];
        final classes = [for (final schoolClass in options.classes) (id: schoolClass.id, name: schoolClass.name)];
        final sections = [for (final section in state.sections) (id: section.id, name: section.name)];
        String? nameOf(List<({String id, String name})> choices, String? id) =>
            choices.where((choice) => choice.id == id).map((choice) => choice.name).firstOrNull;
        VoidCallback opens(
          String title,
          List<({String id, String name})> choices,
          String? selected,
          StudentFiltersEvent Function(String? id) event,
        ) => () {
          if (!enabled) return;
          unawaited(() async {
            final chosen = await showChoiceSheet(
              context,
              title: title,
              options: choices,
              selected: selected,
              keyPrefix: 'feesFilter',
              anyLabel: l10n.feesFilterAny,
            );
            if (chosen != null) bloc.add(event(chosen.id));
          }());
        };
        return AppFilterBar(
          clearLabel: l10n.feesFiltersClear,
          pillHint: l10n.feesFilterHint,
          onClear: enabled ? () => bloc.add(const StudentFiltersCleared()) : null,
          filters: [
            AppFilter(
              label: l10n.feesFilterYear,
              value: nameOf(years, filter.academicYearId),
              onTap: opens(l10n.feesFilterYear, years, filter.academicYearId, StudentFiltersYearChosen.new),
            ),
            AppFilter(
              label: l10n.feesFilterClass,
              value: nameOf(classes, filter.classId),
              onTap: opens(l10n.feesFilterClass, classes, filter.classId, StudentFiltersClassChosen.new),
            ),
            AppFilter(
              label: l10n.feesFilterSection,
              value: nameOf(sections, filter.sectionId),
              onTap: opens(l10n.feesFilterSection, sections, filter.sectionId, StudentFiltersSectionChosen.new),
            ),
          ],
        );
      },
    );
  }
}

/// The Fees Breakdown card (PRD 8.1): each category with its amount and discount, the total, the instalments' due
/// dates, and Edit and Delete.
class _BreakdownCard extends StatelessWidget {
  const new({required this.structure, required this.deleting});

  final FeeStructure structure;
  final bool deleting;

  Future<void> _confirmDelete(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<FeesBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.feesDeleteTitle,
      message: l10n.feesDeleteMessage,
      confirmLabel: l10n.feesDeleteConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if ((confirmed ?? false) && !bloc.isClosed) bloc.add(const FeesStructureDeactivated());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      key: const Key('fees.breakdown'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionHeader(title: l10n.feesBreakdownTitle),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: StatusChip(
              label: structure.applyTo == FeeApplyTo.wholeSection ? l10n.feesAppliesToSection : l10n.feesAppliesToClass,
              tone: StatusTone.info,
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final category in structure.categories)
            AmountSplitRow(
              label: category.name,
              amount: category.amount,
              note: isZeroAmount(category.discountAmount)
                  ? null
                  : l10n.feesCategoryDiscount(formatRupees(category.discountAmount)),
            ),
          const Divider(),
          AmountSplitRow(label: l10n.feesTotalFees, amount: structure.totalAmount, emphasis: true),
          if (structure.instalments.isNotEmpty) ...[
            const Divider(),
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xxs),
              child: Text(l10n.feesInstalmentsTitle, style: Theme.of(context).textTheme.titleSmall),
            ),
            for (final instalment in structure.instalments)
              KeyValueRow(
                key: ValueKey('fees.instalment.${instalment.instalmentNo}'),
                label: l10n.feesInstalmentNumber(instalment.instalmentNo),
                value: Formatters.schoolDate(instalment.dueDate),
              ),
          ],
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              AppButton(
                key: const Key('fees.edit'),
                label: l10n.feesEdit,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                onPressed: deleting ? null : () => unawaited(_openForm(context, structure: structure)),
              ),
              AppButton(
                key: const Key('fees.delete'),
                label: l10n.feesDelete,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                loading: deleting,
                onPressed: deleting ? null : () => unawaited(_confirmDelete(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What has been collected of the class or section's fees, and what is pending.
class _Tiles extends StatelessWidget {
  const new({required this.summary});

  final FeeSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FeeTotalsTiles(
      key: const Key('fees.tiles'),
      collected: summary.paidAmount,
      pending: summary.pendingAmount,
      total: summary.totalFeesAmount,
      percent: summary.collectedPercent,
      collectedLabel: l10n.feesTileCollected,
      pendingLabel: l10n.feesTilePending,
      owingLabel: summary.owingStudentCount == 0 ? null : l10n.feesOwing(summary.owingStudentCount),
    );
  }
}

/// All, Paid, Partial or Due: which students the list keeps to. Reading the list again for a chip leaves the chips as
/// they are, and the one chosen is marked at once.
class _StatusChips extends StatelessWidget {
  const new({required this.loaded});

  final FeesLoaded loaded;

  static const _options = <FeePaymentStatus?>[
    null,
    FeePaymentStatus.fullyPaid,
    FeePaymentStatus.partiallyPaid,
    FeePaymentStatus.notPaid,
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return KeyedSubtree(
      key: const Key('fees.statusChips'),
      child: ChoiceChipGroup<FeePaymentStatus?>(
        options: _options,
        scrollable: true,
        selected: loaded.status,
        labelOf: (status) => switch (status) {
          null => l10n.feesStatusFilterAll,
          FeePaymentStatus.fullyPaid => l10n.feesStatusFilterPaid,
          FeePaymentStatus.partiallyPaid => l10n.feesStatusFilterPartial,
          FeePaymentStatus.notPaid => l10n.feesStatusFilterDue,
        },
        onSelected: (status) => context.read<FeesBloc>().add(FeesStatusChosen(status)),
      ),
    );
  }
}

/// One student of the list: who, and on the right what is still to pay (what was paid, once it is all paid) with the
/// status under it; a student no structure bills says so.
class _StudentRow extends StatelessWidget {
  const new({required this.student});

  final FeeStudentRow student;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final account = student.account;
    final detail = [
      ?student.sectionName,
      l10n.studentsRoll(student.rollNumber),
      if (student.admissionNo case final id?) l10n.feesAdmissionId(id),
    ].join(' · ');
    final amount = account == null
        ? null
        : (
            text: account.paymentStatus == FeePaymentStatus.fullyPaid
                ? l10n.feesStudentPaid(formatRupees(account.paidAmount))
                : l10n.feesStudentPending(formatRupees(account.balanceAmount)),
            style: text.titleSmall?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
          );
    // Lined up to the row's end beside the name, and to its start under it.
    Widget figures(CrossAxisAlignment side) {
      final align = side == CrossAxisAlignment.end ? TextAlign.end : TextAlign.start;
      if (account == null || amount == null) {
        return Text(l10n.feesStudentNoStructure, textAlign: align, style: text.bodySmall);
      }
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: side,
        children: [
          Text(amount.text, textAlign: align, style: amount.style),
          const SizedBox(height: AppSpacing.xxs),
          FeePaymentChip(account.paymentStatus),
        ],
      );
    }

    return PersonListTile(
      key: ValueKey('fees.student.${student.studentId}'),
      inset: PersonListTile.cardInset,
      name: student.fullName,
      photoFileId: student.photoFileId,
      subtitle: detail,
      trailing: figures(CrossAxisAlignment.end),
      trailingUnder: figures(CrossAxisAlignment.start),
      // The amount's figure and the chip's words, whichever is wider.
      trailingMinWidth: account == null || amount == null
          ? null
          : math.max(
              longestWordWidth(context, amount.text, amount.style),
              StatusChip.widthOf(context, FeePaymentChip.labelOf(l10n, account.paymentStatus)),
            ),
      onTap: () => unawaited(context.push(AppRoutes.student(student.studentId))),
    );
  }
}
