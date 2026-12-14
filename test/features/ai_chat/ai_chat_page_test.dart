import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_chat_page.dart';
import 'package:bravynix_school_erp/features/auth/domain/auth_entities.dart';
import 'package:bravynix_school_erp/features/children/presentation/bloc/active_child_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/ai_chat.dart';
import '../../helpers/clipped_text.dart';
import '../../helpers/mocks.dart';
import '../../helpers/pump_app.dart';

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

void main() {
  const diya = LinkedChild(
    studentId: 's1',
    firstName: 'Diya',
    institutionName: 'Green Valley School',
    isBlocked: false,
  );

  late MockAiChatRepository repository;

  setUp(() {
    repository = MockAiChatRepository();
    getIt.registerSingleton<AiChatRepository>(repository);
    when(() => repository.today('s1')).thenAnswer((_) async => aiConversation());
    when(() => repository.suggestions('s1')).thenAnswer((_) async => ['How is attendance?', 'Explain fractions']);
  });

  tearDown(getIt.reset);

  Future<void> pumpChat(WidgetTester tester, {double textScale = 1}) async {
    final children = _MockActiveChildBloc();
    when(() => children.state).thenReturn(const ActiveChildReady(children: [diya], selected: diya));
    await tester.pumpAppScaled(
      BlocProvider<ActiveChildBloc>.value(value: children, child: const AiChatPage()),
      textScale: textScale,
      size: const Size(360, 720),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('greets the child by name, with the chips and how many questions are left', (tester) async {
    await pumpChat(tester);
    expect(find.text('Hey Diya! What would you like to explore today?'), findsOneWidget);
    expect(find.text('How is attendance?'), findsOneWidget);
    expect(find.text('Explain fractions'), findsOneWidget);
    expect(find.text('20 questions left today'), findsOneWidget);
  });

  testWidgets("shows today's earlier messages", (tester) async {
    when(() => repository.today('s1')).thenAnswer(
      (_) async => aiConversation(
        messages: [aiMessage('m1', AiSender.user, 'Hello'), aiMessage('m2', AiSender.assistant, 'Hi Diya')],
        remainingToday: 1,
      ),
    );
    await pumpChat(tester);
    expect(find.text('Hello'), findsOneWidget);
    expect(find.text('Hi Diya'), findsOneWidget);
    expect(find.text('1 question left today'), findsOneWidget);
  });

  testWidgets('a typed question appears at once and the answer is written out as it arrives', (tester) async {
    final stream = StreamController<AiStreamEvent>();
    addTearDown(stream.close);
    when(() => repository.ask('s1', 'What is photosynthesis?')).thenAnswer((_) => stream.stream);
    await pumpChat(tester);

    await tester.enterText(find.byKey(const Key('aiChat.input')), 'What is photosynthesis?');
    await tester.tap(find.byKey(const Key('aiChat.send')));
    await tester.pump();
    expect(find.text('What is photosynthesis?'), findsOneWidget);
    expect(find.text('Thinking…'), findsOneWidget);
    // The input is cleared and cannot be used while the answer comes.
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(find.text('How is attendance?'), findsNothing);

    stream
      ..add(const AiStarted('q1'))
      ..add(const AiDelta('Plants '));
    await tester.pump();
    expect(find.text('Plants '), findsOneWidget);
    expect(find.text('Thinking…'), findsNothing);
    stream.add(const AiDelta('make food.'));
    await tester.pump();
    expect(find.text('Plants make food.'), findsOneWidget);

    stream.add(aiDone());
    await tester.pumpAndSettle();
    expect(find.text('Plants make food.'), findsOneWidget);
    expect(find.byKey(const Key('aiChat.streaming')), findsNothing);
    expect(find.text('19 questions left today'), findsOneWidget);
    // The new chips follow the answer.
    expect(find.text('Explain it simply'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
  });

  testWidgets('a tapped chip is sent as the question', (tester) async {
    when(() => repository.ask('s1', 'Explain fractions')).thenAnswer((_) => Stream.value(aiDone()));
    await pumpChat(tester);
    await tester.tap(find.text('Explain fractions'));
    await tester.pumpAndSettle();
    verify(() => repository.ask('s1', 'Explain fractions')).called(1);
  });

  testWidgets('a question that gets no answer says why, and Try again sends it once more', (tester) async {
    var calls = 0;
    when(() => repository.ask('s1', 'Hi')).thenAnswer((_) {
      calls += 1;
      return calls == 1
          ? Stream.fromIterable([const AiStreamFailed(code: 'AI_UNAVAILABLE', message: 'busy')])
          : Stream.value(aiDone(question: 'Hi', answer: 'Hello!'));
    });
    await pumpChat(tester);
    await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
    await tester.tap(find.byKey(const Key('aiChat.send')));
    await tester.pumpAndSettle();
    expect(find.text('The assistant is busy, please try again.'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('aiChat.error')), findsNothing);
    expect(find.text('Hello!'), findsOneWidget);
    expect(calls, 2);
  });

  for (final (code, text) in [
    ('AI_DAILY_LIMIT', 'Daily query limit reached.'),
    ('AI_MONTHLY_LIMIT', 'Monthly AI limit reached for this school.'),
    ('AI_DISABLED', 'The assistant is not available for this school.'),
  ]) {
    testWidgets('$code is said in words and cannot be tried again', (tester) async {
      when(() => repository.ask('s1', 'Hi')).thenAnswer(
        (_) => Stream.error(ApiFailure(statusCode: 429, code: code, message: code)),
      );
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      expect(find.text('Try again'), findsNothing);
    });
  }

  testWidgets('with no question left, the input is closed and no chips are offered', (tester) async {
    when(() => repository.today('s1')).thenAnswer((_) async => aiConversation(remainingToday: 0));
    await pumpChat(tester);
    expect(find.text('No questions left today'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(find.text('How is attendance?'), findsNothing);
  });

  testWidgets('a chat that cannot be read says why, with no Try again for a refusal that stands', (tester) async {
    when(() => repository.today('s1'))
        .thenThrow(const ApiFailure(statusCode: 403, code: 'AI_DISABLED', message: 'off'));
    await pumpChat(tester);
    expect(find.text('The assistant is not available for this school.'), findsOneWidget);
    // A refusal that stands has no Try again.
    expect(find.text('Try again'), findsNothing);
  });

  testWidgets('a network failure reading the chat offers Try again', (tester) async {
    var calls = 0;
    when(() => repository.today('s1')).thenAnswer((_) async {
      calls += 1;
      if (calls == 1) throw const ApiFailure.network();
      return aiConversation();
    });
    await pumpChat(tester);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('Hey Diya! What would you like to explore today?'), findsOneWidget);
  });

  testWidgets('large text on a narrow phone: nothing is cut', (tester) async {
    when(() => repository.today('s1')).thenAnswer(
      (_) async => aiConversation(messages: [aiMessage('m1', AiSender.assistant, 'Plants make their own food.')]),
    );
    await pumpChat(tester, textScale: 2);
    expect(tester.takeException(), isNull);
    expect(clippedParagraphs(tester), isEmpty);
  });
}
