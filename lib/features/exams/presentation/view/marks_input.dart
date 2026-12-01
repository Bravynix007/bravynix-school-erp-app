import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/decimal_input.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// 40.0 as "40" and 87.5 as "87.5": a mark as it is typed.
String typedMarks(double? marks) {
  if (marks == null) return '';
  return marks == marks.roundToDouble() ? marks.toInt().toString() : marks.toString();
}

/// Whether what is typed is the mark held: "40.0", "040" and "40.50" are the 40 and 40.5 held, so numbers are compared
/// and not text.
bool sameMarks(String typed, double? held) {
  final text = typed.trim();
  if (text.isEmpty || held == null) return text.isEmpty && held == null;
  return double.tryParse(text) == held;
}

/// The marks field of one student or paper, out of [maxMarks], with its Absent switch: what both marks screens enter a
/// mark with. [onAbsent] is null while the mark cannot be changed; Absent and a mark in saving are each disabled by
/// [enabled].
class MarksInput extends StatelessWidget {
  const new({
    required this.fieldKey,
    required this.absentKey,
    required this.controller,
    required this.maxMarks,
    required this.absent,
    required this.enabled,
    required this.onAbsent,
    this.error,
    super.key,
  });

  final Key fieldKey;
  final Key absentKey;
  final TextEditingController controller;
  final int maxMarks;
  final bool absent;

  /// Whether a mark can be typed: the field is off while Absent, and where the mark is not edited.
  final bool enabled;
  final ValueChanged<bool>? onAbsent;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          key: fieldKey,
          label: l10n.marksFieldLabel,
          controller: controller,
          enabled: enabled && !absent,
          // A suffix sits where an icon does: centred on the field's line and kept off its border.
          suffix: Padding(
            padding: const EdgeInsetsDirectional.only(end: AppSpacing.md),
            child: Center(widthFactor: 1, child: Text(l10n.marksOutOf(maxMarks))),
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: decimalInputFormatters(integerDigits: 4),
          error: error,
        ),
        AppSwitchTile(key: absentKey, title: l10n.marksAbsent, value: absent, onChanged: onAbsent),
      ],
    );
  }
}
