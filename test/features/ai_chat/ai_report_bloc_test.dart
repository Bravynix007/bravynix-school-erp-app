import 'package:bloc_test/bloc_test.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/presentation/bloc/ai_report_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../helpers/mocks.dart';

void main() {
  late MockAiChatRepository repository;

  setUpAll(() => registerFallbackValue(AiReportReason.other));

  setUp(() {
    repository = MockAiChatRepository();
    when(
      () => repository.report(
        any(),
        messageId: any(named: 'messageId'),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).thenAnswer((_) async {});
  });

  AiReportBloc bloc() => AiReportBloc(repository, studentId: 's1', messageId: 'm2');

  blocTest<AiReportBloc, AiReportState>(
    'sends the reason with the comment, trimmed',
    build: bloc,
    act: (b) => b.add(const AiReportSubmitted(reason: AiReportReason.wrongAnswer, comment: '  The date is wrong  ')),
    expect: () => [const AiReportSending(), const AiReportDone()],
    verify: (_) => verify(
      () => repository.report('s1', messageId: 'm2', reason: AiReportReason.wrongAnswer, comment: 'The date is wrong'),
    ).called(1),
  );

  blocTest<AiReportBloc, AiReportState>(
    'sends no comment of spaces for a reason that does not need one',
    build: bloc,
    act: (b) => b.add(const AiReportSubmitted(reason: AiReportReason.unsafe, comment: '   ')),
    expect: () => [const AiReportSending(), const AiReportDone()],
    verify: (_) => verify(
      () => repository.report('s1', messageId: 'm2', reason: AiReportReason.unsafe, comment: ''),
    ).called(1),
  );

  blocTest<AiReportBloc, AiReportState>(
    'asks for a comment when the reason is Other, and sends nothing',
    build: bloc,
    act: (b) => b.add(const AiReportSubmitted(reason: AiReportReason.other, comment: '  ')),
    expect: () => [
      const AiReportEditing(ApiFailure.invalid([FieldError.required('comment')])),
    ],
    verify: (_) => verifyNever(
      () => repository.report(
        any(),
        messageId: any(named: 'messageId'),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ),
  );

  blocTest<AiReportBloc, AiReportState>(
    'an answer reported before is told as done, in other words',
    setUp: () => when(
      () => repository.report(
        any(),
        messageId: any(named: 'messageId'),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).thenThrow(const ApiFailure(statusCode: 409, code: 'ALREADY_REPORTED', message: 'x')),
    build: bloc,
    act: (b) => b.add(const AiReportSubmitted(reason: AiReportReason.wrongAnswer)),
    expect: () => [const AiReportSending(), const AiReportDone(alreadyReported: true)],
  );

  blocTest<AiReportBloc, AiReportState>(
    'any other failure goes back to the form with the reason, to be sent again',
    setUp: () => when(
      () => repository.report(
        any(),
        messageId: any(named: 'messageId'),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).thenThrow(const ApiFailure.network()),
    build: bloc,
    act: (b) => b.add(const AiReportSubmitted(reason: AiReportReason.wrongAnswer)),
    expect: () => [const AiReportSending(), const AiReportEditing(ApiFailure.network())],
  );

  blocTest<AiReportBloc, AiReportState>(
    'a second send while the first is on its way or done is ignored',
    build: bloc,
    act: (b) => b
      ..add(const AiReportSubmitted(reason: AiReportReason.wrongAnswer))
      ..add(const AiReportSubmitted(reason: AiReportReason.wrongAnswer)),
    expect: () => [const AiReportSending(), const AiReportDone()],
    verify: (_) => verify(
      () => repository.report(
        any(),
        messageId: any(named: 'messageId'),
        reason: any(named: 'reason'),
        comment: any(named: 'comment'),
      ),
    ).called(1),
  );
}
