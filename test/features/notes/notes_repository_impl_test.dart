import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/notes/data/notes_repository_impl.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/notes.dart';

void main() {
  const config = AppConfig(flavor: Flavor.dev, apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  ({NotesRepositoryImpl repository, FakeHttpAdapter adapter}) build(FakeReply Function() reply) {
    final adapter = FakeHttpAdapter((_) async => reply());
    final api = createApiClient(
      config: config,
      device: device,
      tokens: InMemoryTokenStorage(const AuthTokens(accessToken: 'a1', refreshToken: 'r1')),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    );
    return (repository: NotesRepositoryImpl(api: api), adapter: adapter);
  }

  test('reads the notes, a note with no title having none', () async {
    final (:repository, :adapter) = build(
      () => okReply([noteJson(isPinned: true), noteJson(id: 'n2', title: null)]),
    );
    final notes = await repository.notes();
    expect(adapter.paths, ['/v1/notes']);
    expect(notes, [note(isPinned: true), note(id: 'n2', title: null)]);
  });

  test('adds a note, leaving out a title that is only spaces', () async {
    final (:repository, :adapter) = build(() => okReply(noteJson(), status: 201));
    await repository.create(content: '  Bring the progress cards. ', title: '   ');
    await repository.create(content: 'x', title: ' Parent meeting ');
    expect(adapter.requests[0].method, 'POST');
    expect(adapter.requests[0].data, {'content': 'Bring the progress cards.'});
    expect(adapter.requests[1].data, {'title': 'Parent meeting', 'content': 'x'});
  });

  test('changes a note, sending a null title to take it away', () async {
    final (:repository, :adapter) = build(() => okReply(noteJson()));
    await repository.change('n/1', content: ' text ', title: '');
    final request = adapter.requests.single;
    expect(request.method, 'PATCH');
    expect(request.uri.path, '/v1/notes/n%2F1');
    expect(request.data, {'title': null, 'content': 'text'});
  });

  test('pins and unpins with only the pin', () async {
    final (:repository, :adapter) = build(() => okReply(noteJson(isPinned: true)));
    final pinned = await repository.pin('n1', pinned: true);
    expect(pinned.isPinned, isTrue);
    expect(adapter.requests.single.data, {'isPinned': true});
  });

  test('deletes a note with DELETE', () async {
    final (:repository, :adapter) = build(() => okReply({'id': 'n1'}));
    await repository.delete('n1');
    expect(adapter.requests.single.method, 'DELETE');
    expect(adapter.paths, ['/v1/notes/n1']);
  });
}
