import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/files/domain/file_picking.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// Why the phone would not give a photo or a file. A refused permission offers the way to turn it on.
class FilePickFailureMessage extends StatelessWidget {
  const new(this.failure, {super.key});

  final FilePickFailure failure;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canAllow = failure.refused && PhoneSettings.available;
    return InlineMessage.error(
      filePickFailureText(l10n, failure),
      actionLabel: canAllow ? l10n.openSettings : null,
      onAction: canAllow ? () => unawaited(getIt<PhoneSettings>().open()) : null,
    );
  }
}
