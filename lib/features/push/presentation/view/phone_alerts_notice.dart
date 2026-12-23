import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/features/push/presentation/bloc/phone_alerts_bloc.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Says when the phone holds the app's alerts back, with the way to turn them on; nothing otherwise. The
/// [PhoneAlertsBloc] comes from the context, and is asked again each time the person comes back to the app.
class PhoneAlertsNotice extends StatefulWidget {
  const new({super.key});

  @override
  State<PhoneAlertsNotice> createState() => _PhoneAlertsNoticeState();
}

class _PhoneAlertsNoticeState extends State<PhoneAlertsNotice> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => context.read<PhoneAlertsBloc>().add(const PhoneAlertsChecked()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocBuilder<PhoneAlertsBloc, PhoneAlertsState>(
      builder: (context, state) => switch (state) {
        PhoneAlertsAllowed() => const SizedBox.shrink(),
        PhoneAlertsRefused() => Padding(
          padding: const EdgeInsets.only(bottom: AppSpacing.sm),
          child: InlineMessage.warning(
            l10n.notificationSettingsAlertsOff,
            key: const Key('notificationSettings.alertsOff'),
            actionLabel: PhoneSettings.available ? l10n.openSettings : null,
            onAction: PhoneSettings.available ? () => unawaited(getIt<PhoneSettings>().open()) : null,
          ),
        ),
      },
    );
  }
}
