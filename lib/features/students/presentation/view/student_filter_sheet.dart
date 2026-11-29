import 'package:bravynix_school_erp/core/widgets/choice_sheet.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// Opens a sheet to choose one of [options] (ID and name), or "Any" for none, for a filter of the students list. The
/// answer holds the ID chosen, null for Any; a sheet dismissed without a choice answers null itself.
Future<({String? id})?> showStudentFilterSheet(
  BuildContext context, {
  required String title,
  required List<({String id, String name})> options,
  required String? selected,
}) => showChoiceSheet(
  context,
  title: title,
  options: options,
  selected: selected,
  keyPrefix: 'studentFilter',
  anyLabel: AppLocalizations.of(context).studentsFilterAny,
);
