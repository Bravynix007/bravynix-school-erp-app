import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/app/di/injection.dart';
import 'package:bravynix_school_erp/core/device/phone_settings.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/core/storage/speaker_choice_store.dart';
import 'package:bravynix_school_erp/core/theme/app_spacing.dart';
import 'package:bravynix_school_erp/core/voice/speech_recognizer.dart';
import 'package:bravynix_school_erp/core/voice/speech_synthesizer.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_chat_bloc.dart';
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
import '../../helpers/phone_settings.dart';
import '../../helpers/pump_app.dart';
import '../../helpers/voice.dart';

class _MockActiveChildBloc extends MockBloc<ActiveChildEvent, ActiveChildState> implements ActiveChildBloc;

void main() {
  const diya = LinkedChild(
    studentId: 's1',
    firstName: 'Diya',
    institutionName: 'Green Valley School',
    isBlocked: false,
  );

  late MockAiChatRepository repository;
  late FakeSpeechRecognizer recognizer;
  late FakeSpeechSynthesizer synthesizer;
  late InMemorySpeakerChoiceStore choice;
  late FakePhoneSettings settings;

  setUp(() {
    repository = MockAiChatRepository();
    recognizer = FakeSpeechRecognizer();
    synthesizer = FakeSpeechSynthesizer();
    choice = InMemorySpeakerChoiceStore();
    settings = FakePhoneSettings();
    getIt
      ..registerSingleton<PhoneSettings>(settings)
      ..registerSingleton<AiChatRepository>(repository)
      ..registerSingleton<SpeechRecognizer>(recognizer)
      ..registerSingleton<SpeechSynthesizer>(synthesizer)
      ..registerSingleton<SpeakerChoiceStore>(choice);
    when(() => repository.today('s1')).thenAnswer((_) async => aiConversation());
    when(() => repository.suggestions('s1')).thenAnswer((_) async => ['How is attendance?', 'Explain fractions']);
  });

  tearDown(getIt.reset);

  Future<void> pumpChat(WidgetTester tester, {double textScale = 1, Size size = const Size(360, 720)}) async {
    final children = _MockActiveChildBloc();
    when(() => children.state).thenReturn(const ActiveChildReady(children: [diya], selected: diya));
    await tester.pumpAppScaled(
      BlocProvider<ActiveChildBloc>.value(value: children, child: const AiChatPage()),
      textScale: textScale,
      size: size,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('greets the child by name, with the chips and how many questions are left', (tester) async {
    await pumpChat(tester);
    expect(find.text('Hey Diya! What would you like to explore today?'), findsOneWidget);
    expect(find.text('How is attendance?'), findsOneWidget);
    expect(find.text('Explain fractions'), findsOneWidget);
    expect(find.text('20 questions left today'), findsOneWidget);
    expect(find.text('Type or tap the mic'), findsOneWidget);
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
    // The chips only start a chat.
    expect(find.text('How is attendance?'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
  });

  testWidgets('a tapped chip is sent as the question', (tester) async {
    when(() => repository.ask('s1', 'Explain fractions')).thenAnswer((_) => Stream.value(aiDone()));
    await pumpChat(tester);
    await tester.tap(find.text('Explain fractions'));
    await tester.pumpAndSettle();
    verify(() => repository.ask('s1', 'Explain fractions')).called(1);
  });

  group('chips', () {
    Finder chips() => find.text('How is attendance?');

    testWidgets('go once the person starts typing, and do not come back when the box is cleared', (tester) async {
      await pumpChat(tester);
      expect(chips(), findsOneWidget);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'W');
      await tester.pump();
      expect(chips(), findsNothing);
      await tester.enterText(find.byKey(const Key('aiChat.input')), '');
      await tester.pump();
      expect(chips(), findsNothing);
      expect(find.text('Explain fractions'), findsNothing);
    });

    testWidgets('go once a chip is sent, even when it gets no answer', (tester) async {
      when(() => repository.ask('s1', 'Explain fractions')).thenAnswer(
        (_) => Stream.error(const ApiFailure(statusCode: 503, code: 'AI_UNAVAILABLE', message: 'busy')),
      );
      await pumpChat(tester);
      await tester.tap(find.text('Explain fractions'));
      await tester.pumpAndSettle();
      expect(find.text('The assistant is busy, please try again.'), findsOneWidget);
      expect(chips(), findsNothing);
      expect(find.text('Explain fractions'), findsNothing);
    });

    testWidgets('go once what the mic heard is put in the box', (tester) async {
      await pumpChat(tester);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pumpAndSettle();
      recognizer.say('What is');
      await tester.pump();
      await recognizer.finish();
      await tester.pumpAndSettle();
      expect(find.text('What is'), findsOneWidget);
      expect(chips(), findsNothing);
    });

    testWidgets('are not offered when today already has messages', (tester) async {
      when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(messages: [aiMessage('m1', AiSender.user, 'Hello')]),
      );
      await pumpChat(tester);
      expect(find.text('Hello'), findsOneWidget);
      expect(chips(), findsNothing);
    });
  });

  group('no network', () {
    const offlineText = 'No internet. Turn on Wi-Fi or mobile data and try again.';

    testWidgets('a question says so in a snackbar, with no answer in the chat, and goes back in the box', (
      tester,
    ) async {
      var online = false;
      when(() => repository.ask('s1', 'Hi')).thenAnswer(
        (_) =>
            online ? Stream.value(aiDone(question: 'Hi', answer: 'Hello!')) : Stream.error(const ApiFailure.offline()),
      );
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.descendant(of: find.byType(SnackBar), matching: find.text(offlineText)), findsOneWidget);
      // Nothing in the chat: no answer, no Report button, no error under the messages, nothing counted.
      expect(find.byKey(const Key('aiChat.error')), findsNothing);
      expect(find.byKey(const Key('aiChat.streaming')), findsNothing);
      expect(find.byTooltip('Report'), findsNothing);
      expect(find.text('20 questions left today'), findsOneWidget);
      // The question waits in the box, to be sent once the network is back.
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Hi');
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);

      // Sending it again from the keyboard takes the snackbar away.
      online = true;
      await tester.showKeyboard(find.byKey(const Key('aiChat.input')));
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();
      expect(find.text('Hello!'), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('what was written while the answer was coming is kept, not replaced by the question', (tester) async {
      final answer = StreamController<AiStreamEvent>();
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => answer.stream);
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pump();
      // The words come in while the box is closed: what the mic heard as the answer was coming.
      tester.widget<TextField>(find.byType(TextField)).controller!.text = 'Next';
      answer.addError(const ApiFailure.offline());
      unawaited(answer.close());
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Next');
    });

    testWidgets('the snackbar can be dismissed', (tester) async {
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.error(const ApiFailure.offline()));
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a server out of reach says so in a snackbar too', (tester) async {
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.error(const ApiFailure.network()));
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(SnackBar),
          matching: find.text("Can't reach the server. Check your connection and try again."),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('aiChat.error')), findsNothing);
    });

    testWidgets('opening the chat offline says so, with Try again', (tester) async {
      when(() => repository.today('s1')).thenThrow(const ApiFailure.offline());
      await pumpChat(tester);
      expect(find.text(offlineText), findsOneWidget);
      expect(find.byIcon(Icons.wifi_off_outlined), findsOneWidget);
      expect(find.text('Try again'), findsOneWidget);
    });

    testWidgets('large text: the snackbar is not cut', (tester) async {
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.error(const ApiFailure.offline()));
      await pumpChat(tester, textScale: 2);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsOneWidget);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, within: find.byType(SnackBar)), isEmpty);
    });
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
    ('AI_PAUSED', 'The assistant is paused for now. Try again later.'),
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

  group('the message box', () {
    Finder box() => find.byType(TextField);

    testWidgets('is one line until more is typed, and grows to three', (tester) async {
      // Wide enough for the hint to be one line in the test's font, whose every letter is as wide as it is tall.
      await pumpChat(tester, size: const Size(600, 720));
      final one = tester.getSize(box()).height;
      expect(one, lessThan(2 * AppSpacing.minTouchTarget));

      await tester.enterText(box(), 'one\ntwo');
      await tester.pumpAndSettle();
      final two = tester.getSize(box()).height;
      expect(two, greaterThan(one));

      await tester.enterText(box(), 'one\ntwo\nthree\nfour\nfive');
      await tester.pumpAndSettle();
      final most = tester.getSize(box()).height;
      expect(most, greaterThan(two));
      expect(most - two, moreOrLessEquals(two - one, epsilon: 1));
    });

    testWidgets('counts only near the limit', (tester) async {
      await pumpChat(tester);
      expect(find.textContaining('/1000'), findsNothing);
      await tester.enterText(box(), 'a' * 899);
      await tester.pump();
      expect(find.textContaining('/1000'), findsNothing);
      await tester.enterText(box(), 'a' * 900);
      await tester.pump();
      expect(find.text('900/1000'), findsOneWidget);
    });

    testWidgets('leaves its label to the hint, and draws it at large text where there is no hint', (tester) async {
      await pumpChat(tester);
      expect(find.text('Your question', findRichText: true), findsNothing);
      expect(find.text('Type or tap the mic'), findsOneWidget);

      await pumpChat(tester, textScale: 2);
      expect(find.text('Your question', findRichText: true), findsOneWidget);
      expect(find.text('Type or tap the mic'), findsNothing);
    });
  });

  group('the talk', () {
    void withChat() => when(() => repository.today('s1')).thenAnswer(
      (_) async => aiConversation(
        messages: [
          aiMessage('m1', AiSender.user, 'Hello'),
          aiMessage(
            'm2',
            AiSender.assistant,
            'Here is a longer answer that runs over more than one line of the screen.',
          ),
        ],
      ),
    );

    /// The bubble that holds [words].
    Finder bubbleOf(String words) => find.ancestor(of: find.text(words), matching: find.byType(Container)).first;

    Color? fillOf(WidgetTester tester, String words) =>
        (tester.widget<Container>(bubbleOf(words)).decoration! as BoxDecoration).color;

    testWidgets("the person's own words are filled with the accent", (tester) async {
      withChat();
      await pumpChat(tester);
      final scheme = Theme.of(tester.element(find.text('Hello'))).colorScheme;
      expect(fillOf(tester, 'Hello'), scheme.primary);
      expect(tester.widget<Text>(find.text('Hello')).style?.color, scheme.onPrimary);
      expect(fillOf(tester, 'Hey Diya! What would you like to explore today?'), scheme.surfaceContainerHighest);
    });

    testWidgets('the Report flag stands beside the answer, level with its foot', (tester) async {
      withChat();
      await pumpChat(tester);
      final bubble = tester.getRect(
        bubbleOf('Here is a longer answer that runs over more than one line of the screen.'),
      );
      final flag = tester.getRect(find.byKey(const ValueKey('aiChat.report.m2')));
      expect(flag.left, greaterThanOrEqualTo(bubble.right));
      expect(flag.bottom, bubble.bottom);
      expect(flag.right, lessThanOrEqualTo(360 - AppSpacing.screenMargin));
    });

    testWidgets('an answer keeps its width, and so its lines, when it is finished and gets its flag', (tester) async {
      const words = 'Plants make their own food from sunlight, water and air, and give out the oxygen that we breathe.';
      final stream = StreamController<AiStreamEvent>();
      addTearDown(stream.close);
      when(() => repository.ask('s1', 'How?')).thenAnswer((_) => stream.stream);
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'How?');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pump();
      stream
        ..add(const AiStarted('q1'))
        ..add(const AiDelta(words));
      await tester.pump();
      final streaming = tester.getSize(find.text(words));
      // The greeting stands in the same column.
      final greeting = tester.getRect(bubbleOf('Hey Diya! What would you like to explore today?'));
      expect(greeting.right, lessThanOrEqualTo(360 - AppSpacing.screenMargin - AppSpacing.minTouchTarget));

      stream.add(aiDone(question: 'How?', answer: words));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiChat.streaming')), findsNothing);
      expect(tester.getSize(find.text(words)), streaming);
    });
  });

  group('voice', () {
    testWidgets(
      'the mic is a switch: the words fill the message box as they are said, and the box is closed meanwhile',
      (
        tester,
      ) async {
        await pumpChat(tester);
        await tester.tap(find.byKey(const Key('aiChat.mic')));
        await tester.pumpAndSettle();
        expect(find.text("I'm listening\nSpeak naturally"), findsOneWidget);
        expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
        expect(find.text('How is attendance?'), findsNothing);
        expect(
          tester
              .widget<IconButton>(
                find.descendant(of: find.byKey(const Key('aiChat.send')), matching: find.byType(IconButton)),
              )
              .onPressed,
          isNull,
        );

        recognizer.say('How is my');
        await tester.pump();
        expect(find.text('How is my'), findsOneWidget);
        recognizer.say('How is my attendance', isFinal: true);
        await tester.pump();

        // One more tap stops it, and the words stay to be read and sent.
        await tester.tap(find.byKey(const Key('aiChat.mic')));
        await tester.pumpAndSettle();
        expect(find.text("I'm listening\nSpeak naturally"), findsNothing);
        expect(find.text('How is my attendance'), findsOneWidget);
        expect(tester.widget<TextField>(find.byType(TextField)).enabled, isTrue);
        expect(recognizer.stops, 1);
      },
    );

    testWidgets('what was heard can be sent as the question', (tester) async {
      when(() => repository.ask('s1', 'How is my attendance')).thenAnswer((_) => Stream.value(aiDone()));
      await pumpChat(tester);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pumpAndSettle();
      recognizer.say('How is my attendance', isFinal: true);
      await tester.pump();
      await recognizer.finish();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      verify(() => repository.ask('s1', 'How is my attendance')).called(1);
    });

    for (final (problem, text) in [
      (VoiceInputProblem.permissionDenied, 'Mic permission is needed to use voice input'),
      (VoiceInputProblem.unavailable, 'Voice input is not available on this device'),
      (VoiceInputProblem.noSpeech, 'No speech detected. Please try again.'),
    ]) {
      testWidgets('says "$text" for $problem, and the next tap clears it', (tester) async {
        await pumpChat(tester);
        await tester.tap(find.byKey(const Key('aiChat.mic')));
        await tester.pumpAndSettle();
        await recognizer.fail(problem);
        await tester.pumpAndSettle();
        expect(find.text(text), findsOneWidget);
        // Only a refused mic can be turned on in the phone's settings.
        final refused = problem == VoiceInputProblem.permissionDenied;
        expect(find.text('Open settings'), refused ? findsOneWidget : findsNothing);
        if (refused) {
          await tester.tap(find.text('Open settings'));
          expect(settings.opened, 1);
        }
        expect(find.text("I'm listening\nSpeak naturally"), findsNothing);
        await tester.tap(find.byKey(const Key('aiChat.mic')));
        await tester.pumpAndSettle();
        expect(find.text(text), findsNothing);
        expect(find.text("I'm listening\nSpeak naturally"), findsOneWidget);
        await recognizer.finish();
        await tester.pumpAndSettle();
      });
    }

    testWidgets('a screen reader is told of the finished answer, and only of an answer that has just come', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      final stream = StreamController<AiStreamEvent>();
      when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(messages: [aiMessage('m0', AiSender.assistant, 'Earlier answer')]),
      );
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => stream.stream);
      bool announced(String label) => tester.getSemantics(find.bySemanticsLabel(label)).flagsCollection.isLiveRegion;
      await pumpChat(tester);
      expect(announced('Chat Buddy said: Earlier answer'), isFalse);

      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pump();
      stream
        ..add(const AiStarted('q1'))
        ..add(const AiDelta('Hel'));
      await tester.pump();
      // The answer is being written: a word at a time would be too much to read out.
      expect(announced('Chat Buddy said: Hel'), isFalse);

      stream.add(aiDone(question: 'Hi', answer: 'Hello!'));
      unawaited(stream.close());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(announced('Chat Buddy said: Hello!'), isTrue);
      expect(announced('You said: Hi'), isFalse);
      expect(announced('Chat Buddy said: Earlier answer'), isFalse);
      handle.dispose();
    });

    testWidgets('starting the mic keeps what was typed until something is heard', (tester) async {
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'typed first');
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pump();
      expect(find.text('typed first'), findsOneWidget);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pumpAndSettle();
      expect(find.text('typed first'), findsOneWidget);
    });

    testWidgets('a second listening keeps what was typed after the words of the first were sent', (tester) async {
      when(() => repository.ask('s1', 'First words')).thenAnswer((_) => Stream.value(aiDone(question: 'First words')));
      await pumpChat(tester);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pump();
      recognizer.say('First words', isFinal: true);
      await tester.pump();
      await recognizer.finish();
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('aiChat.input')), 'typed after');
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pump();
      // The words of the first listening go away as the second begins: that must not clear the box.
      expect(find.text('typed after'), findsOneWidget);
    });

    testWidgets('the mic can still be switched off after the questions have closed', (tester) async {
      final stream = StreamController<AiStreamEvent>();
      addTearDown(stream.close);
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => stream.stream);
      await pumpChat(tester);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pump();
      expect(recognizer.isListening, isTrue);
      // Something else asks while the mic is on, so no question can be asked now.
      BlocProvider.of<AiChatBloc>(tester.element(find.byKey(const Key('aiChat.input'))))
          .add(const AiChatQuestionSent('Hi'));
      await tester.pump();
      final mic = tester.widget<IconButton>(
        find.descendant(of: find.byKey(const Key('aiChat.mic')), matching: find.byType(IconButton)),
      );
      expect(mic.onPressed, isNotNull);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pump();
      expect(recognizer.stops, 1);
    });

    testWidgets('a new answer is read aloud, and the messages of earlier today are not', (tester) async {
      when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(messages: [aiMessage('m0', AiSender.assistant, 'Earlier answer')]),
      );
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.value(aiDone(question: 'Hi', answer: 'Hello!')));
      await pumpChat(tester);
      expect(synthesizer.spoken, isEmpty);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      expect(synthesizer.spoken, ['Hello!']);
    });

    testWidgets('sending the next question stops the reading of the answer before it', (tester) async {
      when(() => repository.ask('s1', 'one'))
          .thenAnswer((_) => Stream.value(aiDone(question: 'one', answer: 'Answer one.')));
      when(() => repository.ask('s1', 'two'))
          .thenAnswer((_) => Stream.value(aiDone(question: 'two', answer: 'Answer two.')));
      await pumpChat(tester);
      for (final question in ['one', 'two']) {
        await tester.enterText(find.byKey(const Key('aiChat.input')), question);
        await tester.tap(find.byKey(const Key('aiChat.send')));
        await tester.pumpAndSettle();
        if (question == 'one') {
          expect(synthesizer.spoken, ['Answer one.']);
        }
      }
      // Once for each question sent: the second one cuts short the reading of the first answer.
      expect(synthesizer.stops, 2);
      expect(synthesizer.spoken, ['Answer one.', 'Answer two.']);
    });

    testWidgets('the speaker button turns the voice off and on, and the phone remembers', (tester) async {
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.value(aiDone(question: 'Hi', answer: 'Hello!')));
      await pumpChat(tester);
      expect(find.byTooltip('Stop reading answers aloud'), findsOneWidget);
      await tester.tap(find.byKey(const Key('aiChat.speaker')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Read answers aloud'), findsOneWidget);
      expect(await choice.read(), isFalse);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      expect(synthesizer.spoken, isEmpty);
      expect(find.text('Hello!'), findsOneWidget);
    });

    testWidgets('opens with the voice off when the phone remembers it off', (tester) async {
      await choice.write(on: false);
      await pumpChat(tester);
      expect(find.byTooltip('Read answers aloud'), findsOneWidget);
    });

    testWidgets('large text with the mic on: nothing is cut', (tester) async {
      await pumpChat(tester, textScale: 2);
      await tester.tap(find.byKey(const Key('aiChat.mic')));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester), isEmpty);
      await recognizer.finish();
      await tester.pumpAndSettle();
    });
  });

  group('a learning answer', () {
    Future<void> showLesson(WidgetTester tester, {double textScale = 1}) async {
      when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(
          messages: [aiMessage('m1', AiSender.user, 'What is a quarter?'), aiLessonMessage('m2')],
        ),
      );
      await pumpChat(tester, textScale: textScale);
    }

    testWidgets('is drawn from its parts, not from its plain words', (tester) async {
      await showLesson(tester);
      expect(find.text('THINK OF IT LIKE THIS'), findsOneWidget);
      expect(find.text('YOUR TURN'), findsOneWidget);
      expect(find.text('In plain words.'), findsNothing);
    });

    testWidgets('that this version cannot read is shown in its plain words, with no buttons', (tester) async {
      when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(
          messages: [
            aiLessonMessage('m2', parts: const [...lesson, AiUnreadPart()]),
          ],
        ),
      );
      await pumpChat(tester);
      expect(find.text('In plain words.'), findsOneWidget);
      expect(find.text('YOUR TURN'), findsNothing);
      expect(find.byKey(const Key('aiChat.followUps')), findsNothing);
    });

    for (final followUp in ['Explain more simply', 'Show an example', 'Quiz me']) {
      testWidgets('"$followUp" asks it as the next question', (tester) async {
        when(() => repository.ask('s1', followUp)).thenAnswer((_) => Stream.value(aiDone(question: followUp)));
        await showLesson(tester);
        await tester.ensureVisible(find.text(followUp));
        await tester.pumpAndSettle();
        await tester.tap(find.text(followUp));
        await tester.pumpAndSettle();
        verify(() => repository.ask('s1', followUp)).called(1);
        // The answer that came is no lesson: nothing to go on with.
        expect(find.byKey(const Key('aiChat.followUps')), findsNothing);
      });
    }

    testWidgets('leaves a half-typed message in the box when a button asks something else', (tester) async {
      when(() => repository.ask('s1', 'Quiz me')).thenAnswer((_) => Stream.value(aiDone(question: 'Quiz me')));
      await showLesson(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'two qu');
      await tester.ensureVisible(find.text('Quiz me'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Quiz me'));
      await tester.pumpAndSettle();
      expect(find.text('two qu'), findsOneWidget);
    });

    testWidgets('offers its buttons only under the newest answer, and not with no question left', (tester) async {
      when(() => repository.today('s1')).thenAnswer(
        (_) async => aiConversation(
          messages: [aiLessonMessage('m1'), aiMessage('m2', AiSender.assistant, 'A records answer.')],
        ),
      );
      await pumpChat(tester);
      expect(find.byKey(const Key('aiChat.followUps')), findsNothing);
    });

    testWidgets('with no question left offers no buttons', (tester) async {
      when(() => repository.today('s1'))
          .thenAnswer((_) async => aiConversation(messages: [aiLessonMessage('m1')], remainingToday: 0));
      await pumpChat(tester);
      expect(find.byKey(const Key('aiChat.followUps')), findsNothing);
    });

    testWidgets('appears part by part, then is read aloud with its formula spoken', (tester) async {
      final stream = StreamController<AiStreamEvent>();
      when(() => repository.ask('s1', 'Quarter?')).thenAnswer((_) => stream.stream);
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Quarter?');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pump();
      stream
        ..add(const AiStarted('q1'))
        ..add(AiPartReceived(lesson[0]))
        ..add(const AiDelta('Cut one roti.'));
      await tester.pump();
      expect(find.text('THINK OF IT LIKE THIS'), findsOneWidget);
      expect(find.text('Cut one roti.'), findsNothing);
      expect(find.text('Thinking…'), findsNothing);
      expect(find.byKey(const Key('aiChat.followUps')), findsNothing);

      stream.add(
        AiDone(
          question: aiMessage('m1', AiSender.user, 'Quarter?'),
          answer: aiLessonMessage('m2'),
          remainingToday: 19,
        ),
      );
      unawaited(stream.close());
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiChat.followUps')), findsOneWidget);
      expect(synthesizer.spoken.single, lesson.map(spokenOf).join('\n'));
      expect(synthesizer.spoken.single, contains('one by four'));
      expect(synthesizer.spoken.single, isNot(contains(r'\frac')));
    });

    testWidgets('is said by a screen reader part by part, with its headings', (tester) async {
      final handle = tester.ensureSemantics();
      await showLesson(tester);
      final label = find.bySemanticsLabel(RegExp('^Chat Buddy said: Think of it like this\n'));
      expect(label, findsOneWidget);
      final said = tester.getSemantics(label).label;
      expect(said, contains('Written as\none by four'));
      expect(said, contains('Your turn\nIf you eat one more'));
      expect(said, isNot(contains('In plain words.')));
      handle.dispose();
    });

    testWidgets('large text on a narrow phone: nothing is cut', (tester) async {
      await showLesson(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester, unbreakable: 150), isEmpty);
    });
  });

  group('report', () {
    setUpAll(() => registerFallbackValue(AiReportReason.other));

    void stubReport({Object? error}) {
      final call = when(
        () => repository.report(
          any(),
          messageId: any(named: 'messageId'),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      );
      error == null ? call.thenAnswer((_) async {}) : call.thenThrow(error);
    }

    void withChat() => when(() => repository.today('s1')).thenAnswer(
      (_) async => aiConversation(
        messages: [aiMessage('m1', AiSender.user, 'Hello'), aiMessage('m2', AiSender.assistant, 'Hi Diya')],
      ),
    );

    testWidgets('reporting after a question that could not go out does not say "No internet" again', (tester) async {
      withChat();
      stubReport();
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.error(const ApiFailure.offline()));
      await pumpChat(tester);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Dismiss'));
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wrong answer'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Reported'), findsOneWidget);
      expect(find.text('No internet. Turn on Wi-Fi or mobile data and try again.'), findsNothing);
    });

    testWidgets('every answer has a Report button, and nothing else does', (tester) async {
      withChat();
      await pumpChat(tester);
      expect(find.byKey(const ValueKey('aiChat.report.m2')), findsOneWidget);
      expect(find.byKey(const ValueKey('aiChat.report.m1')), findsNothing);
      expect(find.byTooltip('Report'), findsOneWidget);
    });

    testWidgets('a reason is needed to send; Wrong answer sends, says thanks and the button says Reported', (
      tester,
    ) async {
      withChat();
      stubReport();
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      expect(find.text('Report this answer'), findsOneWidget);
      expect(find.text('Wrong answer'), findsOneWidget);
      expect(find.text('Suspicious or unsafe'), findsOneWidget);
      expect(find.text('Other'), findsOneWidget);
      // No reason chosen: the button waits.
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      verifyNever(
        () => repository.report(
          any(),
          messageId: any(named: 'messageId'),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      );

      await tester.tap(find.text('Wrong answer'));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('aiReport.comment')), 'The date is wrong');
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      verify(
        () =>
            repository.report('s1', messageId: 'm2', reason: AiReportReason.wrongAnswer, comment: 'The date is wrong'),
      ).called(1);
      expect(find.text('Report this answer'), findsNothing);
      expect(find.text('Thanks. BravyNix will look at this answer.'), findsOneWidget);
      expect(find.byTooltip('Reported'), findsOneWidget);
      // The tick is what shows on screen that it is reported.
      Finder shows(IconData icon) =>
          find.descendant(of: find.byKey(const ValueKey('aiChat.report.m2')), matching: find.byIcon(icon));
      expect(shows(Icons.check), findsOneWidget);
      expect(shows(Icons.flag_outlined), findsNothing);
      expect(find.byTooltip('Report'), findsNothing);
    });

    testWidgets('an answer that was reported still reads Reported after the next question and its answer', (
      tester,
    ) async {
      withChat();
      stubReport();
      when(
        () => repository.ask('s1', 'Next'),
      ).thenAnswer(
        (_) => Stream.value(
          AiDone(
            question: aiMessage('m3', AiSender.user, 'Next'),
            answer: aiMessage('m4', AiSender.assistant, 'Sure.'),
            remainingToday: 18,
          ),
        ),
      );
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wrong answer'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      expect(find.byTooltip('Reported'), findsOneWidget);
      // The thanks goes away by itself; it would cover the send button.
      await tester.pump(const Duration(seconds: 10));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Next');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      // The new answer can be reported; the one before it still says Reported.
      expect(find.byTooltip('Reported'), findsOneWidget);
      expect(find.byTooltip('Report'), findsOneWidget);
    });

    testWidgets('Other marks the comment as required for a screen reader, and the other reasons do not', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      withChat();
      stubReport();
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      String said() => tester
          .getSemantics(
            find.descendant(of: find.byKey(const Key('aiReport.comment')), matching: find.byType(TextField)),
          )
          .hint;
      await tester.tap(find.text('Wrong answer'));
      await tester.pump();
      expect(said(), isNot(contains('Required')));
      await tester.tap(find.text('Other'));
      await tester.pump();
      expect(said(), contains('Required'));
      handle.dispose();
    });

    testWidgets('the comment takes 1000 characters and no more', (tester) async {
      withChat();
      stubReport();
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wrong answer'));
      await tester.pump();
      await tester.enterText(find.byKey(const Key('aiReport.comment')), 'a' * 1001);
      await tester.pump();
      final field = tester.widget<TextField>(
        find.descendant(of: find.byKey(const Key('aiReport.comment')), matching: find.byType(TextField)),
      );
      expect(field.controller!.text.length, 1000);
    });

    testWidgets('Other needs a comment, and says so under the box', (tester) async {
      withChat();
      stubReport();
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Other'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      expect(find.text('Tell us what was wrong.'), findsOneWidget);
      verifyNever(
        () => repository.report(
          any(),
          messageId: any(named: 'messageId'),
          reason: any(named: 'reason'),
          comment: any(named: 'comment'),
        ),
      );
      await tester.enterText(find.byKey(const Key('aiReport.comment')), 'It said something odd');
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      verify(
        () => repository.report('s1', messageId: 'm2', reason: AiReportReason.other, comment: 'It said something odd'),
      ).called(1);
    });

    testWidgets('an answer reported before says so, and its button says Reported', (tester) async {
      withChat();
      stubReport(
        error: const ApiFailure(statusCode: 409, code: 'ALREADY_REPORTED', message: 'x'),
      );
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Suspicious or unsafe'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      expect(find.text('You have already reported this answer.'), findsOneWidget);
      expect(find.byTooltip('Reported'), findsOneWidget);
      // A reported answer cannot be reported again: its button does nothing.
      await tester.tap(find.byTooltip('Reported'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('aiReport.send')), findsNothing);
    });

    testWidgets('a failure keeps the sheet open with the reason to try again; Cancel closes it', (tester) async {
      withChat();
      stubReport(
        error: const ApiFailure(statusCode: 404, code: 'NOT_FOUND', message: 'x'),
      );
      await pumpChat(tester);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Wrong answer'));
      await tester.pump();
      await tester.tap(find.byKey(const Key('aiReport.send')));
      await tester.pumpAndSettle();
      expect(find.text("This answer is no longer in today's chat."), findsOneWidget);
      expect(find.text('Report this answer'), findsOneWidget);
      await tester.tap(find.byKey(const Key('aiReport.cancel')));
      await tester.pumpAndSettle();
      expect(find.text('Report this answer'), findsNothing);
      expect(find.byTooltip('Report'), findsOneWidget);
    });

    testWidgets('a new answer gets its Report button once it is stored', (tester) async {
      when(() => repository.ask('s1', 'Hi')).thenAnswer((_) => Stream.value(aiDone(question: 'Hi', answer: 'Hello!')));
      await pumpChat(tester);
      expect(find.byTooltip('Report'), findsNothing);
      await tester.enterText(find.byKey(const Key('aiChat.input')), 'Hi');
      await tester.tap(find.byKey(const Key('aiChat.send')));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('aiChat.report.m2')), findsOneWidget);
      // The person's own question, which the done event brings too, cannot be reported (a report of it is a 404).
      expect(find.text('Hi'), findsOneWidget);
      expect(find.byKey(const ValueKey('aiChat.report.m1')), findsNothing);
    });

    testWidgets('large text: the sheet and the button are not cut', (tester) async {
      withChat();
      await pumpChat(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester), isEmpty);
      await tester.tap(find.byTooltip('Report'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(clippedParagraphs(tester), isEmpty);
    });
  });
}
