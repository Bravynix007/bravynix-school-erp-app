import 'dart:convert';

import 'package:bravynix_school_erp/core/network/json_shape.dart';
import 'package:bravynix_school_erp/core/network/sse_parser.dart';
import 'package:bravynix_school_erp/features/ai_chat/data/ai_lesson_models.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';

/// JSON → domain for AI-01 to AI-03. Unknown fields are ignored, as /v1 only ever adds fields (API design 5.2).
abstract final class AiChatModels {
  static AiMessage message(Object? raw, {AiSender? sender}) {
    final json = jsonObject(raw);
    return AiMessage(
      id: json['id'] as String,
      sender: sender ?? (json['sender'] == 'user' ? AiSender.user : AiSender.assistant),
      content: json['content'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      parts: AiLessonModels.parts(json['parts']),
    );
  }

  static AiConversation conversation(Object? raw) {
    final json = jsonObject(raw);
    return AiConversation(
      messages: [for (final item in jsonList(json['messages'])) message(item)],
      dailyLimit: (json['dailyLimit'] as num).toInt(),
      remainingToday: (json['remainingToday'] as num).toInt(),
    );
  }

  static List<String> suggestions(Object? raw) => [
    for (final item in jsonList(jsonObject(raw)['suggestions'])) item as String,
  ];

  /// The body of AI-04; a comment of spaces only is no comment.
  static Map<String, Object?> reportBody({
    required String studentId,
    required String messageId,
    required AiReportReason reason,
    String? comment,
  }) {
    final text = comment?.trim();
    return {
      'studentId': studentId,
      'messageId': messageId,
      'reason': reason.code,
      if (text != null && text.isNotEmpty) 'comment': text,
    };
  }

  /// One event of the stream; an event the app does not know is skipped (`null`), so a later version may add some.
  static AiStreamEvent? streamEvent(SseEvent event) {
    final json = jsonObject(jsonDecode(event.data));
    return switch (event.event) {
      'start' => AiStarted(json['questionId'] as String),
      'delta' => AiDelta(json['text'] as String),
      'part' => AiPartReceived(AiLessonModels.part(json['part'])),
      'done' => AiDone(
        question: message(json['question'], sender: AiSender.user),
        answer: message(json['answer'], sender: AiSender.assistant),
        remainingToday: (json['remainingToday'] as num).toInt(),
      ),
      'error' => AiStreamFailed(code: json['code'] as String, message: (json['message'] as String?) ?? ''),
      _ => null,
    };
  }
}
