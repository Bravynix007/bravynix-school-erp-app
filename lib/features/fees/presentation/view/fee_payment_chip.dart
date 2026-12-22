import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/fees/domain/fee_structure.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// How much of an account is paid, as a chip: Fully paid, Partially paid or Not paid (PRD 8.3).
class FeePaymentChip extends StatelessWidget {
  const new(this.status, {super.key});

  final FeePaymentStatus status;

  /// The words the chip says for [status], for a layout that has to measure them.
  static String labelOf(AppLocalizations l10n, FeePaymentStatus status) => switch (status) {
    FeePaymentStatus.fullyPaid => l10n.feesStatusFullyPaid,
    FeePaymentStatus.partiallyPaid => l10n.feesStatusPartiallyPaid,
    FeePaymentStatus.notPaid => l10n.feesStatusNotPaid,
  };

  @override
  Widget build(BuildContext context) => StatusChip(
    label: labelOf(AppLocalizations.of(context), status),
    tone: switch (status) {
      FeePaymentStatus.fullyPaid => StatusTone.success,
      FeePaymentStatus.partiallyPaid => StatusTone.warning,
      FeePaymentStatus.notPaid => StatusTone.error,
    },
  );
}
