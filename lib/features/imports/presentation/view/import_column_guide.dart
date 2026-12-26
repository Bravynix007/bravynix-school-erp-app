import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/imports/domain/bulk_import.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// A column of the file: its name as the first row writes it, whether a row must fill it, and what goes there.
typedef ImportColumn = ({String name, bool required, String help});

/// The columns of the file of [kind], in the order of the sample (API design 10.8).
List<ImportColumn> importColumns(AppLocalizations l10n, ImportKind kind) => switch (kind) {
  ImportKind.students => [
    (name: 'Name', required: true, help: l10n.importColStudentName),
    (name: 'RollNumber', required: true, help: l10n.importColRollNumber),
    (name: 'Class', required: true, help: l10n.importColClass),
    (name: 'Section', required: true, help: l10n.importColSection),
    (name: 'GuardianName', required: true, help: l10n.importColGuardianName),
    (name: 'GuardianPhone', required: true, help: l10n.importColGuardianPhone),
    (name: 'GuardianEmail', required: false, help: l10n.importColGuardianEmail),
  ],
  ImportKind.staff => [
    (name: 'Name', required: true, help: l10n.importColStaffName),
    (name: 'Email', required: true, help: l10n.importColEmail),
    (name: 'Phone', required: true, help: l10n.importColPhone),
    (name: 'Category', required: true, help: l10n.importColCategory),
    (name: 'Designation', required: false, help: l10n.importColDesignation),
    (name: 'EmployeeID', required: false, help: l10n.importColEmployeeId),
    (name: 'Gender', required: false, help: l10n.importColGender),
    (name: 'JoiningDate', required: false, help: l10n.importColJoiningDate),
    (name: 'EmploymentType', required: false, help: l10n.importColEmploymentType),
  ],
};

/// What goes in each column of the file.
class ImportColumnGuide extends StatelessWidget {
  const new({required this.kind, super.key});

  final ImportKind kind;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(l10n.importGuideTitle, style: text.titleMedium)),
          for (final column in importColumns(l10n, kind)) ...[
            const Divider(height: AppSpacing.md),
            MergeSemantics(
              key: Key('import.column.${column.name}'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The chip goes under the name when the two do not fit side by side.
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppSpacing.xs,
                    children: [
                      // The name is what the first row of the file says, so it shrinks to fit and is never broken.
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(column.name, style: text.labelLarge),
                      ),
                      StatusChip(
                        label: column.required ? l10n.importRequired : l10n.importOptional,
                        tone: column.required ? StatusTone.info : StatusTone.neutral,
                      ),
                    ],
                  ),
                  Text(column.help, style: text.bodySmall),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
