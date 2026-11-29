import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/selection_tile.dart';
import 'package:flutter/material.dart';

/// Opens a sheet to choose one of [options] (ID and name), for a filter or a picker. With [anyLabel] ("Any") the sheet
/// also offers no choice, which answers a null ID; without it a choice is always made. The answer holds the ID chosen;
/// a sheet dismissed without a choice answers null itself. Rows are keyed `<keyPrefix>.any` and
/// `<keyPrefix>.option.<id>`.
Future<({String? id})?> showChoiceSheet(
  BuildContext context, {
  required String title,
  required List<({String id, String name})> options,
  required String? selected,
  required String keyPrefix,
  String? anyLabel,
}) => showAppBottomSheet<({String? id})>(
  context: context,
  title: title,
  builder: (sheet) => Column(
    children: [
      if (anyLabel != null)
        AppRadioTile<String?>(
          key: Key('$keyPrefix.any'),
          title: anyLabel,
          value: null,
          groupValue: selected,
          onChanged: (_) => Navigator.of(sheet).pop((id: null)),
        ),
      for (final option in options)
        AppRadioTile<String?>(
          key: ValueKey('$keyPrefix.option.${option.id}'),
          title: option.name,
          value: option.id,
          groupValue: selected,
          onChanged: (_) => Navigator.of(sheet).pop((id: option.id)),
        ),
    ],
  ),
);
