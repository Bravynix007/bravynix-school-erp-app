import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/api_envelope.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/notifications/data/notification_models.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notifications_repository.dart';

class NotificationsRepositoryImpl implements NotificationsRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<InboxPage> inbox(InboxTab tab, {String? cursor}) async {
    final answer = await _api.request(
      APIEndpoint.notifications,
      query: {'tab': tab.code, 'cursor': cursor},
      parse: NotificationModels.items,
    );
    final meta = answer.meta;
    return InboxPage(answer.data, nextCursor: meta is CursorPage && meta.hasMore ? meta.nextCursor : null);
  }

  @override
  Future<int> unreadCount() => _api.data(APIEndpoint.notificationsUnreadCount, parse: NotificationModels.count);

  @override
  Future<InboxItem> markRead(String id) => _api.data(
    APIEndpoint.notificationRead(id),
    method: HttpMethod.post,
    parse: NotificationModels.item,
  );

  @override
  Future<void> markAllRead({InboxTab? tab}) => _api.data(
    APIEndpoint.notificationsReadAll,
    method: HttpMethod.post,
    query: {'tab': tab?.code},
    parse: (_) {},
  );

  @override
  Future<void> clear({InboxTab? tab}) => _api.data(
    APIEndpoint.notifications,
    method: HttpMethod.delete,
    query: {'tab': tab?.code},
    parse: (_) {},
  );

  @override
  Future<NotificationPreferences> preferences() =>
      _api.data(APIEndpoint.meNotificationPreferences, parse: NotificationModels.preferences);

  @override
  Future<NotificationPreferences> setPush(NotificationCategory category, {required bool enabled}) => _api.data(
    APIEndpoint.meNotificationPreferences,
    method: HttpMethod.put,
    body: {
      'categories': [
        {'category': category.code, 'pushEnabled': enabled},
      ],
    },
    parse: NotificationModels.preferences,
  );
}
