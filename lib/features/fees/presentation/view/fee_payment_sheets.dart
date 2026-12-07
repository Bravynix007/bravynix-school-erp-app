import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/choice_chip_group.dart';
import 'package:bravynix_school_erp/core/widgets/day_picker.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_payment.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_payment_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_error_text.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/domain/file_purpose.dart';
import 'package:bravynix_school_erp/features/files/domain/files_repository.dart';
import 'package:bravynix_school_erp/features/files/presentation/bloc/file_upload_bloc.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/document_upload_field.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How a payment or cancel sheet closed: the receipt is made or cancelled, or it turned out to be cancelled already (409
/// `ALREADY_CANCELLED`), so the tab reads the fees again. A sheet closed without either answers null.
sealed class FeeReceiptSheetResult {
  const new();
}

final class FeeReceiptSheetDone extends FeeReceiptSheetResult {
  const new(this.receipt);

  final FeeReceipt receipt;
}

final class FeeReceiptSheetStale extends FeeReceiptSheetResult {
  const new();
}

/// Opens [view] in a sheet with its own [FeePaymentBloc], and closes it with the result as soon as the receipt is made or
/// cancelled. A step on its way is not to be swiped or backed away: the tab would not know it was done.
Future<FeeReceiptSheetResult?> _showSheet(
  BuildContext context, {
  required String title,
  required FeePaymentBloc Function() create,
  required Widget view,
}) => showAppBottomSheet<FeeReceiptSheetResult>(
  context: context,
  title: title,
  enableDrag: false,
  builder: (_) => BlocProvider(
    create: (_) => create(),
    child: _Closer(child: view),
  ),
);

class _Closer extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocConsumer<FeePaymentBloc, FeePaymentState>(
    listener: (context, state) {
      switch (state) {
        case FeePaymentDone(:final receipt):
          Navigator.of(context).pop(FeeReceiptSheetDone(receipt));
        case FeePaymentOpen(:final failure?) when failure.code == 'ALREADY_CANCELLED':
          Navigator.of(context).pop(const FeeReceiptSheetStale());
        case FeePaymentOpen():
      }
    },
    builder: (context, state) => PopScope(canPop: state is! FeePaymentOpen || !state.busy, child: child),
  );
}

/// Record payment (FEE-12, PRD 8.4): amount, date, mode, reference, note and an optional proof. [institutionId] is the
/// Institution the proof file is uploaded for; without it the proof is not offered. [clock] is the time now.
Future<FeeReceiptSheetResult?> showFeePaymentSheet(
  BuildContext context,
  FeeAccount account, {
  String? institutionId,
  DateTime Function() clock = DateTime.now,
}) => _showSheet(
  context,
  title: AppLocalizations.of(context).feesRecordPayment,
  create: () => FeePaymentBloc(getIt<FeesRepository>(), account: account),
  view: institutionId == null
      ? _PaymentView(account: account, today: Formatters.schoolDay(clock()))
      : BlocProvider(
          create: (_) => FileUploadBloc(
            getIt<FilesRepository>(),
            purpose: FilePurpose.paymentProof,
            institutionId: institutionId,
          ),
          child: _PaymentView(account: account, today: Formatters.schoolDay(clock()), withProof: true),
        ),
);

/// Cancel receipt (FEE-14): asks for the reason, 5 to 500 characters, which is kept in the audit log.
Future<FeeReceiptSheetResult?> showFeeCancelSheet(BuildContext context, FeeReceipt receipt) => _showSheet(
  context,
  title: AppLocalizations.of(context).feesCancelTitle(receipt.receiptNo),
  create: () => FeePaymentBloc(getIt<FeesRepository>(), receipt: receipt),
  view: const _CancelView(),
);

/// The refusal of the last try above the form, unless a field shows it.
class _Failure extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FeePaymentBloc>().state;
    if (state case FeePaymentOpen(:final failure?) when !feePaymentFieldShown(failure)) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: InlineMessage.error(
          feePaymentErrorText(AppLocalizations.of(context), failure),
          key: const Key('feePayment.error'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

bool _busy(FeePaymentState state) => state is FeePaymentOpen && state.busy;

class _PaymentView extends StatefulWidget {
  const new({required this.account, required this.today, this.withProof = false});

  final FeeAccount account;

  /// The school day in India, `YYYY-MM-DD`.
  final String today;
  final bool withProof;

  @override
  State<_PaymentView> createState() => _PaymentViewState();
}

class _PaymentViewState extends State<_PaymentView> {
  final _amount = TextEditingController();
  final _reference = TextEditingController();
  final _note = TextEditingController();
  late String _day = widget.today;
  FeePaymentMode _mode = FeePaymentMode.cash;
  bool _tried = false;

  /// A field was changed since the last try, so the server's refusal of it no longer stands.
  bool _changed = false;

  @override
  void dispose() {
    _amount.dispose();
    _reference.dispose();
    _note.dispose();
    super.dispose();
  }

  Map<FeePaymentField, FeePaymentProblem> get _problems => checkPayment(
    widget.account,
    amount: _amount.text,
    paidDate: _day,
    today: widget.today,
    mode: _mode,
    reference: _reference.text,
  );

  void _edit([VoidCallback? change]) => setState(() {
    _tried = false;
    _changed = true;
    change?.call();
  });

  void _save(BuildContext context, String? proofFileId) {
    if (_problems.isNotEmpty) {
      setState(() => _tried = true);
      return;
    }
    _changed = false;
    context.read<FeePaymentBloc>().add(
      FeePaymentSubmitted(
        paymentRequest(
          amount: _amount.text,
          paidDate: _day,
          mode: _mode,
          reference: _reference.text,
          note: _note.text,
          proofFileId: proofFileId,
        ),
      ),
    );
  }

  String _modeLabel(AppLocalizations l10n, FeePaymentMode mode) => switch (mode) {
    FeePaymentMode.cash => l10n.feesModeCash,
    FeePaymentMode.bankTransfer => l10n.feesModeBankTransfer,
    FeePaymentMode.upi => l10n.feesModeUpi,
    FeePaymentMode.cheque => l10n.feesModeCheque,
    FeePaymentMode.online => l10n.feesModeOnline,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final state = context.watch<FeePaymentBloc>().state;
    final busy = _busy(state);
    // What the server refused that belongs to a field shows under it until the field is changed.
    final problems = {
      if (_tried) ..._problems,
      if (!_changed)
        if (state case FeePaymentOpen(:final failure?)) ...feePaymentProblemsOf(failure),
    };
    final upload = widget.withProof ? context.watch<FileUploadBloc>().state : null;
    final proofFileId = upload is FileUploadDone ? upload.uploaded.id : null;
    // A proof still on its way, or one that failed and is shown to be sent again, is not left behind silently.
    final proofPending = upload is FileUploadSending || (upload is FileUploadFailed && upload.canRetry);
    final today = Formatters.parseDay(widget.today)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.feesPaymentHint(Formatters.money(widget.account.summary.balanceAmount)),
          style: text.bodyMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        const _Failure(),
        AppTextField(
          key: const Key('feePayment.amount'),
          label: l10n.feesPaymentAmountField,
          controller: _amount,
          enabled: !busy,
          error: problems[FeePaymentField.amount] == null
              ? null
              : feePaymentProblemText(l10n, problems[FeePaymentField.amount]!),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: decimalInputFormatters(integerDigits: 10),
          textInputAction: TextInputAction.next,
          onChanged: (_) => _edit(),
        ),
        const SizedBox(height: AppSpacing.xs),
        DayField(
          key: const Key('feePayment.date'),
          label: l10n.feesPaymentDateField,
          day: _day,
          firstDay: DateTime(today.year - 3, today.month, today.day),
          lastDay: today,
          error: problems[FeePaymentField.paidDate] == null
              ? null
              : feePaymentProblemText(l10n, problems[FeePaymentField.paidDate]!),
          onChanged: busy ? null : (day) => _edit(() => _day = day),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(l10n.feesPaymentModeField, style: text.labelLarge),
        const SizedBox(height: AppSpacing.xs),
        ChoiceChipGroup<FeePaymentMode>(
          key: const Key('feePayment.mode'),
          options: recordableFeePaymentModes,
          labelOf: (mode) => _modeLabel(l10n, mode),
          selected: _mode,
          onSelected: (mode) {
            if (!busy) _edit(() => _mode = mode);
          },
        ),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: const Key('feePayment.reference'),
          label: l10n.feesPaymentReferenceField,
          controller: _reference,
          enabled: !busy,
          required: feePaymentNeedsReference(_mode),
          requiredLabel: l10n.fieldRequired,
          error: problems[FeePaymentField.reference] == null
              ? null
              : feePaymentProblemText(l10n, problems[FeePaymentField.reference]!),
          inputFormatters: [LengthLimitingTextInputFormatter(100)],
          textInputAction: TextInputAction.next,
          onChanged: (_) => _edit(),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('feePayment.note'),
          label: l10n.feesPaymentNoteField,
          controller: _note,
          enabled: !busy,
          maxLines: 3,
          inputFormatters: [LengthLimitingTextInputFormatter(500)],
        ),
        if (widget.withProof) ...[
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.feesPaymentProofTitle, style: text.labelLarge),
          const SizedBox(height: AppSpacing.xs),
          DocumentUploadField(picking: getIt<FilePicking>()),
        ],
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('feePayment.save'),
          label: l10n.feesPaymentSave,
          loading: busy,
          onPressed: busy || proofPending ? null : () => _save(context, proofFileId),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          key: const Key('feePayment.cancel'),
          label: l10n.cancel,
          variant: AppButtonVariant.text,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _CancelView extends StatefulWidget {
  const new();

  @override
  State<_CancelView> createState() => _CancelViewState();
}

class _CancelViewState extends State<_CancelView> {
  /// What a reason has to be (API design 10.21).
  static const _minLength = 5;
  final _reason = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  bool get _valid => _reason.text.trim().length >= _minLength;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final busy = _busy(context.watch<FeePaymentBloc>().state);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.feesCancelMessage, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        const _Failure(),
        AppTextField(
          key: const Key('feeCancel.reason'),
          label: l10n.feesCancelReasonField,
          controller: _reason,
          enabled: !busy,
          maxLines: 3,
          required: true,
          requiredLabel: l10n.fieldRequired,
          error: _tried && !_valid ? l10n.feesCancelReasonTooShort : null,
          inputFormatters: [LengthLimitingTextInputFormatter(500)],
          onChanged: (_) => setState(() => _tried = false),
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: const Key('feeCancel.confirm'),
          label: l10n.feesReceiptCancel,
          variant: AppButtonVariant.danger,
          loading: busy,
          onPressed: busy
              ? null
              : () {
                  if (!_valid) {
                    setState(() => _tried = true);
                    return;
                  }
                  context.read<FeePaymentBloc>().add(FeeReceiptCancelSubmitted(_reason.text.trim()));
                },
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          key: const Key('feeCancel.keep'),
          label: l10n.feesCancelKeep,
          variant: AppButtonVariant.text,
          onPressed: busy ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
