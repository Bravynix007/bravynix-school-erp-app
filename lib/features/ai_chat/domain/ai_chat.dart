import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:equatable/equatable.dart';

/// Who wrote a message of the chat.
enum AiSender { user, assistant }

/// Why a parent reports an answer (API design 10.25).
enum AiReportReason {
  wrongAnswer(1),
  unsafe(2),
  other(3);

  new(this.code);

  /// The number the API takes.
  final int code;
}

/// One message of today's chat (API design 10.23a).
class AiMessage extends Equatable {
  const new({
    required this.id,
    required this.sender,
    required this.content,
    required this.createdAt,
    this.parts = const [],
  });

  final String id;
  final AiSender sender;

  /// The words; for a learning answer, its parts in plain words.
  final String content;
  final DateTime createdAt;

  /// What a learning answer is drawn from; none for anything else.
  final List<AiPart> parts;

  @override
  List<Object?> get props => [id, sender, content, createdAt, parts];
}

/// AI-01: the caller's own messages about one child today, oldest first, and how many questions are left today.
class AiConversation extends Equatable {
  const new({required this.messages, required this.dailyLimit, required this.remainingToday});

  final List<AiMessage> messages;
  final int dailyLimit;
  final int remainingToday;

  @override
  List<Object?> get props => [messages, dailyLimit, remainingToday];
}

/// What the stream of AI-03 says, in order (API design 10.24): [AiStarted], any number of [AiDelta] and, for a
/// learning answer, [AiPartReceived], then [AiDone] or [AiStreamFailed].
sealed class AiStreamEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The question was taken and its answer begins.
final class AiStarted extends AiStreamEvent {
  const new(this.questionId);

  final String questionId;

  @override
  List<Object?> get props => [questionId];
}

/// A few more words of the answer, to be joined with no change.
final class AiDelta extends AiStreamEvent {
  const new(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// One part of a learning answer, whole, just before its plain words come as [AiDelta].
final class AiPartReceived extends AiStreamEvent {
  const new(this.part);

  final AiPart part;

  @override
  List<Object?> get props => [part];
}

/// The answer is whole: both messages as they are stored, and what is left today. The event's new suggested questions
/// are not read: the chips only start a chat (PRD 7.15).
final class AiDone extends AiStreamEvent {
  const new({required this.question, required this.answer, required this.remainingToday});

  final AiMessage question;
  final AiMessage answer;
  final int remainingToday;

  @override
  List<Object?> get props => [question, answer, remainingToday];
}

/// The assistant could not answer (`AI_UNAVAILABLE`); the question was not counted and nothing was stored.
final class AiStreamFailed extends AiStreamEvent {
  const new({required this.code, required this.message});

  final String code;
  final String message;

  @override
  List<Object?> get props => [code, message];
}
