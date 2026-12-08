import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/checklists/data/checklists_repository_impl.dart';
import 'package:bravynix_school_erp/features/checklists/domain/checklist.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/checklists.dart';
import '../../helpers/fake_http.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({ChecklistsRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: ChecklistsRepositoryImpl(api: api), adapter: adapter);
  }

  test('reads the cards with their progress and no points', () async {
    final (:repository, :adapter) = build(() => okReply([checklistJson(withItems: false)]));
    final cards = await repository.checklists();
    expect(adapter.paths, ['/v1/checklists']);
    expect(cards, [checklist(card: true)]);
    expect(cards.single.status, ChecklistStatus.inProgress);
  });

  test('reads status 2 as completed and 1 as in progress', () async {
    final (:repository, adapter: _) = build(() => okReply(checklistJson(status: 2)));
    expect((await repository.checklist('c1')).status, ChecklistStatus.completed);
    final (repository: other, adapter: _) = build(() => okReply(checklistJson()));
    expect((await other.checklist('c1')).status, ChecklistStatus.inProgress);
  });

  test('reads one checklist with its points, ticked ones carrying the time', () async {
    final (:repository, :adapter) = build(() => okReply(checklistJson()));
    final read = await repository.checklist('c/1');
    expect(adapter.requests.single.uri.path, '/v1/checklists/c%2F1');
    expect(read.items.map((item) => item.isDone), [false, true]);
    expect(read.items.last.doneAt, DateTime.utc(2026, 12, 2, 5));
  });

  test('adds a checklist with its title and points trimmed', () async {
    final (:repository, :adapter) = build(() => okReply(checklistJson(), status: 201));
    await repository.create(title: ' Sports day ', items: [' Print the circular ', 'Book the ground']);
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.data, {
      'title': 'Sports day',
      'items': ['Print the circular', 'Book the ground'],
    });
  });

  test('renames with only the title', () async {
    final (:repository, :adapter) = build(() => okReply(checklistJson()));
    await repository.rename('c1', ' New name ');
    expect(adapter.requests.single.method, 'PATCH');
    expect(adapter.requests.single.data, {'title': 'New name'});
  });

  test('adds, ticks and removes a point, and ticks them all', () async {
    final (:repository, :adapter) = build(() => okReply(checklistJson()));
    await repository.addItem('c1', ' Call the vendor ');
    await repository.setDone('c1', 'p1', done: true);
    await repository.removeItem('c1', 'p1');
    await repository.markAllDone('c1');
    expect(
      [for (final request in adapter.requests) '${request.method} ${request.uri.path}'],
      [
        'POST /v1/checklists/c1/items',
        'PATCH /v1/checklists/c1/items/p1',
        'DELETE /v1/checklists/c1/items/p1',
        'POST /v1/checklists/c1/mark-all-done',
      ],
    );
    expect(adapter.requests[0].data, {'text': 'Call the vendor'});
    expect(adapter.requests[1].data, {'isDone': true});
  });

  test('deletes a checklist with DELETE', () async {
    final (:repository, :adapter) = build(() => okReply({'id': 'c1'}));
    await repository.delete('c1');
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.paths, ['/v1/checklists/c1']);
  });
}
