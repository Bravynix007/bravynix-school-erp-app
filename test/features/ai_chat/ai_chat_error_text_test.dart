import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/view/ai_chat_error_text.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Try again is offered only where sending the question again may work', () {
    for (final code in [
      'AI_DISABLED',
      'AI_DAILY_LIMIT',
      'AI_MONTHLY_LIMIT',
      'AI_PAUSED',
      'CHILD_ACCESS_BLOCKED',
      'SECTION_BLOCKED',
      'FORBIDDEN',
      'NOT_FOUND',
    ]) {
      test('not for $code, which stands', () {
        expect(aiChatCanRetry(ApiFailure(statusCode: 403, code: code, message: code)), isFalse);
      });
    }

    for (final code in ['AI_UNAVAILABLE', 'NETWORK_ERROR', 'INTERNAL_ERROR']) {
      test('for $code', () {
        expect(aiChatCanRetry(ApiFailure(statusCode: 503, code: code, message: code)), isTrue);
      });
    }
  });
}
