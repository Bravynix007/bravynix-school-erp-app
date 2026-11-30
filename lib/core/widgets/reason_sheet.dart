import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Asks why before a step that is kept in the audit log (voiding a register, cancelling or unlocking a marks sheet) and
/// answers the reason as typed and trimmed, or null when the sheet is closed without confirming. A reason shorter than
/// [minLength] is not accepted and says [tooShort] under the field; [maxLength] stops the typing. The field, the
/// confirm button and the cancel button are keyed `<keyPrefix>.reason`, `.confirm` and `.cancel`.
Future<String?> showReasonSheet(
  BuildContext context, {
  required String title,
  required String message,
  required String fieldLabel,
  required String tooShort,
  required String confirmLabel,
  required String cancelLabel,
  required String keyPrefix,
  int minLength = 1,
  int maxLength = 500,
}) => showAppBottomSheet<String>(
  context: context,
  title: title,
  builder: (_) => _Reason(
    message: message,
    fieldLabel: fieldLabel,
    tooShort: tooShort,
    confirmLabel: confirmLabel,
    cancelLabel: cancelLabel,
    keyPrefix: keyPrefix,
    minLength: minLength,
    maxLength: maxLength,
  ),
);

class _Reason extends StatefulWidget {
  const new({
    required this.message,
    required this.fieldLabel,
    required this.tooShort,
    required this.confirmLabel,
    required this.cancelLabel,
    required this.keyPrefix,
    required this.minLength,
    required this.maxLength,
  });

  final String message;
  final String fieldLabel;
  final String tooShort;
  final String confirmLabel;
  final String cancelLabel;
  final String keyPrefix;
  final int minLength;
  final int maxLength;

  @override
  State<_Reason> createState() => _ReasonState();
}

class _ReasonState extends State<_Reason> {
  final _controller = TextEditingController();
  bool _tried = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool get _short => _controller.text.trim().length < widget.minLength;

  void _confirm() {
    if (_short) {
      setState(() => _tried = true);
      return;
    }
    Navigator.of(context).pop(_controller.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final prefix = widget.keyPrefix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.message, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        AppTextField(
          key: Key('$prefix.reason'),
          label: widget.fieldLabel,
          controller: _controller,
          error: _tried && _short ? widget.tooShort : null,
          maxLines: 3,
          inputFormatters: [LengthLimitingTextInputFormatter(widget.maxLength)],
          onChanged: (_) {
            if (_tried) setState(() => _tried = false);
          },
        ),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          key: Key('$prefix.confirm'),
          label: widget.confirmLabel,
          variant: AppButtonVariant.danger,
          onPressed: _confirm,
        ),
        const SizedBox(height: AppSpacing.xs),
        AppButton(
          key: Key('$prefix.cancel'),
          label: widget.cancelLabel,
          variant: AppButtonVariant.text,
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}
