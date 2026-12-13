import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/key_value_row.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/audit/presentation/view/audit_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// One entry in full: who, what, when, the record, and what each field held before and after.
Future<void> showAuditEntry(BuildContext context, AuditEntry entry) => showAppBottomSheet<void>(
  context: context,
  title: AppLocalizations.of(context).auditDetailTitle,
  builder: (_) => AuditEntryDetail(entry: entry),
);

class AuditEntryDetail extends StatelessWidget {
  const new({required this.entry, super.key});

  final AuditEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final before = entry.oldValues ?? const <String, Object?>{};
    final after = entry.newValues ?? const <String, Object?>{};
    // Every field either side names, in the order the API gave them, the fields of the old values first.
    final fields = <String>{...before.keys, ...after.keys};
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          KeyValueRow(label: l10n.auditDetailAction, value: '${AuditText.action(entry.action)} (${entry.action})'),
          KeyValueRow(
            label: l10n.auditDetailBy,
            value: entry.actor.viaSupportAccess
                ? l10n.auditViaSupportBy(AuditText.actor(l10n, entry.actor))
                : AuditText.actor(l10n, entry.actor),
          ),
          KeyValueRow(label: l10n.auditDetailWhen, value: Formatters.instant(entry.createdAt)),
          KeyValueRow(label: l10n.auditDetailOutcome, value: AuditText.outcome(l10n, entry.outcome)),
          if (entry.entityType != null || entry.entityId != null)
            KeyValueRow(
              label: l10n.auditDetailRecord,
              value: [?entry.entityType, ?entry.entityId].join(' '),
              mono: entry.entityId != null,
            ),
          if (entry.reason case final reason?) KeyValueRow(label: l10n.auditDetailReason, value: reason),
          if (entry.requestId case final request?)
            KeyValueRow(label: l10n.auditDetailRequest, value: request, mono: true),
          const SizedBox(height: AppSpacing.md),
          Semantics(header: true, child: Text(l10n.auditChanges, style: text.titleMedium)),
          const SizedBox(height: AppSpacing.xs),
          if (fields.isEmpty)
            Text(l10n.auditNoValues, style: text.bodyMedium)
          else
            for (final field in fields)
              Padding(
                key: ValueKey('audit.field.$field'),
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(field, style: text.titleSmall),
                    if (before.containsKey(field))
                      Text(l10n.auditBefore(AuditText.value(l10n, before[field])), style: text.bodyMedium),
                    if (after.containsKey(field))
                      Text(l10n.auditAfter(AuditText.value(l10n, after[field])), style: text.bodyMedium),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}
