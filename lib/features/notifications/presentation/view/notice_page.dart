import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// One notice read in full: what an announcement opens (PRD 10, "every notification opens the related screen"). An
/// announcement is one-way, so there is nothing to answer, only the text, who sent it and when.
class NoticePage extends StatelessWidget {
  const new({required this.item, super.key});

  final InboxItem item;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final sender = item.senderDisplayName;
    final when = Formatters.instant(item.createdAt);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.noticeTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.screenMargin),
              children: [
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.title, key: const Key('notice.title'), style: text.titleMedium),
                      const SizedBox(height: AppSpacing.xs),
                      Text(sender == null ? when : l10n.inboxFrom(sender, when), style: text.bodySmall),
                      if (item.body.isNotEmpty) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Text(item.body, key: const Key('notice.body'), style: text.bodyMedium),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
