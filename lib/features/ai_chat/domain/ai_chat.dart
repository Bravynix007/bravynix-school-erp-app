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
  const new({required this.id, required this.sender, required this.content, required this.createdAt});

  final String id;
  final AiSender sender;
  final String content;
  final DateTime createdAt;

  @override
  List<Object?> get props => [id, sender, content, createdAt];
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

/// What the stream of AI-03 says, in order (API design 10.24): [AiStarted], any number of [AiDelta], then [AiDone] or
/// [AiStreamFailed].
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

/// The answer is whole: both messages as they are stored, new suggested questions and what is left today.
final class AiDone extends AiStreamEvent {
  const new({required this.question, required this.answer, required this.suggestions, required this.remainingToday});

  final AiMessage question;
  final AiMessage answer;
  final List<String> suggestions;
  final int remainingToday;

  @override
  List<Object?> get props => [question, answer, suggestions, remainingToday];
}

/// The assistant could not answer (`AI_UNAVAILABLE`); the question was not counted and nothing was stored.
final class AiStreamFailed extends AiStreamEvent {
  const new({required this.code, required this.message});

  final String code;
  final String message;

  @override
  List<Object?> get props => [code, message];
}
