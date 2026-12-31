import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';

AiMessage aiMessage(String id, AiSender sender, String content) =>
    AiMessage(id: id, sender: sender, content: content, createdAt: DateTime.utc(2026, 12, 14, 9));

AiConversation aiConversation({List<AiMessage> messages = const [], int remainingToday = 20}) =>
    AiConversation(messages: messages, dailyLimit: 20, remainingToday: remainingToday);

/// The whole answer of one question, as the stream ends.
AiDone aiDone({String question = 'What is photosynthesis?', String answer = 'Plants make food.', int remaining = 19}) =>
    AiDone(
      question: aiMessage('m1', AiSender.user, question),
      answer: aiMessage('m2', AiSender.assistant, answer),
      remainingToday: remaining,
    );

const quarter = AiMaths(tex: r'\frac{1}{4}', plain: '¼', spoken: 'one by four');

/// A lesson with a part of each kind.
const lesson = <AiPart>[
  AiTextPart(AiTextKind.example, 'Cut one roti into 4 equal pieces and eat 1.'),
  AiPicturePart(
    AiFraction(bar: false, parts: 4, shaded: 1, shadedLabel: 'eaten', restLabel: '3 pieces left'),
    alt: 'A roti in 4 pieces with 1 eaten',
  ),
  AiFormulaPart(quarter, caption: '1 piece out of 4'),
  AiStepsPart([AiStep.sentence('Count all the pieces.'), AiStep.maths(quarter)]),
  AiTextPart(AiTextKind.explanation, 'The bottom number counts all the pieces.'),
  AiTextPart(AiTextKind.yourTurn, 'If you eat one more, what fraction is eaten?'),
];

/// The answer of a learning question, as today's chat holds it.
AiMessage aiLessonMessage(String id, {List<AiPart> parts = lesson, String content = 'In plain words.'}) => AiMessage(
  id: id,
  sender: AiSender.assistant,
  content: content,
  createdAt: DateTime.utc(2026, 12, 14, 9),
  parts: parts,
);
