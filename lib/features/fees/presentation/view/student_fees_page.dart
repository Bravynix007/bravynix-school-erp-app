import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/amount_text.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_filter_bar.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/section_header.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:bravynix_school_erp/features/children/presentation/view/child_panel.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/student_fees_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_adjust_sheets.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_error_text.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_payment_chip.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_payment_sheets.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Which student's Fees tab opens, and what to call them. [institutionId] is the Institution a payment's proof is
/// uploaded for; it is left out for a caller who records no payment (a teacher, who is refused the tab).
class StudentFeesArgs {
  const new({required this.studentId, required this.name, this.institutionId});

  final String studentId;
  final String name;
  final String? institutionId;
}

/// A student's Fees tab for an Owner or an Admin, and for a teacher who is told it is not theirs to see (FEE-07), from
/// the student's profile.
class StudentFeesPage extends StatelessWidget {
  const new({required this.args, super.key});

  final StudentFeesArgs args;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.feesTabTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.screenMargin,
              AppSpacing.xs,
              AppSpacing.screenMargin,
              AppSpacing.xs,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(args.name, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          Expanded(
            child: BlocProvider(
              create: (_) =>
                  StudentFeesBloc(getIt<FeesRepository>(), getIt<FileOpening>(), args.studentId)
                    ..add(const StudentFeesRequested()),
              // The API refuses a teacher, so the tab says so; an Owner or an Admin may also change the fees.
              child: StudentFeesView(canManage: true, institutionId: args.institutionId),
            ),
          ),
        ],
      ),
    );
  }
}

/// A parent's "Fees": what the child shown at the top owes and has paid, read only.
class ChildFeesPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.feesTabTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
            child: ChildPanel(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Expanded(
            child: BlocBuilder<ActiveChildBloc, ActiveChildState>(
              builder: (context, child) => child is ActiveChildReady
                  // A new key per child reads that child's fees again, so the last child's never shows.
                  ? BlocProvider(
                      key: ValueKey(child.selected.studentId),
                      create: (_) =>
                          StudentFeesBloc(getIt<FeesRepository>(), getIt<FileOpening>(), child.selected.studentId)
                            ..add(const StudentFeesRequested()),
                      child: const StudentFeesView(),
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The year pill and the account of that year: the summary, the instalments, the receipts and the full breakdown. With
/// [canManage] an Owner or an Admin also gets Modify Fees, a discount for one category and the instalment amounts.
class StudentFeesView extends StatelessWidget {
  const new({this.canManage = false, this.institutionId, super.key});

  final bool canManage;

  /// Where a payment's proof file is uploaded; without it Record payment offers no proof.
  final String? institutionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<StudentFeesBloc, StudentFeesState>(
      builder: (context, state) => switch (state) {
        StudentFeesLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [160, 120, 120]),
        StudentFeesFailed(:final failure) when failure.refused && failure.code == 'FORBIDDEN' => StatePanel.forbidden(
          key: const Key('studentFees.forbidden'),
          title: l10n.feesTabNotAuthorized,
        ),
        StudentFeesFailed(:final failure) when failure.refused => StatePanel.forbidden(
          key: const Key('studentFees.forbidden'),
          title: studentFeesErrorText(l10n, failure),
        ),
        StudentFeesFailed(:final failure) when failure.code == 'NOT_FOUND' => StatePanel.empty(
          key: const Key('studentFees.notFound'),
          title: studentFeesErrorText(l10n, failure),
        ),
        StudentFeesFailed(:final failure) => StatePanel.error(
          key: const Key('studentFees.failed'),
          title: studentFeesErrorText(l10n, failure),
          actionLabel: l10n.retry,
          onAction: () => context.read<StudentFeesBloc>().add(const StudentFeesRequested()),
        ),
        final StudentFeesLoaded loaded => _Loaded(loaded: loaded, canManage: canManage, institutionId: institutionId),
      },
    );
  }
}

class _Loaded extends StatelessWidget {
  const new({required this.loaded, required this.canManage, required this.institutionId});

  final StudentFeesLoaded loaded;
  final bool canManage;
  final String? institutionId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final account = loaded.account;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        if (loaded.years.length > 1) ...[_YearFilter(loaded: loaded), const SizedBox(height: AppSpacing.sm)],
        if (account == null)
          StatePanel.empty(
            key: const Key('studentFees.noStructure'),
            title: l10n.feesTabNoStructureTitle,
            message: l10n.feesTabNoStructureMessage,
          )
        else ...[
          if (canManage) ...[
            if (!isZeroAmount(account.summary.balanceAmount)) ...[
              AppButton(
                key: const Key('studentFees.recordPayment'),
                label: l10n.feesRecordPayment,
                onPressed: () => unawaited(
                  _receiptChange(
                    context,
                    () => showFeePaymentSheet(context, account, institutionId: institutionId),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
            AppButton(
              key: const Key('studentFees.modify'),
              label: l10n.feesModify,
              variant: AppButtonVariant.secondary,
              onPressed: () => unawaited(_change(context, () => showFeeConcessionSheet(context, account))),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],
          _Summary(summary: account.summary),
          const SizedBox(height: AppSpacing.md),
          SectionHeader(title: l10n.feesInstalmentsTitle),
          if (canManage)
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                key: const Key('studentFees.editInstalments'),
                label: l10n.feesInstalmentsEdit,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                onPressed: () => unawaited(_change(context, () => showFeeInstalmentsSheet(context, account))),
              ),
            ),
          const SizedBox(height: AppSpacing.xs),
          for (final instalment in account.instalments) ...[
            _InstalmentCard(instalment: instalment),
            const SizedBox(height: AppSpacing.xs),
          ],
          const SizedBox(height: AppSpacing.sm),
          SectionHeader(title: l10n.feesReceiptsTitle),
          const SizedBox(height: AppSpacing.xs),
          if (loaded.receiptFailure case final failure?) ...[
            InlineMessage.error(studentFeesErrorText(l10n, failure), key: const Key('studentFees.receiptError')),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (loaded.phoneRefused) ...[
            InlineMessage.error(l10n.errorDocumentOpen, key: const Key('studentFees.phoneRefused')),
            const SizedBox(height: AppSpacing.xs),
          ],
          if (account.receipts.isEmpty)
            Text(l10n.feesReceiptsEmpty, key: const Key('studentFees.noReceipts'))
          else
            for (final receipt in account.receipts) ...[
              _ReceiptCard(
                receipt: receipt,
                busy: loaded.opening != null,
                opening: loaded.opening == receipt.id,
                canCancel: canManage && !receipt.isCancelled,
              ),
              const SizedBox(height: AppSpacing.xs),
            ],
          const SizedBox(height: AppSpacing.sm),
          SectionHeader(title: l10n.feesBreakdownFullTitle),
          const SizedBox(height: AppSpacing.xs),
          _Breakdown(account: account, canManage: canManage),
        ],
      ],
    );
  }
}

/// The academic year the tab shows, for a caller who may choose another.
class _YearFilter extends StatelessWidget {
  const new({required this.loaded});

  final StudentFeesLoaded loaded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<StudentFeesBloc>();
    final shown = loaded.years.where((year) => year.id == loaded.yearId).firstOrNull;
    return AppFilterBar(
      clearLabel: l10n.feesFiltersClear,
      pillHint: l10n.feesFilterHint,
      filters: [
        AppFilter(
          label: l10n.feesFilterYear,
          value: shown?.name,
          onTap: () => unawaited(() async {
            final chosen = await showChoiceSheet(
              context,
              title: l10n.feesFilterYear,
              options: [for (final year in loaded.years) (id: year.id, name: year.name)],
              selected: shown?.id,
              keyPrefix: 'feesYear',
            );
            if (chosen?.id case final id? when id != shown?.id) bloc.add(StudentFeesYearChosen(id));
          }()),
        ),
      ],
    );
  }
}

/// A heading and the chip beside it; at a large text size the chip goes under the heading instead of squeezing it.
class _TitleWithChip extends StatelessWidget {
  const new({required this.title, this.chip});

  final Widget title;
  final Widget? chip;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: AppSpacing.xs,
    runSpacing: AppSpacing.xxs,
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [title, ?chip],
  );
}

class _Summary extends StatelessWidget {
  const new({required this.summary});

  final FeeAccountSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      key: const Key('studentFees.summary'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleWithChip(
            title: SectionHeader(title: l10n.feesSummaryTitle),
            chip: FeePaymentChip(summary.paymentStatus),
          ),
          AmountSplitRow(label: l10n.feesTotalPayable, amount: summary.totalPayableAmount),
          AmountSplitRow(label: l10n.feesPaidLabel, amount: summary.paidAmount),
          const Divider(),
          AmountSplitRow(label: l10n.feesBalance, amount: summary.balanceAmount, emphasis: true),
        ],
      ),
    );
  }
}

class _InstalmentCard extends StatelessWidget {
  const new({required this.instalment});

  final FeeInstalment instalment;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final chip = switch (instalment.status) {
      FeeInstalmentStatus.paid => StatusChip(label: l10n.feesInstalmentPaid, tone: StatusTone.success),
      FeeInstalmentStatus.partiallyPaid => StatusChip(
        label: l10n.feesInstalmentPartiallyPaid,
        tone: StatusTone.warning,
      ),
      FeeInstalmentStatus.overdue => StatusChip(label: l10n.feesInstalmentOverdue, tone: StatusTone.error),
      FeeInstalmentStatus.due => StatusChip(label: l10n.feesInstalmentDueSoon, tone: StatusTone.info),
      FeeInstalmentStatus.upcoming => StatusChip(label: l10n.feesInstalmentUpcoming),
    };
    final partly = !isZeroAmount(instalment.amountPaid) && instalment.status != FeeInstalmentStatus.paid;
    return AppCard(
      key: ValueKey('studentFees.instalment.${instalment.instalmentNo}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleWithChip(
            title: Text(l10n.feesInstalmentNumber(instalment.instalmentNo), style: text.titleSmall),
            chip: chip,
          ),
          const SizedBox(height: AppSpacing.xxs),
          Text(l10n.feesInstalmentDue(Formatters.schoolDate(instalment.dueDate)), style: text.bodyMedium),
          AmountSplitRow(
            label: l10n.feesInstalmentAmount,
            amount: instalment.amountDue,
            note: partly
                ? l10n.feesInstalmentPaidOf(formatRupees(instalment.amountPaid), formatRupees(instalment.amountDue))
                : null,
          ),
        ],
      ),
    );
  }
}

class _ReceiptCard extends StatelessWidget {
  const new({required this.receipt, required this.busy, required this.opening, required this.canCancel});

  final FeeReceipt receipt;

  /// An Owner or an Admin may cancel a receipt that is not cancelled yet.
  final bool canCancel;

  /// Some receipt's link is being asked for; [opening] says it is this one's.
  final bool busy;
  final bool opening;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final mode = switch (receipt.paymentMode) {
      FeePaymentMode.cash => l10n.feesModeCash,
      FeePaymentMode.bankTransfer => l10n.feesModeBankTransfer,
      FeePaymentMode.upi => l10n.feesModeUpi,
      FeePaymentMode.cheque => l10n.feesModeCheque,
      FeePaymentMode.online => l10n.feesModeOnline,
    };
    void cancel() => unawaited(_receiptChange(context, () => showFeeCancelSheet(context, receipt), cancelled: true));
    final download = busy || !receipt.isPdfReady
        ? null
        : () => context.read<StudentFeesBloc>().add(StudentFeesReceiptOpened(receipt.id));
    void view() => unawaited(context.push(AppRoutes.receipt(receipt.id, number: receipt.receiptNo)));
    return AppCard(
      key: ValueKey('studentFees.receipt.${receipt.id}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _TitleWithChip(
            title: Text(receipt.receiptNo, style: text.titleSmall),
            chip: receipt.isCancelled ? StatusChip(label: l10n.feesReceiptCancelled, tone: StatusTone.error) : null,
          ),
          AmountSplitRow(
            label: l10n.feesReceiptMeta(mode, Formatters.schoolDate(receipt.paidDate)),
            amount: receipt.amount,
          ),
          if (receipt.referenceNo case final reference?)
            Text(l10n.feesReceiptReference(reference), style: text.bodyMedium),
          if (receipt.note case final note?) Text(l10n.feesReceiptNote(note), style: text.bodyMedium),
          if (receipt.cancelReason case final reason?)
            Text(l10n.feesReceiptCancelReason(reason), style: text.bodyMedium),
          if (!receipt.isPdfReady) Text(l10n.feesReceiptPreparing, style: text.bodySmall),
          Wrap(
            alignment: WrapAlignment.end,
            children: [
              if (canCancel)
                Semantics(
                  container: true,
                  label: l10n.feesReceiptCancelLabel(receipt.receiptNo),
                  excludeSemantics: true,
                  button: true,
                  enabled: !busy,
                  onTap: busy ? null : cancel,
                  child: AppButton(
                    key: ValueKey('studentFees.cancel.${receipt.id}'),
                    label: l10n.feesReceiptCancel,
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.medium,
                    onPressed: busy ? null : cancel,
                  ),
                ),
              // Nothing to view until the PDF is drawn; Download stays, disabled, beside "being prepared".
              if (receipt.isPdfReady)
                Semantics(
                  container: true,
                  label: l10n.feesReceiptViewLabel(receipt.receiptNo),
                  excludeSemantics: true,
                  button: true,
                  onTap: view,
                  child: AppButton(
                    key: ValueKey('studentFees.view.${receipt.id}'),
                    label: l10n.fileView,
                    variant: AppButtonVariant.tonal,
                    size: AppButtonSize.medium,
                    onPressed: view,
                  ),
                ),
              Semantics(
                container: true,
                label: l10n.feesReceiptDownloadLabel(receipt.receiptNo),
                excludeSemantics: true,
                button: true,
                enabled: download != null,
                onTap: download,
                child: AppButton(
                  key: ValueKey('studentFees.download.${receipt.id}'),
                  label: l10n.fileDownload,
                  variant: AppButtonVariant.text,
                  size: AppButtonSize.medium,
                  loading: opening,
                  onPressed: download,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Each category with its base amount, the discounts and the final amount, then the totals (PRD 8.3).
class _Breakdown extends StatelessWidget {
  const new({required this.account, required this.canManage});

  final FeeAccount account;
  final bool canManage;

  void _editLine(BuildContext context, FeeBreakdownLine line) =>
      unawaited(_change(context, () => showFeeLineDiscountSheet(context, account, line)));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final breakdown = account.breakdown;
    final summary = account.summary;
    return AppCard(
      key: const Key('studentFees.breakdown'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in breakdown.lines) ...[
            AmountSplitRow(label: line.name, amount: line.netAmount),
            Text(l10n.feesLineBase(formatRupees(line.baseAmount)), style: text.bodySmall),
            if (!isZeroAmount(line.structureDiscountAmount))
              Text(l10n.feesLineStructureDiscount(formatRupees(line.structureDiscountAmount)), style: text.bodySmall),
            if (!isZeroAmount(line.studentDiscountAmount))
              Text(l10n.feesLineStudentDiscount(formatRupees(line.studentDiscountAmount)), style: text.bodySmall),
            if (canManage)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: Semantics(
                  container: true,
                  label: l10n.feesLineDiscountEditLabel(line.name),
                  excludeSemantics: true,
                  button: true,
                  enabled: true,
                  onTap: () => _editLine(context, line),
                  child: AppButton(
                    key: ValueKey('studentFees.lineDiscount.${line.categoryId}'),
                    label: l10n.feesLineDiscountEdit,
                    variant: AppButtonVariant.text,
                    size: AppButtonSize.medium,
                    onPressed: () => _editLine(context, line),
                  ),
                ),
              ),
          ],
          const Divider(),
          AmountSplitRow(label: l10n.feesBaseFee, amount: breakdown.baseAmount),
          AmountSplitRow(label: l10n.feesCategoryDiscounts, amount: breakdown.categoryDiscountAmount),
          AmountSplitRow(
            label: l10n.feesAdditionalDiscount,
            amount: breakdown.additionalConcessionAmount,
            note: breakdown.concessionNote == null ? null : l10n.feesConcessionNote(breakdown.concessionNote!),
          ),
          if (canManage && !isZeroAmount(breakdown.additionalConcessionAmount))
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: AppButton(
                key: const Key('studentFees.revert'),
                label: l10n.feesRevert,
                variant: AppButtonVariant.text,
                size: AppButtonSize.medium,
                onPressed: () =>
                    unawaited(_change(context, () => showFeeRevertSheet(context, account), reverted: true)),
              ),
            ),
          const Divider(),
          AmountSplitRow(label: l10n.feesTotalPayable, amount: summary.totalPayableAmount, emphasis: true),
          AmountSplitRow(label: l10n.feesTotalPaid, amount: summary.paidAmount),
          AmountSplitRow(label: l10n.feesBalance, amount: summary.balanceAmount, emphasis: true),
        ],
      ),
    );
  }
}

/// Opens a Modify Fees sheet, and shows what it made: the account it answers, or, when someone else changed the fees
/// first, the fees read again.
Future<void> _change(
  BuildContext context,
  Future<FeeSheetResult?> Function() open, {
  bool reverted = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final bloc = context.read<StudentFeesBloc>();
  final result = await open();
  if (!context.mounted || bloc.isClosed) return;
  switch (result) {
    case FeeSheetSaved(:final account):
      AppSnackbar.show(
        context,
        message: reverted ? l10n.feesRevertSaved : l10n.feesAdjustSaved,
        kind: AppSnackbarKind.success,
      );
      bloc.add(StudentFeesAccountChanged(account));
    case FeeSheetOutdated():
      AppSnackbar.show(context, message: l10n.feesAdjustOutdated);
      bloc.add(const StudentFeesRefreshed());
    case null:
  }
}

/// Opens the Record payment or Cancel receipt sheet, and shows what it made: the number of the receipt, or, when the
/// receipt was already cancelled, the fees read again. The tab reads the fees again either way: the answer of FEE-12 and
/// FEE-14 holds the receipt and the account's new summary, instalments and version, but not its breakdown and receipts.
Future<void> _receiptChange(
  BuildContext context,
  Future<FeeReceiptSheetResult?> Function() open, {
  bool cancelled = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final bloc = context.read<StudentFeesBloc>();
  final result = await open();
  if (!context.mounted || bloc.isClosed) return;
  switch (result) {
    case FeeReceiptSheetDone(:final receipt):
      AppSnackbar.show(
        context,
        message: cancelled ? l10n.feesCancelDone(receipt.receiptNo) : l10n.feesPaymentRecorded(receipt.receiptNo),
        kind: AppSnackbarKind.success,
      );
      bloc.add(const StudentFeesRefreshed());
    case FeeReceiptSheetStale():
      AppSnackbar.show(context, message: l10n.feesCancelAlready);
      bloc.add(const StudentFeesRefreshed());
    case null:
  }
}
