import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ai_chat.dart';
import '../../helpers/mocks.dart';

void main() {
  late MockAiChatRepository repository;

  setUp(() {
    repository = MockAiChatRepository();
    when(() => repository.today('s1')).thenAnswer((_) async => aiConversation());
    when(() => repository.suggestions('s1')).thenAnswer((_) async => ['How is attendance?']);
  });

  AiChatBloc bloc() => AiChatBloc(repository, 's1');

  AiChatReady ready({
    List<AiMessage> messages = const [],
    int remaining = 20,
    List<String> suggestions = const ['How is attendance?'],
    String? pending,
    String streamed = '',
    List<AiPart> parts = const [],
    ApiFailure? failure,
    String? failedQuestion,
    bool suggestionsOpen = false,
  }) => AiChatReady(
    messages: messages,
    suggestions: suggestions,
    remainingToday: remaining,
    dailyLimit: 20,
    pending: pending,
    streamed: streamed,
    streamedParts: parts,
    failure: failure,
    failedQuestion: failedQuestion,
    suggestionsOpen: suggestionsOpen,
  );

  group('opening the chat', () {
    blocTest<AiChatBloc, AiChatState>(
      "reads today's chat and the suggestions",
      build: bloc,
      act: (b) => b.add(const AiChatStarted()),
      expect: () => [const AiChatLoading(), ready(suggestionsOpen: true)],
    );

    blocTest<AiChatBloc, AiChatState>(
      'opens with no chips when the suggestions cannot be read',
      setUp: () => when(() => repository.suggestions('s1')).thenThrow(const ApiFailure.network()),
      build: bloc,
      act: (b) => b.add(const AiChatStarted()),
      expect: () => [const AiChatLoading(), ready(suggestions: const [], suggestionsOpen: true)],
    );

    blocTest<AiChatBloc, AiChatState>(
      'fails when the chat cannot be read, and Try again reads it once more',
      setUp: () => when(() => repository.today('s1')).thenThrow(const ApiFailure.network()),
      build: bloc,
      act: (b) => b
        ..add(const AiChatStarted())
        ..add(const AiChatStarted()),
      expect: () => [
        const AiChatLoading(),
        const AiChatFailed(ApiFailure.network()),
        const AiChatLoading(),
        const AiChatFailed(ApiFailure.network()),
      ],
    );
  });

  group('asking', () {
    const example = AiTextPart(AiTextKind.example, 'A roti.');
    const turn = AiTextPart(AiTextKind.yourTurn, 'Try one?');

    blocTest<AiChatBloc, AiChatState>(
      'gathers the parts of a learning answer beside its words, and drops them when the answer is stored',
      setUp: () => when(() => repository.ask('s1', 'Quarter?')).thenAnswer(
        (_) => Stream.fromIterable([
          const AiPartReceived(example),
          const AiDelta('A roti.'),
          const AiPartReceived(turn),
          aiDone(),
        ]),
      ),
      build: bloc,
      seed: ready,
      act: (b) => b.add(const AiChatQuestionSent('Quarter?')),
      expect: () => [
        ready(pending: 'Quarter?'),
        ready(pending: 'Quarter?', parts: const [example]),
        ready(pending: 'Quarter?', parts: const [example], streamed: 'A roti.'),
        ready(pending: 'Quarter?', parts: const [example, turn], streamed: 'A roti.'),
        ready(messages: [aiDone().question, aiDone().answer], remaining: 19),
      ],
    );

    blocTest<AiChatBloc, AiChatState>(
      'shows the question, then the answer word by word, then both as stored',
      build: bloc,
      act: (b) async {
        when(() => repository.ask('s1', 'What is photosynthesis?')).thenAnswer(
          (_) => Stream.fromIterable([
            const AiStarted('q1'),
            const AiDelta('Plants '),
            const AiDelta('make food.'),
            aiDone(),
          ]),
        );
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b.add(const AiChatQuestionSent('  What is photosynthesis?  '));
      },
      skip: 2,
      expect: () => [
        ready(pending: 'What is photosynthesis?'),
        ready(pending: 'What is photosynthesis?', streamed: 'Plants '),
        ready(pending: 'What is photosynthesis?', streamed: 'Plants make food.'),
        ready(
          messages: [
            aiMessage('m1', AiSender.user, 'What is photosynthesis?'),
            aiMessage('m2', AiSender.assistant, 'Plants make food.'),
          ],
          remaining: 19,
        ),
      ],
    );

    blocTest<AiChatBloc, AiChatState>(
      'an answer that cannot be given keeps the question to send again, and counts nothing',
      build: bloc,
      act: (b) async {
        when(() => repository.ask('s1', 'Hi')).thenAnswer(
          (_) => Stream.fromIterable([
            const AiStarted('q1'),
            const AiStreamFailed(code: 'AI_UNAVAILABLE', message: 'busy'),
          ]),
        );
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b.add(const AiChatQuestionSent('Hi'));
      },
      skip: 2,
      expect: () => [
        ready(pending: 'Hi'),
        ready(
          failure: const ApiFailure(statusCode: 503, code: 'AI_UNAVAILABLE', message: 'busy'),
          failedQuestion: 'Hi',
        ),
      ],
    );

    blocTest<AiChatBloc, AiChatState>(
      'a refusal at the daily limit says none are left, whatever was read before',
      build: bloc,
      act: (b) async {
        when(() => repository.ask('s1', 'Hi')).thenAnswer(
          (_) => Stream.error(const ApiFailure(statusCode: 429, code: 'AI_DAILY_LIMIT', message: 'limit')),
        );
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b.add(const AiChatQuestionSent('Hi'));
      },
      skip: 2,
      expect: () => [
        ready(pending: 'Hi'),
        ready(
          remaining: 0,
          failure: const ApiFailure(statusCode: 429, code: 'AI_DAILY_LIMIT', message: 'limit'),
          failedQuestion: 'Hi',
        ),
      ],
      verify: (b) => expect((b.state as AiChatReady).canAsk, isFalse),
    );

    for (final (status, code) in [(429, 'AI_MONTHLY_LIMIT'), (403, 'AI_DISABLED'), (503, 'AI_PAUSED')]) {
      blocTest<AiChatBloc, AiChatState>(
        'a refusal, $code, closes the chat to new questions: each would get the same refusal',
        build: bloc,
        act: (b) async {
          when(() => repository.ask('s1', 'Hi')).thenAnswer(
            (_) => Stream.error(ApiFailure(statusCode: status, code: code, message: 'no')),
          );
          b.add(const AiChatStarted());
          await b.stream.firstWhere((s) => s is AiChatReady);
          b.add(const AiChatQuestionSent('Hi'));
          await b.stream.firstWhere((s) => s is AiChatReady && s.failure != null);
          b.add(const AiChatQuestionSent('Again'));
        },
        verify: (b) {
          expect((b.state as AiChatReady).canAsk, isFalse);
          verify(() => repository.ask('s1', 'Hi')).called(1);
          verifyNever(() => repository.ask('s1', 'Again'));
        },
      );
    }

    blocTest<AiChatBloc, AiChatState>(
      'a refusal that may pass, the model being unavailable, leaves the chat open',
      build: bloc,
      act: (b) async {
        when(() => repository.ask('s1', 'Hi')).thenAnswer(
          (_) => Stream.error(const ApiFailure(statusCode: 503, code: 'AI_UNAVAILABLE', message: 'busy')),
        );
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b.add(const AiChatQuestionSent('Hi'));
      },
      verify: (b) => expect((b.state as AiChatReady).canAsk, isTrue),
    );

    blocTest<AiChatBloc, AiChatState>(
      'a connection that ends with no answer is a network failure',
      build: bloc,
      act: (b) async {
        when(() => repository.ask('s1', 'Hi')).thenAnswer(
          (_) => Stream.fromIterable([const AiStarted('q1'), const AiDelta('Pla')]),
        );
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b.add(const AiChatQuestionSent('Hi'));
      },
      skip: 2,
      expect: () => [
        ready(pending: 'Hi'),
        ready(pending: 'Hi', streamed: 'Pla'),
        ready(failure: const ApiFailure.network(), failedQuestion: 'Hi'),
      ],
    );

    blocTest<AiChatBloc, AiChatState>(
      'a second question while one is answered, or an empty one, is ignored',
      build: bloc,
      act: (b) async {
        final open = StreamController<AiStreamEvent>();
        addTearDown(open.close);
        when(() => repository.ask('s1', 'First')).thenAnswer((_) => open.stream);
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b
          ..add(const AiChatQuestionSent('   '))
          ..add(const AiChatQuestionSent('First'))
          ..add(const AiChatQuestionSent('Second'));
        await Future<void>.delayed(Duration.zero);
      },
      skip: 2,
      expect: () => [ready(pending: 'First')],
      verify: (_) {
        verify(() => repository.ask('s1', 'First')).called(1);
        verifyNever(() => repository.ask('s1', 'Second'));
      },
    );

    blocTest<AiChatBloc, AiChatState>(
      'no question is sent when none are left today',
      setUp: () => when(() => repository.today('s1')).thenAnswer((_) async => aiConversation(remainingToday: 0)),
      build: bloc,
      act: (b) async {
        b.add(const AiChatStarted());
        await b.stream.firstWhere((s) => s is AiChatReady);
        b.add(const AiChatQuestionSent('Hi'));
        await Future<void>.delayed(Duration.zero);
      },
      verify: (_) => verifyNever(() => repository.ask(any(), any())),
    );
  });

  group('suggestions', () {
    Future<void> open(AiChatBloc b) async {
      b.add(const AiChatStarted());
      await b.stream.firstWhere((s) => s is AiChatReady);
    }

    blocTest<AiChatBloc, AiChatState>(
      'are not offered when today already has messages',
      setUp: () => when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(messages: [aiMessage('m1', AiSender.user, 'Hello')]),
      ),
      build: bloc,
      act: (b) => b.add(const AiChatStarted()),
      skip: 1,
      expect: () => [
        ready(messages: [aiMessage('m1', AiSender.user, 'Hello')]),
      ],
      verify: (b) => expect((b.state as AiChatReady).showsSuggestions, isFalse),
    );

    blocTest<AiChatBloc, AiChatState>(
      'close when the person starts to write, once',
      build: bloc,
      act: (b) async {
        await open(b);
        b
          ..add(const AiChatTypingStarted())
          ..add(const AiChatTypingStarted());
      },
      skip: 2,
      expect: () => [ready()],
      verify: (b) => expect((b.state as AiChatReady).showsSuggestions, isFalse),
    );

    blocTest<AiChatBloc, AiChatState>(
      'close when a question is sent, and stay closed when it could not go out for want of a network',
      build: bloc,
      act: (b) async {
        when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.error(const ApiFailure.offline()));
        await open(b);
        b.add(const AiChatQuestionSent('Hi'));
      },
      skip: 2,
      expect: () => [
        ready(pending: 'Hi'),
        ready(failure: const ApiFailure.offline(), failedQuestion: 'Hi'),
      ],
      verify: (b) {
        final state = b.state as AiChatReady;
        expect(state.messages, isEmpty);
        expect(state.showsSuggestions, isFalse);
        // No network takes nothing from the day, and the question may be sent again.
        expect(state.remainingToday, 20);
        expect(state.canAsk, isTrue);
      },
    );

    blocTest<AiChatBloc, AiChatState>(
      'writing while an answer comes keeps the answer coming',
      build: bloc,
      act: (b) async {
        final answer = StreamController<AiStreamEvent>();
        addTearDown(answer.close);
        when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => answer.stream);
        await open(b);
        b.add(const AiChatQuestionSent('Hi'));
        await Future<void>.delayed(Duration.zero);
        b.add(const AiChatTypingStarted());
        await Future<void>.delayed(Duration.zero);
      },
      skip: 2,
      // Sending closed them already: writing after that changes nothing.
      expect: () => [ready(pending: 'Hi')],
    );
  });
}
