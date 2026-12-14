import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';

AiMessage aiMessage(String id, AiSender sender, String content) =>
    AiMessage(id: id, sender: sender, content: content, createdAt: DateTime.utc(2026, 12, 14, 9));

AiConversation aiConversation({List<AiMessage> messages = const [], int remainingToday = 20}) =>
    AiConversation(messages: messages, dailyLimit: 20, remainingToday: remainingToday);

/// The whole answer of one question, as the stream ends.
AiDone aiDone({String question = 'What is photosynthesis?', String answer = 'Plants make food.', int remaining = 19}) =>
    AiDone(
      question: aiMessage('m1', AiSender.user, question),
      answer: aiMessage('m2', AiSender.assistant, answer),
      suggestions: const ['Explain it simply'],
      remainingToday: remaining,
    );
