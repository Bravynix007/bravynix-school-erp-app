import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// How much of an account is paid, as a chip: Fully paid, Partially paid or Not paid (PRD 8.3).
class FeePaymentChip extends StatelessWidget {
  const new(this.status, {super.key});

  final FeePaymentStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return switch (status) {
      FeePaymentStatus.fullyPaid => StatusChip(label: l10n.feesStatusFullyPaid, tone: StatusTone.success),
      FeePaymentStatus.partiallyPaid => StatusChip(label: l10n.feesStatusPartiallyPaid, tone: StatusTone.warning),
      FeePaymentStatus.notPaid => StatusChip(label: l10n.feesStatusNotPaid, tone: StatusTone.error),
    };
  }
}
