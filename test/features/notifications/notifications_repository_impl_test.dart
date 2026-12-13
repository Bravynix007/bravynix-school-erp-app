import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/notifications/data/notifications_repository_impl.dart';
import 'package:bravynix_school_erp/features/notifications/domain/inbox_item.dart';
import 'package:bravynix_school_erp/features/notifications/domain/notification_preferences.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/notifications.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({NotificationsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: NotificationsRepositoryImpl(api: api), adapter: adapter);
  }

  test('reads a tab of the inbox, with the cursor for the next page', () async {
    final (:repository, :adapter) = build(
      () => okReply(
        [
          inboxItemJson(target: {'type': 1, 'id': 'a1'}),
          inboxItemJson(id: 'n2', isRead: true, target: {'type': 99, 'id': 'x'}),
          inboxItemJson(id: 'n3', target: {'type': 2, 'id': 'd1', 'date': '2026-11-21'}),
          inboxItemJson(id: 'n4', target: {'type': 9, 'id': 'm1'}),
          inboxItemJson(id: 'n5', target: {'type': 5, 'id': 'pub1'}),
          inboxItemJson(id: 'n6', category: 5, target: {'type': 6, 'id': 'fa1'}),
          inboxItemJson(id: 'n7', category: 5, target: {'type': 7, 'id': 'fr1'}),
        ],
        meta: {'limit': 20, 'nextCursor': 'c2', 'hasMore': true},
      ),
    );
    final page = await repository.inbox(InboxTab.allStudents, cursor: 'c1');
    expect(adapter.requests.single.uri.queryParameters, {'tab': '4', 'cursor': 'c1'});
    expect(page.nextCursor, 'c2');
    expect(page.items.first.target, const NotificationTarget(type: NotificationTargetType.attendance, id: 'a1'));
    expect(page.items.first.category, NotificationCategory.attendance);
    expect(page.items.first.senderDisplayName, 'Green Valley School');
    expect(page.items[1].isRead, isTrue);
    // A target this app version does not know cannot be opened.
    expect(page.items[1].target, isNull);
    // A diary entry says which day it is for, so the notice opens that day.
    expect(
      page.items[2].target,
      const NotificationTarget(type: NotificationTargetType.diary, id: 'd1', day: '2026-11-21'),
    );
    // Marks submitted or changed names the sheet.
    expect(page.items[3].target, const NotificationTarget(type: NotificationTargetType.marksSheet, id: 'm1'));
    // A published result names the publication.
    expect(page.items[4].target, const NotificationTarget(type: NotificationTargetType.result, id: 'pub1'));
    // A fee reminder names the fee account, a payment recorded the receipt; both are in the Fees category.
    expect(page.items[5].target, const NotificationTarget(type: NotificationTargetType.feeAccount, id: 'fa1'));
    expect(page.items[6].target, const NotificationTarget(type: NotificationTargetType.receipt, id: 'fr1'));
    expect(page.items[5].category, NotificationCategory.fees);
  });

  test('the last page has no cursor', () async {
    final (:repository, adapter: _) = build(
      () => okReply([inboxItemJson()], meta: {'limit': 20, 'nextCursor': null, 'hasMore': false}),
    );
    final page = await repository.inbox(InboxTab.onlyForYou);
    expect(page.hasMore, isFalse);
  });

  test('a cursor sent with hasMore false is not followed', () async {
    final (:repository, adapter: _) = build(
      () => okReply([inboxItemJson()], meta: {'limit': 20, 'nextCursor': 'c9', 'hasMore': false}),
    );
    final page = await repository.inbox(InboxTab.onlyForYou);
    expect(page.nextCursor, isNull);
    expect(page.hasMore, isFalse);
  });

  test('reads the child and the Institution a notice is about', () async {
    final (:repository, adapter: _) = build(() => okReply([inboxItemJson()]));
    final item = (await repository.inbox(InboxTab.onlyForYou)).items.single;
    expect(item.studentId, 's1');
    expect(item.institutionId, 'i1');
  });

  test('reads the unread count', () async {
    final (:repository, :adapter) = build(() => okReply({'count': 7}));
    expect(await repository.unreadCount(), 7);
    expect(adapter.paths, ['/v1/notifications/unread-count']);
  });

  test('marks one read, encoding its ID, and answers the item', () async {
    final (:repository, :adapter) = build(() => okReply(inboxItemJson(id: 'a/b', isRead: true)));
    final read = await repository.markRead('a/b');
    expect(read.isRead, isTrue);
    expect(adapter.paths, ['/v1/notifications/a%2Fb/read']);
    expect(adapter.requests.single.method, 'POST');
  });

  test('marks a tab read, or every tab when none is named', () async {
    final (:repository, :adapter) = build(() => okReply({'updated': 3}));
    await repository.markAllRead(tab: InboxTab.all);
    await repository.markAllRead();
    expect(adapter.requests.map((request) => request.uri.toString()), [
      'http://api.test/v1/notifications/read-all?tab=2',
      'http://api.test/v1/notifications/read-all',
    ]);
  });

  test('clears a tab with DELETE', () async {
    final (:repository, :adapter) = build(() => okReply({'deleted': 3}));
    await repository.clear(tab: InboxTab.onlyForYou);
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.requests.single.uri.queryParameters, {'tab': '1'});
  });

  test('reads the push settings, a category the server leaves out being on', () async {
    final (:repository, :adapter) = build(
      () => okReply({
        'categories': [
          {'category': 1, 'pushEnabled': false},
          {'category': 8, 'pushEnabled': true},
        ],
      }),
    );
    final preferences = await repository.preferences();
    expect(adapter.paths, ['/v1/me/notification-preferences']);
    expect(preferences.pushEnabled(NotificationCategory.attendance), isFalse);
    expect(preferences.pushEnabled(NotificationCategory.announcement), isTrue);
    expect(preferences.pushEnabled(NotificationCategory.fees), isTrue);
  });

  test('an entry that does not say pushEnabled is on, as a category never changed is', () async {
    final (:repository, adapter: _) = build(
      () => okReply({
        'categories': [
          {'category': 2},
        ],
      }),
    );
    expect((await repository.preferences()).pushEnabled(NotificationCategory.diary), isTrue);
  });

  test('switches one category with PUT and answers every setting', () async {
    final (:repository, :adapter) = build(
      () => okReply({
        'categories': [
          {'category': 5, 'pushEnabled': false},
        ],
      }),
    );
    final preferences = await repository.setPush(NotificationCategory.fees, enabled: false);
    final request = adapter.requests.single;
    expect(request.method, 'PUT');
    expect(request.data, {
      'categories': [
        {'category': 5, 'pushEnabled': false},
      ],
    });
    expect(preferences, const NotificationPreferences({NotificationCategory.fees: false}));
  });

  test(
    'a notice of a platform due, an announcement, the overdue list and a follow-up that is due names its target',
    () async {
      final (:repository, adapter: _) = build(
        () => okReply([
          inboxItemJson(id: 'p1', category: 10, target: {'type': 11, 'id': 'due1'}),
          inboxItemJson(id: 'p2', category: 8, target: {'type': 12, 'id': 'ann1'}),
          inboxItemJson(id: 'p3', category: 5, target: {'type': 13, 'id': 'ins1'}),
          inboxItemJson(id: 'p4', category: 6, target: {'type': 8, 'id': 'enq1'}),
        ]),
      );
      final page = await repository.inbox(InboxTab.onlyForYou);
      expect(page.items.map((item) => item.target?.type), [
        NotificationTargetType.platformDue,
        NotificationTargetType.announcement,
        NotificationTargetType.institutionFees,
        NotificationTargetType.enquiry,
      ]);
      expect(page.items.last.target?.id, 'enq1');
      expect(page.items.map((item) => item.category), [
        NotificationCategory.platformDue,
        NotificationCategory.announcement,
        NotificationCategory.fees,
        NotificationCategory.admission,
      ]);
    },
  );
}
