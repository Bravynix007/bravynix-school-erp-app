import 'package:bloc/bloc.dart';
import 'package:bravynix_school_erp/core/network/api_failure.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat_repository.dart';
import 'package:equatable/equatable.dart';

sealed class AiReportEvent extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

/// The person chose a reason, maybe wrote a comment, and sent the report.
final class AiReportSubmitted extends AiReportEvent {
  const new({required this.reason, this.comment = ''});

  final AiReportReason reason;
  final String comment;

  @override
  List<Object?> get props => [reason, comment];
}

sealed class AiReportState extends Equatable {
  const new();

  @override
  List<Object?> get props => [];
}

class AiReportEditing extends AiReportState {
  const new([this.failure]);

  /// Why the last send did not work: a comment missing for "Other" (a field error), or what the server said.
  final ApiFailure? failure;

  @override
  List<Object?> get props => [failure];
}

class AiReportSending extends AiReportState {
  const new();
}

/// The report is with BravyNix. [alreadyReported] is true when the answer had been reported before (409), which the
/// person is told in other words.
class AiReportDone extends AiReportState {
  const new({this.alreadyReported = false});

  final bool alreadyReported;

  @override
  List<Object?> get props => [alreadyReported];
}

/// Reports one answer (API design 10.25).
class AiReportBloc extends Bloc<AiReportEvent, AiReportState> {
  new(this._chat, {required this.studentId, required this.messageId}) : super(const AiReportEditing()) {
    on<AiReportSubmitted>(_onSubmitted);
  }

  final AiChatRepository _chat;
  final String studentId;
  final String messageId;

  Future<void> _onSubmitted(AiReportSubmitted event, Emitter<AiReportState> emit) async {
    if (state is! AiReportEditing) return;
    final comment = event.comment.trim();
    if (event.reason == AiReportReason.other && comment.isEmpty) {
      emit(const AiReportEditing(ApiFailure.invalid([FieldError.required('comment')])));
      return;
    }
    emit(const AiReportSending());
    try {
      await _chat.report(studentId, messageId: messageId, reason: event.reason, comment: comment);
      emit(const AiReportDone());
    } on ApiFailure catch (failure) {
      emit(failure.code == 'ALREADY_REPORTED' ? const AiReportDone(alreadyReported: true) : AiReportEditing(failure));
    }
  }
}
