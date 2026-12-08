import 'dart:async';

import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/app/router/app_routes.dart';
import 'package:bravynix_school_erp/core/format/formatters.dart';
import 'package:bravynix_school_erp/core/theme/app_colors.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_dialog.dart';
import 'package:bravynix_school_erp/core/widgets/app_icon_button.dart';
import 'package:bravynix_school_erp/core/widgets/app_snackbar.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/core/widgets/status_chip.dart';
import 'package:bravynix_school_erp/core/widgets/text_measure.dart';
import 'package:bravynix_school_erp/features/ads/domain/ad_banner.dart';
import 'package:bravynix_school_erp/features/ads/domain/ads_repository.dart';
import 'package:bravynix_school_erp/features/ads/presentation/bloc/ads_bloc.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_error_text.dart';
import 'package:bravynix_school_erp/features/ads/presentation/view/ad_text.dart';
import 'package:bravynix_school_erp/features/events/presentation/view/event_text.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// "Advertisements" (PRD 7.14): the banners of the home carousel an Owner or an Admin keeps, with a preview of each, and
/// Edit, Copy image link and Remove.
class AdsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => AdsBloc(getIt<AdsRepository>())..add(const AdsRequested()),
    child: const AdsView(),
  );
}

class AdsView extends StatelessWidget {
  const new({super.key});

  /// Opens the form for a new banner, or for [banner], and reads the list again when it saved one.
  static Future<void> _form(BuildContext context, {AdBanner? banner}) async {
    final bloc = context.read<AdsBloc>();
    final saved = await context.push<bool>(AppRoutes.adForm, extra: banner);
    if (saved ?? false) bloc.add(const AdsRequested());
  }

  static Future<void> _confirmRemove(BuildContext context, AdBanner banner) async {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<AdsBloc>();
    final confirmed = await showConfirmDialog(
      context: context,
      title: l10n.adDeleteTitle,
      message: l10n.adDeleteMessage,
      confirmLabel: l10n.adDeleteConfirm,
      cancelLabel: l10n.cancel,
      destructive: true,
      icon: Icons.delete_outline,
    );
    if (confirmed ?? false) bloc.add(AdRemoveConfirmed(banner.id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<AdsBloc>();
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.adsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.screenMargin, vertical: AppSpacing.xs),
            child: LayoutBuilder(
              // The room the label has, so a long word is drawn smaller at the largest text sizes, not broken.
              builder: (context, constraints) => AppButton(
                key: const Key('ads.add'),
                label: l10n.adsAdd,
                icon: Icons.add,
                variant: AppButtonVariant.secondary,
                labelRoom: constraints.maxWidth - 2 * AppSpacing.md - 20 - AppSpacing.xs,
                onPressed: () => unawaited(_form(context)),
              ),
            ),
          ),
          Expanded(
            child: BlocConsumer<AdsBloc, AdsState>(
              listenWhen: (previous, current) =>
                  previous is AdsLoaded &&
                  previous.busy &&
                  current is AdsLoaded &&
                  !current.busy &&
                  current.failure == null,
              listener: (context, _) =>
                  AppSnackbar.show(context, message: l10n.adDeleted, kind: AppSnackbarKind.success),
              builder: (context, state) => switch (state) {
                AdsLoading() => SkeletonCards(semanticLabel: l10n.loading, heights: const [200, 200]),
                AdsFailed(:final failure) when failure.code == 'FORBIDDEN' => StatePanel.forbidden(
                  key: const Key('ads.forbidden'),
                  title: adErrorText(l10n, failure),
                ),
                AdsFailed(:final failure) => StatePanel.error(
                  key: const Key('ads.failed'),
                  title: adErrorText(l10n, failure),
                  actionLabel: l10n.retry,
                  onAction: () => bloc.add(const AdsRequested()),
                ),
                AdsLoaded(:final banners) when banners.isEmpty => StatePanel.empty(
                  key: const Key('ads.empty'),
                  title: l10n.adsEmptyTitle,
                  message: l10n.adsEmptyMessage,
                ),
                AdsLoaded(:final banners, :final busy, :final failure) => ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.screenMargin,
                    0,
                    AppSpacing.screenMargin,
                    AppSpacing.screenMargin,
                  ),
                  children: [
                    if (failure != null) ...[
                      InlineMessage.error(adErrorText(l10n, failure), key: const Key('ads.error')),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                    for (final banner in banners) ...[
                      _BannerCard(
                        banner: banner,
                        busy: busy,
                        onEdit: () => unawaited(_form(context, banner: banner)),
                        onRemove: () => unawaited(_confirmRemove(context, banner)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                    ],
                  ],
                ),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const new({required this.banner, required this.busy, required this.onEdit, required this.onRemove});

  final AdBanner banner;
  final bool busy;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dates = l10n.adDates(
      Formatters.schoolDate(Formatters.isoDay(banner.startDate)),
      Formatters.schoolDate(Formatters.isoDay(banner.endDate)),
    );
    return AppCard(
      key: ValueKey('ads.item.${banner.id}'),
      child: LayoutBuilder(
        // A word wider than the line is shrunk to fit it rather than broken in half.
        builder: (context, constraints) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.sm),
              child: AspectRatio(
                aspectRatio: 16 / 7,
                child: Image.network(
                  banner.imageUrl,
                  fit: BoxFit.cover,
                  semanticLabel: l10n.adPictureLabel(banner.title),
                  errorBuilder: (_, _, _) => const ColoredBox(
                    color: AppColors.sunken,
                    child: Center(child: ExcludeSemantics(child: Icon(Icons.image_not_supported_outlined))),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              banner.title,
              style: text.titleSmall,
              textScaler: fitWordScaler(context, banner.title, text.titleSmall, constraints.maxWidth),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusChip(
                  label: banner.isLive ? l10n.adLive : l10n.adNotLive,
                  tone: banner.isLive ? StatusTone.success : StatusTone.neutral,
                ),
                Text(EventText.scope(l10n, banner.scope), style: text.bodySmall),
                Text(AdText.audience(l10n, banner.audience), style: text.bodySmall),
              ],
            ),
            const SizedBox(height: AppSpacing.xxs),
            Text(
              dates,
              style: text.bodySmall,
              textScaler: fitWordScaler(context, dates, text.bodySmall, constraints.maxWidth),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                AppIconButton(
                  key: ValueKey('ads.copy.${banner.id}'),
                  icon: Icons.link,
                  tooltip: l10n.adCopyLink,
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: banner.imageUrl));
                    if (context.mounted) {
                      AppSnackbar.show(context, message: l10n.adLinkCopied, kind: AppSnackbarKind.success);
                    }
                  },
                ),
                if (banner.canEdit) ...[
                  AppIconButton(
                    key: ValueKey('ads.edit.${banner.id}'),
                    icon: Icons.edit_outlined,
                    tooltip: l10n.adEdit,
                    onPressed: busy ? null : onEdit,
                  ),
                  AppIconButton(
                    key: ValueKey('ads.delete.${banner.id}'),
                    icon: Icons.delete_outline,
                    tooltip: l10n.adDelete,
                    onPressed: busy ? null : onRemove,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
