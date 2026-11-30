import 'package:bravynix_school_erp/core/widgets/reason_sheet.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The shortest reason ATT-06 takes; the longest is 500, as the reason sheet allows.
const minVoidReason = 5;

/// Asks why a register is voided (ATT-06) and answers the reason, or null when the sheet is closed without confirming.
Future<String?> showVoidRegisterSheet(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showReasonSheet(
    context,
    title: l10n.attendanceVoidTitle,
    message: l10n.attendanceVoidMessage,
    fieldLabel: l10n.attendanceVoidReason,
    tooShort: l10n.attendanceVoidReasonShort,
    confirmLabel: l10n.attendanceVoidConfirm,
    cancelLabel: l10n.cancel,
    keyPrefix: 'attendanceVoid',
    minLength: minVoidReason,
  );
}
