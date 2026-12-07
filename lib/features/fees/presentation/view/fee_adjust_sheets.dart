import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/format/money.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/amount_text.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_account.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_adjust.dart';
import 'package:bravynix_school_erp/features/fees/domain/fees_repository.dart';
import 'package:bravynix_school_erp/features/fees/presentation/bloc/fee_adjust_bloc.dart';
import 'package:bravynix_school_erp/features/fees/presentation/view/fee_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// How a Modify Fees sheet closed: the change was made, or someone else changed the fees first (409 `VERSION_CONFLICT`), so
/// the tab reads them again. A sheet closed without either answers null.
sealed class FeeSheetResult {
  const new();
}

final class FeeSheetSaved extends FeeSheetResult {
  const new(this.account);

  final FeeAccount account;
}

final class FeeSheetOutdated extends FeeSheetResult {
  const new();
}

/// Opens [view] in a sheet with its own [FeeAdjustBloc], and closes it with the result as soon as the change is made or
/// found out of date.
Future<FeeSheetResult?> _showSheet(
  BuildContext context, {
  required String title,
  required FeeAccount account,
  required Widget view,
}) => showAppBottomSheet<FeeSheetResult>(
  context: context,
  title: title,
  // A change on its way is not to be swiped away: the tab would keep the old account and version.
  enableDrag: false,
  builder: (_) => BlocProvider(
    create: (_) => FeeAdjustBloc(getIt<FeesRepository>(), account),
    child: _Closer(child: view),
  ),
);

/// Closes the sheet with the result as soon as the change is made or found out of date, and keeps it from being backed
/// away while the change is on its way.
class _Closer extends StatelessWidget {
  const new({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => BlocConsumer<FeeAdjustBloc, FeeAdjustState>(
    listener: (context, state) {
      switch (state) {
        case FeeAdjusted(:final account):
          Navigator.of(context).pop(FeeSheetSaved(account));
        case FeeAdjusting(:final failure?) when failure.outdatesCopy:
          Navigator.of(context).pop(const FeeSheetOutdated());
        case FeeAdjusting():
      }
    },
    builder: (context, state) => PopScope(canPop: state is! FeeAdjusting || state.step == null, child: child),
  );
}

/// Modify Fees (FEE-08, PRD 8.4): the additional discount with its note, over Total Base Fee and Category Discounts, and
/// the Total Payable it leaves.
Future<FeeSheetResult?> showFeeConcessionSheet(BuildContext context, FeeAccount account) => _showSheet(
  context,
  title: AppLocalizations.of(context).feesModify,
  account: account,
  view: _ConcessionView(account: account),
);

/// The discount this student alone is given off one category (FEE-10).
Future<FeeSheetResult?> showFeeLineDiscountSheet(BuildContext context, FeeAccount account, FeeBreakdownLine line) =>
    _showSheet(
      context,
      title: AppLocalizations.of(context).feesLineDiscountTitle(line.name),
      account: account,
      view: _LineDiscountView(line: line),
    );

/// This student's instalment amounts, which must add up to the Total Payable (FEE-11).
Future<FeeSheetResult?> showFeeInstalmentsSheet(BuildContext context, FeeAccount account) => _showSheet(
  context,
  title: AppLocalizations.of(context).feesInstalmentsEditTitle,
  account: account,
  view: _InstalmentsView(account: account),
);

/// Takes the additional discount off, asking first (FEE-09).
Future<FeeSheetResult?> showFeeRevertSheet(BuildContext context, FeeAccount account) => _showSheet(
  context,
  title: AppLocalizations.of(context).feesRevertTitle,
  account: account,
  view: const _RevertView(),
);

/// The refusal of the last try, above the form.
class _Failure extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FeeAdjustBloc>().state;
    if (state case FeeAdjusting(:final failure?)) {
      return Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: InlineMessage.error(
          feeAdjustErrorText(AppLocalizations.of(context), failure),
          key: const Key('feeAdjust.error'),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

class _Buttons extends StatelessWidget {
  const new({required this.onSave, required this.saveLabel, this.canSave = true});

  final VoidCallback onSave;
  final String saveLabel;
  final bool canSave;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<FeeAdjustBloc>().state;
    final step = state is FeeAdjusting ? state.step : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton(
          key: const Key('feeAdjust.save'),
          label: saveLabel,
          loading: step == FeeAdjustStep.saving,
          onPressed: step != null || !canSave ? null : onSave,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          key: const Key('feeAdjust.cancel'),
          label: l10n.cancel,
          variant: AppButtonVariant.text,
          onPressed: step != null ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _ConcessionView extends StatefulWidget {
  const new({required this.account});

  final FeeAccount account;

  @override
  State<_ConcessionView> createState() => _ConcessionViewState();
}

class _ConcessionViewState extends State<_ConcessionView> {
  late final _amount = TextEditingController(
    text: isZeroAmount(widget.account.breakdown.additionalConcessionAmount)
        ? ''
        : widget.account.breakdown.additionalConcessionAmount,
  );
  late final _note = TextEditingController(text: widget.account.breakdown.concessionNote ?? '');
  bool _tried = false;

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  /// An empty amount takes the discount off, as `0.00` does.
  String get _typed => _amount.text.trim().isEmpty ? '0' : _amount.text;

  void _save(BuildContext context) {
    if (checkConcession(widget.account, _typed) != null) {
      setState(() => _tried = true);
      return;
    }
    context.read<FeeAdjustBloc>().add(FeeConcessionSaved(_typed, note: _note.text));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final breakdown = widget.account.breakdown;
    final problem = checkConcession(widget.account, _typed);
    final total = newTotalPaise(widget.account, _typed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.feesModifyHint, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        const _Failure(),
        AmountSplitRow(label: l10n.feesBaseFee, amount: breakdown.baseAmount),
        AmountSplitRow(label: l10n.feesCategoryDiscounts, amount: breakdown.categoryDiscountAmount),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('feeAdjust.amount'),
          label: l10n.feesAdditionalDiscountField,
          controller: _amount,
          error: _tried && problem != null ? _problemText(l10n, problem) : null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: decimalInputFormatters(integerDigits: 10),
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() => _tried = false),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('feeAdjust.note'),
          label: l10n.feesConcessionNoteField,
          controller: _note,
          maxLines: 3,
          inputFormatters: [LengthLimitingTextInputFormatter(500)],
        ),
        const SizedBox(height: AppSpacing.xs),
        AmountSplitRow(
          key: const Key('feeAdjust.newTotal'),
          label: l10n.feesNewTotalPayable,
          // Never below zero (PRD 8.5); while the amount is not one, what the categories leave to pay.
          amount: decimalOfPaise(total == null ? maxConcessionPaise(widget.account) : (total < 0 ? 0 : total)),
          emphasis: true,
        ),
        const SizedBox(height: AppSpacing.md),
        _Buttons(saveLabel: l10n.feesAdjustSave, onSave: () => _save(context)),
      ],
    );
  }
}

String _problemText(AppLocalizations l10n, FeeAdjustProblem problem) => switch (problem) {
  FeeAdjustProblem.invalidAmount => l10n.feesProblemAmount,
  FeeAdjustProblem.exceedsTotal => l10n.feesProblemExceedsTotal,
};

class _LineDiscountView extends StatefulWidget {
  const new({required this.line});

  final FeeBreakdownLine line;

  @override
  State<_LineDiscountView> createState() => _LineDiscountViewState();
}

class _LineDiscountViewState extends State<_LineDiscountView> {
  late final _amount = TextEditingController(
    text: isZeroAmount(widget.line.studentDiscountAmount) ? '' : widget.line.studentDiscountAmount,
  );
  bool _tried = false;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  String get _typed => _amount.text.trim().isEmpty ? '0' : _amount.text;

  void _save(BuildContext context) {
    if (checkLineDiscount(widget.line, _typed) != null) {
      setState(() => _tried = true);
      return;
    }
    context.read<FeeAdjustBloc>().add(FeeLineDiscountSaved(widget.line.categoryId, _typed));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final line = widget.line;
    final problem = checkLineDiscount(line, _typed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _Failure(),
        AmountSplitRow(label: line.name, amount: line.baseAmount),
        if (!isZeroAmount(line.structureDiscountAmount))
          Text(
            l10n.feesLineStructureDiscount(formatRupees(line.structureDiscountAmount)),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        const SizedBox(height: AppSpacing.xs),
        AppTextField(
          key: const Key('feeAdjust.amount'),
          label: l10n.feesLineDiscountField,
          controller: _amount,
          hint: l10n.feesLineDiscountMost(formatRupees(decimalOfPaise(maxLineDiscountPaise(line)))),
          error: _tried && problem != null ? _problemText(l10n, problem) : null,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: decimalInputFormatters(integerDigits: 10),
          onChanged: (_) => setState(() => _tried = false),
        ),
        const SizedBox(height: AppSpacing.md),
        _Buttons(saveLabel: l10n.feesAdjustSave, onSave: () => _save(context)),
      ],
    );
  }
}

class _InstalmentsView extends StatefulWidget {
  const new({required this.account});

  final FeeAccount account;

  @override
  State<_InstalmentsView> createState() => _InstalmentsViewState();
}

class _InstalmentsViewState extends State<_InstalmentsView> {
  late final List<TextEditingController> _amounts = [
    for (final instalment in widget.account.instalments) TextEditingController(text: instalment.amountDue),
  ];

  @override
  void dispose() {
    for (final amount in _amounts) {
      amount.dispose();
    }
    super.dispose();
  }

  List<String> get _typed => [for (final amount in _amounts) amount.text];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final check = checkInstalments(widget.account, _typed);
    final difference = check.differencePaise;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.feesInstalmentsEditMessage, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        const _Failure(),
        AmountSplitRow(
          label: l10n.feesTotalPayable,
          amount: widget.account.summary.totalPayableAmount,
          emphasis: true,
        ),
        const SizedBox(height: AppSpacing.xs),
        for (final (index, instalment) in widget.account.instalments.indexed) ...[
          AppTextField(
            key: ValueKey('feeAdjust.instalment.${instalment.instalmentNo}'),
            label: l10n.feesInstalmentAmountField(instalment.instalmentNo),
            controller: _amounts[index],
            error: check.invalid.contains(index) ? l10n.feesProblemAmount : null,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: decimalInputFormatters(integerDigits: 10),
            textInputAction: index == _amounts.length - 1 ? TextInputAction.done : TextInputAction.next,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.xs),
        ],
        Semantics(
          liveRegion: true,
          child: Text(
            key: const Key('feeAdjust.difference'),
            check.invalid.isNotEmpty
                ? l10n.feesProblemAmount
                : difference == 0
                ? l10n.feesInstalmentsAddUp
                : difference > 0
                ? l10n.feesInstalmentsLeft(formatRupees(decimalOfPaise(difference)))
                : l10n.feesInstalmentsOver(formatRupees(decimalOfPaise(-difference))),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        _Buttons(
          saveLabel: l10n.feesAdjustSave,
          canSave: check.addsUp,
          onSave: () => context.read<FeeAdjustBloc>().add(FeeInstalmentsSaved(_typed)),
        ),
      ],
    );
  }
}

class _RevertView extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = context.watch<FeeAdjustBloc>().state;
    final step = state is FeeAdjusting ? state.step : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.feesRevertMessage, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        const _Failure(),
        AppButton(
          key: const Key('feeAdjust.revert'),
          label: l10n.feesRevertConfirm,
          variant: AppButtonVariant.danger,
          loading: step == FeeAdjustStep.reverting,
          onPressed: step != null ? null : () => context.read<FeeAdjustBloc>().add(const FeeConcessionReverted()),
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          key: const Key('feeAdjust.cancel'),
          label: l10n.cancel,
          variant: AppButtonVariant.text,
          onPressed: step != null ? null : () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
