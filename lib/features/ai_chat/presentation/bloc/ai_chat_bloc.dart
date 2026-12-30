import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_lesson.dart';
import 'package:equatable/equatable.dart';

sealed class AiChatEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The chat is opened, and Try again after it could not be read.
final class AiChatStarted extends AiChatEvent {
  const new();
}

/// A question is sent: typed, spoken or tapped as a suggestion.
final class AiChatQuestionSent extends AiChatEvent {
  const new(this.text);

  final String text;

  @override
  List<Object?> get props => [text];
}

/// The person began to write a question (typed or heard): the suggestions step aside for the rest of the chat.
final class AiChatTypingStarted extends AiChatEvent {
  const new();
}

/// An answer was reported, or had been: its Report button says so from now on.
final class AiChatAnswerReported extends AiChatEvent {
  const new(this.messageId);

  final String messageId;

  @override
  List<Object?> get props => [messageId];
}

sealed class AiChatState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class AiChatLoading extends AiChatState {
  const new();
}

class AiChatFailed extends AiChatState {
  const new(this.failure);

  final ApiFailure failure;

  @override
  List<Object?> get props => [failure];
}

/// Today's chat. While a question is being answered, [pending] holds it, [streamed] the words that have come and
/// [streamedParts] the parts of a learning answer that have.
class AiChatReady extends AiChatState {
  const new({
    required this.messages,
    required this.suggestions,
    required this.remainingToday,
    required this.dailyLimit,
    this.pending,
    this.streamed = '',
    this.streamedParts = const [],
    this.failure,
    this.failedQuestion,
    this.reported = const {},
    this.suggestionsOpen = false,
  });

  final List<AiMessage> messages;
  final List<String> suggestions;
  final int remainingToday;
  final int dailyLimit;

  /// The question on its way, shown as the person's own message.
  final String? pending;

  /// The words of the answer that have arrived.
  final String streamed;

  /// The parts of a learning answer that have arrived; drawn in place of [streamed].
  final List<AiPart> streamedParts;

  /// Why the last question got no answer, and the question, which Try again sends once more.
  final ApiFailure? failure;
  final String? failedQuestion;

  /// The answers of this chat that the person has reported while it was open.
  final Set<String> reported;

  /// The suggestions are offered only to start a chat: while it has no messages and the person has neither written nor
  /// sent anything. Once closed they stay closed, even if the box is cleared or a question gets no answer.
  final bool suggestionsOpen;

  bool get answering => pending != null;

  /// The suggestion chips are shown: still open, some were read, and a question may be sent.
  bool get showsSuggestions => suggestionsOpen && suggestions.isNotEmpty && canAsk;

  /// The refusals that stand for the rest of the day or until someone changes a setting: every new question would get
  /// the same answer, so the chat stops taking them (a screen opened again reads the state afresh).
  static const _standingRefusals = {'AI_DAILY_LIMIT', 'AI_MONTHLY_LIMIT', 'AI_DISABLED', 'AI_PAUSED'};

  /// A question may be sent: none is being answered, some are left today, and nothing refused the chat.
  bool get canAsk => !answering && remainingToday > 0 && !_standingRefusals.contains(failure?.code);

  AiChatReady _with({
    List<AiMessage>? messages,
    int? remainingToday,
    String? pending,
    String streamed = '',
    List<AiPart> streamedParts = const [],
    ApiFailure? failure,
    String? failedQuestion,
    Set<String>? reported,
    bool? suggestionsOpen,
  }) => AiChatReady(
    messages: messages ?? this.messages,
    suggestions: suggestions,
    remainingToday: remainingToday ?? this.remainingToday,
    dailyLimit: dailyLimit,
    pending: pending,
    streamed: streamed,
    streamedParts: streamedParts,
    failure: failure,
    failedQuestion: failedQuestion,
    reported: reported ?? this.reported,
    suggestionsOpen: suggestionsOpen ?? this.suggestionsOpen,
  );

  /// The same state with one thing changed: the question on its way, what has come of its answer and the refusal stay.
  AiChatReady _keeping({Set<String>? reported, bool? suggestionsOpen}) => _with(
    pending: pending,
    streamed: streamed,
    streamedParts: streamedParts,
    failure: failure,
    failedQuestion: failedQuestion,
    reported: reported,
    suggestionsOpen: suggestionsOpen,
  );

  /// The answer so far, as more of it arrives.
  AiChatReady _arriving({required String streamed, required List<AiPart> parts}) =>
      _with(pending: pending, streamed: streamed, streamedParts: parts);

  /// The question got no answer. The daily limit also says that none are left, whatever was read before.
  AiChatReady _failed(ApiFailure failure, String question) => _with(
    remainingToday: failure.code == 'AI_DAILY_LIMIT' ? 0 : null,
    failure: failure,
    failedQuestion: question,
  );

  @override
  List<Object?> get props => [
    messages,
    suggestions,
    remainingToday,
    dailyLimit,
    pending,
    streamed,
    streamedParts,
    failure,
    failedQuestion,
    reported,
    suggestionsOpen,
  ];
}

/// The chat of a parent about one child (API design 10.23a, 10.24). The answer is shown as it arrives, word by word;
/// closing the screen stops the answer and the server does not count it.
class AiChatBloc extends Bloc<AiChatEvent, AiChatState> {
  new(this._chat, this.studentId) : super(const AiChatLoading()) {
    on<AiChatStarted>(_onStarted);
    on<AiChatQuestionSent>(_onQuestionSent);
    on<AiChatAnswerReported>(_onAnswerReported);
    on<AiChatTypingStarted>(_onTypingStarted);
  }

  final AiChatRepository _chat;
  final String studentId;

  Future<void> _onStarted(AiChatStarted event, Emitter<AiChatState> emit) async {
    emit(const AiChatLoading());
    try {
      final conversation = await _chat.today(studentId);
      emit(
        AiChatReady(
          messages: conversation.messages,
          suggestions: await _suggestions(),
          remainingToday: conversation.remainingToday,
          dailyLimit: conversation.dailyLimit,
          suggestionsOpen: conversation.messages.isEmpty,
        ),
      );
    } on ApiFailure catch (failure) {
      emit(AiChatFailed(failure));
    }
  }

  /// The chips are a help: the chat opens without them when they cannot be read.
  Future<List<String>> _suggestions() async {
    try {
      return await _chat.suggestions(studentId);
    } on ApiFailure {
      return const [];
    }
  }

  void _onTypingStarted(AiChatTypingStarted event, Emitter<AiChatState> emit) {
    final current = state;
    if (current is! AiChatReady || !current.suggestionsOpen) return;
    emit(current._keeping(suggestionsOpen: false));
  }

  void _onAnswerReported(AiChatAnswerReported event, Emitter<AiChatState> emit) {
    final current = state;
    if (current is! AiChatReady) return;
    emit(current._keeping(reported: {...current.reported, event.messageId}));
  }

  Future<void> _onQuestionSent(AiChatQuestionSent event, Emitter<AiChatState> emit) async {
    final current = state;
    final text = event.text.trim();
    if (current is! AiChatReady || !current.canAsk || text.isEmpty) return;
    var latest = current._with(pending: text, suggestionsOpen: false);
    emit(latest);
    var streamed = '';
    var parts = const <AiPart>[];
    await emit.forEach<AiStreamEvent>(
      _chat.ask(studentId, text),
      onData: (streamEvent) {
        return latest = switch (streamEvent) {
          AiStarted() => latest,
          AiDelta(:final text) => latest._arriving(streamed: streamed += text, parts: parts),
          AiPartReceived(:final part) => latest._arriving(streamed: streamed, parts: parts = [...parts, part]),
          AiDone(:final question, :final answer, :final remainingToday) => latest._with(
            messages: [...latest.messages, question, answer],
            remainingToday: remainingToday,
          ),
          AiStreamFailed(:final code, :final message) => latest._failed(
            ApiFailure(statusCode: 503, code: code, message: message),
            text,
          ),
        };
      },
      onError: (error, _) {
        return latest = latest._failed(error is ApiFailure ? error : const ApiFailure.unexpected(0), text);
      },
    );
    // A stream that ends with no answer and no error is a connection that broke.
    if (!emit.isDone && latest.answering) {
      emit(latest._failed(const ApiFailure.network(), text));
    }
  }
}
