import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/widgets/app_card.dart';
import 'package:bravynix_school_erp/core/widgets/app_switch_tile.dart';
import 'package:bravynix_school_erp/core/widgets/app_top_bar.dart';
import 'package:bravynix_school_erp/core/widgets/inline_message.dart';
import 'package:bravynix_school_erp/core/widgets/skeleton.dart';
import 'package:bravynix_school_erp/core/widgets/state_panel.dart';
import 'package:bravynix_school_erp/features/auth/presentation/role/view/role_error_text.dart';
import 'package:bravynix_school_erp/features/auth/presentation/session/session_bloc.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';
import 'package:bravynix_school_erp/features/notifications/presentation/bloc/notification_settings_bloc.dart';
import 'package:bravynix_school_erp/features/push/domain/push_messaging.dart';
import 'package:bravynix_school_erp/features/push/domain/push_registrar.dart';
import 'package:bravynix_school_erp/features/push/presentation/bloc/phone_alerts_bloc.dart';
import 'package:bravynix_school_erp/features/push/presentation/view/phone_alerts_notice.dart';
import 'package:bravynix_school_erp/l10n/gen/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

/// Notification settings (PRD 10, ME-05, ME-06): a switch for each category the active role can receive. A category
/// switched off sends no push; its notices are still in the inbox.
class NotificationSettingsPage extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) =>
            NotificationSettingsBloc(getIt<NotificationsRepository>())..add(const NotificationSettingsRequested()),
      ),
      BlocProvider(
        create: (_) => PhoneAlertsBloc(getIt<PushMessaging>(), getIt<PushRegistrar>())..add(const PhoneAlertsChecked()),
      ),
    ],
    child: NotificationSettingsView(
      categories: NotificationCategory.receivedBy(context.read<SessionBloc>().state.activeRole),
    ),
  );
}

class NotificationSettingsView extends StatelessWidget {
  const new({required this.categories, super.key});

  final List<NotificationCategory> categories;

  static String title(AppLocalizations l10n, NotificationCategory category) => switch (category) {
    NotificationCategory.attendance => l10n.notificationCategoryAttendance,
    NotificationCategory.diary => l10n.notificationCategoryDiary,
    NotificationCategory.event => l10n.notificationCategoryEvent,
    NotificationCategory.exam => l10n.notificationCategoryExam,
    NotificationCategory.fees => l10n.notificationCategoryFees,
    NotificationCategory.admission => l10n.notificationCategoryAdmission,
    NotificationCategory.marksSheet => l10n.notificationCategoryMarksSheet,
    NotificationCategory.announcement => l10n.notificationCategoryAnnouncement,
    NotificationCategory.aiReport => l10n.notificationCategoryAiReport,
    NotificationCategory.platformDue => l10n.notificationCategoryPlatformDue,
    NotificationCategory.other => '',
  };

  static String detail(AppLocalizations l10n, NotificationCategory category) => switch (category) {
    NotificationCategory.attendance => l10n.notificationCategoryAttendanceDetail,
    NotificationCategory.diary => l10n.notificationCategoryDiaryDetail,
    NotificationCategory.event => l10n.notificationCategoryEventDetail,
    NotificationCategory.exam => l10n.notificationCategoryExamDetail,
    NotificationCategory.fees => l10n.notificationCategoryFeesDetail,
    NotificationCategory.admission => l10n.notificationCategoryAdmissionDetail,
    NotificationCategory.marksSheet => l10n.notificationCategoryMarksSheetDetail,
    NotificationCategory.announcement => l10n.notificationCategoryAnnouncementDetail,
    NotificationCategory.aiReport => l10n.notificationCategoryAiReportDetail,
    NotificationCategory.platformDue => l10n.notificationCategoryPlatformDueDetail,
    NotificationCategory.other => '',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: Column(
        children: [
          AppTopBar(title: l10n.notificationSettingsTitle, onBack: () => context.pop(), backTooltip: l10n.back),
          Expanded(
            child: BlocBuilder<NotificationSettingsBloc, NotificationSettingsState>(
              builder: (context, state) => switch (state) {
                NotificationSettingsLoading() => SkeletonCards(
                  semanticLabel: l10n.loading,
                  heights: const [72, 72, 72],
                ),
                NotificationSettingsFailed(:final failure) => StatePanel.error(
                  key: const Key('notificationSettings.failed'),
                  title: apiErrorText(l10n, failure, notFound: l10n.errorGeneric),
                  actionLabel: l10n.retry,
                  onAction: () => context.read<NotificationSettingsBloc>().add(const NotificationSettingsRequested()),
                ),
                final NotificationSettingsLoaded loaded => _Settings(state: loaded, categories: categories),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Settings extends StatelessWidget {
  const new({required this.state, required this.categories});

  final NotificationSettingsLoaded state;
  final List<NotificationCategory> categories;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bloc = context.read<NotificationSettingsBloc>();
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.screenMargin),
      children: [
        const PhoneAlertsNotice(),
        Text(l10n.notificationSettingsIntro, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: AppSpacing.sm),
        if (state.actionFailure case final failure?) ...[
          InlineMessage.error(
            apiErrorText(l10n, failure, notFound: l10n.errorGeneric),
            key: const Key('notificationSettings.actionFailed'),
          ),
          const SizedBox(height: AppSpacing.sm),
        ],
        AppCard(
          child: Column(
            children: [
              for (final category in categories)
                AppSwitchTile(
                  key: ValueKey('notificationSettings.${category.code}'),
                  title: NotificationSettingsView.title(l10n, category),
                  subtitle: NotificationSettingsView.detail(l10n, category),
                  value: state.preferences.pushEnabled(category),
                  onChanged: state.saving == null
                      ? (enabled) => bloc.add(NotificationSettingsToggled(category, enabled: enabled))
                      : null,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
