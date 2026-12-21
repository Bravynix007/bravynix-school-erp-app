import 'package:bravynix_school_erp/core/network/api_client.dart';
import 'package:bravynix_school_erp/core/network/endpoints.dart';
import 'package:bravynix_school_erp/features/ai_chat/data/ai_chat_models.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';

class AiChatRepositoryImpl implements AiChatRepository {
  const new({required this._api});

  final ApiClient _api;

  @override
  Future<AiConversation> today(String studentId) =>
      _api.data(APIEndpoint.aiConversationsToday, query: {'studentId': studentId}, parse: AiChatModels.conversation);

  @override
  Future<List<String>> suggestions(String studentId) =>
      _api.data(APIEndpoint.aiSuggestions, query: {'studentId': studentId}, parse: AiChatModels.suggestions);

  @override
  Stream<AiStreamEvent> ask(String studentId, String message) => _api.serverEvents(
    APIEndpoint.aiMessages,
    body: {'studentId': studentId, 'message': message},
    parse: AiChatModels.streamEvent,
  );

  @override
  Future<void> report(
    String studentId, {
    required String messageId,
    required AiReportReason reason,
    String? comment,
  }) => _api.data(
    APIEndpoint.aiChatReports,
    method: HttpMethod.post,
    body: AiChatModels.reportBody(studentId: studentId, messageId: messageId, reason: reason, comment: comment),
    parse: (_) {},
  );
}
