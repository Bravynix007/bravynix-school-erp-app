import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';

/// The assistant for a parent and their child (API design 10.23a, 10.24). Methods throw [ApiFailure].
abstract class AiChatRepository {
  /// AI-01: today's chat about the child. 404 for a child that is not theirs, 403 `CHILD_ACCESS_BLOCKED`, 423
  /// `SECTION_BLOCKED`.
  Future<AiConversation> today(String studentId);

  /// AI-02: two or three questions to offer, which follow the child's data.
  Future<List<String>> suggestions(String studentId);

  /// AI-03: asks [message] about the child and streams the answer. A refusal before the stream (403 `AI_DISABLED`, 429
  /// `AI_DAILY_LIMIT`, 429 `AI_MONTHLY_LIMIT`, 503 `AI_PAUSED`, and the child's own errors) is thrown as an
  /// [ApiFailure] by the first read of the stream. Cancelling the subscription stops the answer, and the server does
  /// not count it.
  Stream<AiStreamEvent> ask(String studentId, String message);

  /// AI-04: reports an answer of today's chat. [comment] is required for [AiReportReason.other]. 404 for a child that is
  /// not theirs or an answer that is not in today's chat, 409 `ALREADY_REPORTED`.
  Future<void> report(
    String studentId, {
    required String messageId,
    required AiReportReason reason,
    String? comment,
  });
}
