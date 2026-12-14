import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_bottom_sheet.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_text_field.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/selection_tile.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_report_bloc.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_chat_error_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// What came of the sheet: the report went to BravyNix, or the answer had been reported before.
enum AiReportOutcome { sent, alreadyReported }

/// "Report this answer": a reason (Wrong answer, Suspicious or unsafe, Other) and a comment, which "Other" needs
/// (PRD 7.15, API design 10.25). Answers the outcome, or null when the sheet is closed without sending.
Future<AiReportOutcome?> showAiReportSheet(
  BuildContext context, {
  required String studentId,
  required String messageId,
}) {
  final l10n = AppLocalizations.of(context);
  return showAppBottomSheet<AiReportOutcome>(
    context: context,
    title: l10n.aiReportTitle,
    builder: (_) => BlocProvider(
      create: (_) => AiReportBloc(getIt<AiChatRepository>(), studentId: studentId, messageId: messageId),
      child: const _ReportForm(),
    ),
  );
}

String _reasonText(AppLocalizations l10n, AiReportReason reason) => switch (reason) {
  AiReportReason.wrongAnswer => l10n.aiReportWrong,
  AiReportReason.unsafe => l10n.aiReportUnsafe,
  AiReportReason.other => l10n.aiReportOther,
};

class _ReportForm extends StatefulWidget {
  const new();

  @override
  State<_ReportForm> createState() => _ReportFormState();
}

class _ReportFormState extends State<_ReportForm> {
  final _comment = TextEditingController();
  AiReportReason? _reason;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return BlocConsumer<AiReportBloc, AiReportState>(
      listener: (context, state) {
        if (state is AiReportDone) {
          Navigator.of(context).pop(state.alreadyReported ? AiReportOutcome.alreadyReported : AiReportOutcome.sent);
        }
      },
      builder: (context, state) {
        final sending = state is AiReportSending;
        final failure = state is AiReportEditing ? state.failure : null;
        final commentMissing = failure?.fieldErrors.any((error) => error.field == 'comment') ?? false;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.aiReportQuestion, style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.xs),
            for (final reason in AiReportReason.values)
              AppRadioTile<AiReportReason>(
                key: Key('aiReport.${reason.name}'),
                title: _reasonText(l10n, reason),
                value: reason,
                groupValue: _reason,
                onChanged: sending ? null : (value) => setState(() => _reason = value),
              ),
            const SizedBox(height: AppSpacing.xs),
            AppTextField(
              key: const Key('aiReport.comment'),
              label: l10n.aiReportComment,
              controller: _comment,
              enabled: !sending,
              required: _reason == AiReportReason.other,
              requiredLabel: l10n.fieldRequired,
              maxLines: 4,
              inputFormatters: [LengthLimitingTextInputFormatter(1000)],
              error: commentMissing ? l10n.aiReportCommentMissing : null,
            ),
            if (failure != null && !commentMissing) ...[
              const SizedBox(height: AppSpacing.sm),
              InlineMessage.error(aiReportErrorText(l10n, failure), key: const Key('aiReport.error')),
            ],
            const SizedBox(height: AppSpacing.md),
            AppButton(
              key: const Key('aiReport.send'),
              label: l10n.aiReportSend,
              loading: sending,
              onPressed: _reason == null || sending
                  ? null
                  : () => context.read<AiReportBloc>().add(AiReportSubmitted(reason: _reason!, comment: _comment.text)),
            ),
            const SizedBox(height: AppSpacing.xs),
            AppButton(
              key: const Key('aiReport.cancel'),
              label: l10n.cancel,
              variant: AppButtonVariant.text,
              onPressed: sending ? null : () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }
}
