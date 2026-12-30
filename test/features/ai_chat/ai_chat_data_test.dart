import 'package:bravynix_school_erp/app/config/app_config.dart';
import 'package:bravynix_school_erp/core/device/app_device.dart';
import 'package:bravynix_school_erp/core/network/api_events.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/network/dio_factory.dart';
import 'package:bravynix_school_erp/core/storage/token_storage.dart';
import 'package:bravynix_school_erp/features/ai_chat/data/ai_chat_repository_impl.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_http.dart';
import '../../helpers/sse_http.dart';

Map<String, Object?> _message(String id, String sender, String content) => {
  'id': id,
  'sender': sender,
  'content': content,
  'createdAt': '2026-12-14T09:00:00.000Z',
};

/// A message as the done event of AI-03 carries it: no `sender`, which the event's two keys say (API design 10.24).
Map<String, Object?> _doneMessage(String id, String content) => {
  'id': id,
  'content': content,
  'createdAt': '2026-12-14T09:00:00.000Z',
};

void main() {
  const config = AppConfig(apiBaseUrl: 'http://api.test/v1');
  const device = AppDevice(platform: DevicePlatform.android, appVersion: '1.4.2');

  AiChatRepositoryImpl repositoryWith(HttpClientAdapter adapter, {TokenStorage? tokens}) => AiChatRepositoryImpl(
    api: createApiClient(
      config: config,
      device: device,
      tokens: tokens ?? InMemoryTokenStorage(),
      events: ApiEvents(),
      language: () => 'en',
      adapter: adapter,
    ),
  );

  test("reads today's chat of a child and the suggestions", () async {
    final adapter = FakeHttpAdapter((options) async {
      if (options.uri.path.endsWith('suggestions')) {
        return okReply({
          'suggestions': ['How is attendance?', 'Explain fractions'],
        });
      }
      return okReply({
        'date': '2026-12-14',
        'messages': [_message('m1', 'user', 'Hi'), _message('m2', 'assistant', 'Hello!')],
        'dailyLimit': 20,
        'remainingToday': 18,
      });
    });
    final repository = repositoryWith(adapter);
    final today = await repository.today('s1');
    expect(today.remainingToday, 18);
    expect(today.dailyLimit, 20);
    expect(today.messages.map((m) => m.sender), [AiSender.user, AiSender.assistant]);
    expect(await repository.suggestions('s1'), ['How is attendance?', 'Explain fractions']);
    expect(adapter.requests.map((r) => r.uri.queryParameters['studentId']), ['s1', 's1']);
  });

  group('ask', () {
    test('reads the parts of a learning answer, as they stream and as they are stored', () async {
      const turn = {'type': 'turn', 'text': 'Try one?'};
      final adapter = SseHttpAdapter(
        chunks: [
          sseEvent('part', {'part': turn}),
          sseEvent('done', {
            'question': _doneMessage('m1', 'Quarter?'),
            'answer': {
              ..._doneMessage('m2', 'Try one?'),
              'parts': [turn],
            },
            'suggestions': <String>[],
            'remainingToday': 19,
          }),
        ],
      );
      final events = await repositoryWith(adapter).ask('s1', 'Quarter?').toList();
      const part = AiTextPart(AiTextKind.yourTurn, 'Try one?');
      expect(events.first, const AiPartReceived(part));
      final done = events.last as AiDone;
      expect(done.answer.parts, const [part]);
      expect(done.question.parts, isEmpty);
    });

    test('posts the question asking for a stream, and reads the events in order', () async {
      final adapter = SseHttpAdapter(
        chunks: [
          sseEvent('start', {'questionId': 'q1'}),
          // One event cut across two pieces, and an event the app does not know.
          'event: delta\ndata: {"text":"Plants "}',
          '\n\n',
          'event: future\ndata: {"x":1}\n\n',
          sseEvent('delta', {'text': 'make food.'}),
          sseEvent('done', {
            'question': _doneMessage('m1', 'What is photosynthesis?'),
            'answer': _doneMessage('m2', 'Plants make food.'),
            'suggestions': ['Explain it simply'],
            'remainingToday': 19,
          }),
        ],
      );
      final events = await repositoryWith(adapter).ask('s1', 'What is photosynthesis?').toList();
      expect(events.map((e) => e.runtimeType), [AiStarted, AiDelta, AiDelta, AiDone]);
      expect((events[1] as AiDelta).text, 'Plants ');
      final done = events.last as AiDone;
      expect(done.question.sender, AiSender.user);
      expect(done.answer.sender, AiSender.assistant);
      expect(done.answer.content, 'Plants make food.');
      expect(done.remainingToday, 19);
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.headers['Accept'], 'text/event-stream');
      expect(bodyOf(request), {'studentId': 's1', 'message': 'What is photosynthesis?'});
    });

    test('an error event is an event, not an exception', () async {
      final adapter = SseHttpAdapter(
        chunks: [
          sseEvent('start', {'questionId': 'q1'}),
          sseEvent('error', {'code': 'AI_UNAVAILABLE', 'message': 'busy'}),
        ],
      );
      final events = await repositoryWith(adapter).ask('s1', 'Hi').toList();
      expect(events.last, const AiStreamFailed(code: 'AI_UNAVAILABLE', message: 'busy'));
    });

    for (final (status, code) in [
      (429, 'AI_DAILY_LIMIT'),
      (429, 'AI_MONTHLY_LIMIT'),
      (403, 'AI_DISABLED'),
      (503, 'AI_PAUSED'),
      (403, 'CHILD_ACCESS_BLOCKED'),
      (423, 'SECTION_BLOCKED'),
    ]) {
      test('a refusal before the stream, $code, arrives as the failure with its code', () async {
        final adapter = SseHttpAdapter(refusal: errorReply(status, code));
        await expectLater(
          repositoryWith(adapter).ask('s1', 'Hi').toList(),
          throwsA(isA<ApiFailure>().having((f) => f.code, 'code', code).having((f) => f.statusCode, 'status', status)),
        );
      });
    }

    for (final (status, code) in [(429, 'AI_DAILY_LIMIT'), (403, 'AI_DISABLED')]) {
      test('a refusal after a token refresh, $code, keeps its code', () async {
        // The first try finds the access token expired; the repeat, with the fresh one, is refused as a stream too.
        final tokens = InMemoryTokenStorage();
        await tokens.write(const AuthTokens(accessToken: 'old', refreshToken: 'r1'));
        final adapter = FakeHttpAdapter((options) async {
          if (options.path.endsWith('auth/refresh')) return okReply({'accessToken': 'new', 'refreshToken': 'r2'});
          return options.headers['Authorization'] == 'Bearer new'
              ? errorReply(status, code)
              : errorReply(401, 'TOKEN_EXPIRED');
        });
        await expectLater(
          repositoryWith(adapter, tokens: tokens).ask('s1', 'Hi').toList(),
          throwsA(isA<ApiFailure>().having((f) => f.code, 'code', code).having((f) => f.statusCode, 'status', status)),
        );
        expect(adapter.paths, ['/v1/ai/messages', '/v1/auth/refresh', '/v1/ai/messages']);
      });
    }

    test('a session refused on the repeat after a refresh ends with the code the server gave', () async {
      final tokens = InMemoryTokenStorage();
      await tokens.write(const AuthTokens(accessToken: 'old', refreshToken: 'r1'));
      final adapter = FakeHttpAdapter((options) async {
        if (options.path.endsWith('auth/refresh')) return okReply({'accessToken': 'new', 'refreshToken': 'r2'});
        return options.headers['Authorization'] == 'Bearer new'
            ? errorReply(401, 'SESSION_REVOKED')
            : errorReply(401, 'TOKEN_EXPIRED');
      });
      await expectLater(
        repositoryWith(adapter, tokens: tokens).ask('s1', 'Hi').toList(),
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'SESSION_REVOKED')),
      );
    });

    test('stopping early, as closing the screen does, cancels the request so the server stops', () async {
      final adapter = SseHttpAdapter(
        chunks: [
          sseEvent('start', {'questionId': 'q1'}),
        ],
        hold: true,
      );
      expect(await repositoryWith(adapter).ask('s1', 'Hi').first, const AiStarted('q1'));
      // Dio completes this future when the caller cancels; it never completes if nothing cancels.
      await adapter.cancelFuture!.timeout(const Duration(seconds: 2));
    });

    test('a connection that breaks in the middle is a network failure', () async {
      final adapter = SseHttpAdapter(
        chunks: [
          sseEvent('start', {'questionId': 'q1'}),
        ],
        fail: const FormatException('cut'),
      );
      final events = <AiStreamEvent>[];
      Object? error;
      try {
        await repositoryWith(adapter).ask('s1', 'Hi').forEach(events.add);
      } on Object catch (caught) {
        error = caught;
      }
      expect(events, [const AiStarted('q1')]);
      expect(error, isA<ApiFailure>());
    });

    test('an event that does not match its model is an unexpected failure', () async {
      final adapter = SseHttpAdapter(chunks: ['event: delta\ndata: {"nope":1}\n\n']);
      await expectLater(repositoryWith(adapter).ask('s1', 'Hi').toList(), throwsA(isA<ApiFailure>()));
    });
  });

  group('report', () {
    test('posts the reason and the trimmed comment of one answer of the child', () async {
      final adapter = FakeHttpAdapter((_) async => okReply({'id': 'r1', 'reportStatus': 1}, status: 201));
      await repositoryWith(adapter).report(
        's1',
        messageId: 'm2',
        reason: AiReportReason.other,
        comment: '  Not what the school taught  ',
      );
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.uri.path, endsWith('/ai/reports'));
      expect(bodyOf(request), {
        'studentId': 's1',
        'messageId': 'm2',
        'reason': 3,
        'comment': 'Not what the school taught',
      });
    });

    test('leaves out an empty comment, and uses the numbers of the API for the reasons', () async {
      final adapter = FakeHttpAdapter((_) async => okReply({'id': 'r1'}, status: 201));
      final repository = repositoryWith(adapter);
      await repository.report('s1', messageId: 'm2', reason: AiReportReason.wrongAnswer, comment: '   ');
      await repository.report('s1', messageId: 'm2', reason: AiReportReason.unsafe);
      expect(adapter.requests.map((r) => bodyOf(r)['reason']), [1, 2]);
      expect(adapter.requests.every((r) => !bodyOf(r).containsKey('comment')), isTrue);
    });

    test('an answer reported before is the failure ALREADY_REPORTED', () async {
      final adapter = FakeHttpAdapter((_) async => errorReply(409, 'ALREADY_REPORTED'));
      await expectLater(
        repositoryWith(adapter).report('s1', messageId: 'm2', reason: AiReportReason.wrongAnswer),
        throwsA(isA<ApiFailure>().having((f) => f.code, 'code', 'ALREADY_REPORTED')),
      );
    });
  });
}
