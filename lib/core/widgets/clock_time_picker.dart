import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/widgets/picker_text_scale.dart';
import 'package:flutter/material.dart';

/// Opens the clock to choose a time of day, in the 24-hour form the API uses. [current] is `HH:MM`, or empty before
/// anything is chosen (the clock then opens at 08:00). Answers the time chosen as `HH:MM`, or null when the clock is
/// dismissed.
Future<String?> pickClockTime(BuildContext context, {required String current}) async {
  final parts = current.split(':');
  final initial = parts.length == 2
      ? TimeOfDay(hour: int.tryParse(parts[0]) ?? 8, minute: int.tryParse(parts[1]) ?? 0)
      : const TimeOfDay(hour: 8, minute: 0);
  final picked = await showTimePicker(
    context: context,
    initialTime: initial,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: withPickerTextScale(child!),
    ),
  );
  return picked == null ? null : Formatters.clockTime(picked.hour, picked.minute);
}
