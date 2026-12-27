import 'dart:typed_data';

import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/files/presentation/view/file_viewer_page.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The sample receipt of FEE-18 over the whole screen, to pinch and zoom. It is not a stored file, so there is nothing
/// to download: the cross closes it.
class FeeReceiptPreviewPage extends StatelessWidget {
  const new({required this.pdf, this.pdfPages = phonePdfPages, super.key});

  final Uint8List pdf;

  /// The phone's own PDF renderer; a test gives its own, as no renderer runs in a test.
  final PdfPagesBuilder pdfPages;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(
            title: l10n.feeReceiptPreviewTitle,
            onBack: () => context.pop(),
            backTooltip: l10n.fileViewerClose,
            backIcon: Icons.close,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.screenMargin, 0, AppSpacing.screenMargin, AppSpacing.xs),
            child: InlineMessage.info(l10n.feeReceiptPreviewNote),
          ),
          Expanded(
            child: ColoredBox(
              color: AppColors.sunken,
              child: pdfPages(
                pdf,
                StatePanel.error(key: const Key('feeReceiptPreview.failed'), title: l10n.feeReceiptPreviewFailed),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
