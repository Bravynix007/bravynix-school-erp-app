import 'dart:convert';

import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/features/audit/domain/audit_entry.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/role_titles.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';

/// The words of an audit entry in the app's language.
abstract final class AuditText {
  /// `student.create` → "Student create": the API's action is `area.verb`, which has no sentence of its own.
  static String action(String code) {
    final words = code.replaceAll(RegExp('[._]'), ' ');
    return words.isEmpty ? words : words[0].toUpperCase() + words.substring(1);
  }

  static String outcome(AppLocalizations l10n, AuditOutcome outcome) => switch (outcome) {
    AuditOutcome.success => l10n.auditOutcomeSuccess,
    AuditOutcome.denied => l10n.auditOutcomeDenied,
    AuditOutcome.failed => l10n.auditOutcomeFailed,
  };

  static StatusTone tone(AuditOutcome outcome) => switch (outcome) {
    AuditOutcome.success => StatusTone.success,
    AuditOutcome.denied => StatusTone.warning,
    AuditOutcome.failed => StatusTone.error,
  };

  /// The person, and their role when the API names one.
  static String actor(AppLocalizations l10n, AuditActor actor) {
    final role = RoleCode.fromCode(actor.roleCode);
    final name = actor.displayName ?? (actor.userId == null ? l10n.auditSystemActor : l10n.auditUnnamedActor);
    return role == null ? name : l10n.auditByActor(name, roleTitle(l10n, role));
  }

  /// A value of a record as one line: text and numbers as they are, a list or an object as compact JSON.
  static String value(AppLocalizations l10n, Object? value) => switch (value) {
    null => l10n.auditEmptyValue,
    final String text when text.isEmpty => l10n.auditEmptyValue,
    final String text => text,
    num() || bool() => '$value',
    _ => jsonEncode(value),
  };
}
