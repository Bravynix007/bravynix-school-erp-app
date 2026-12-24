import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/files/domain/file_opening.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';

/// The API answered 426 APP_UPDATE_REQUIRED (API design 5.2). Nothing else
/// works until the app is updated, so there is no way back.
class UpdateRequiredPage extends StatelessWidget {
  const new({this.downloadUrl, super.key});

  /// Where the current build is downloaded from, as the answer named it (`data.storeUrl`).
  final String? downloadUrl;

  Future<void> _download(BuildContext context, Uri url) async {
    final l10n = AppLocalizations.of(context);
    final opened = await getIt<FileOpening>().open(url);
    if (!opened && context.mounted) {
      AppSnackbar.show(context, message: l10n.updateRequiredOpenFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final url = Uri.tryParse(downloadUrl ?? '');
    final canDownload = url != null && url.isScheme('https');
    return PopScope(
      canPop: false,
      child: Scaffold(
        body: SafeArea(
          // The panel leaves the side margin to its page once the text is large.
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin),
            child: StatePanel(
              icon: Icons.system_update_outlined,
              title: l10n.updateRequiredTitle,
              message: l10n.updateRequiredBody,
              actionLabel: canDownload ? l10n.updateRequiredAction : null,
              onAction: canDownload ? () => _download(context, url) : null,
            ),
          ),
        ),
      ),
    );
  }
}
