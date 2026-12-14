import 'package:bravynix_school_erp/features/ai_chat/domain/ai_chat.dart';
import 'package:equatable/equatable.dart';

/// Where a report stands (API design 10.25): New until BravyNix looks at it, then In review, then Resolved.
enum AiReportStatus {
  fresh(1),
  inReview(2),
  resolved(3);

  new(this.code);

  /// The number the API sends and takes.
  final int code;

  /// The status the API names, or null for one the app does not know.
  static AiReportStatus? fromCode(Object? code) {
    for (final status in values) {
      if (status.code == code) return status;
    }
    return null;
  }
}

/// One report of an answer of the assistant, as an Owner or an Admin reads it (AI-05, AI-06): which school, why, what
/// the parent wrote, the answer that was reported, and what BravyNix did about it. The chat of that day is never here.
class AiReport extends Equatable {
  const new({
    required this.id,
    required this.createdAt,
    required this.institutionName,
    required this.reason,
    required this.status,
    this.comment,
    this.reportedAnswer,
    this.resolutionNote,
    this.statusChangedAt,
    this.chatPurgedAt,
  });

  final String id;
  final DateTime createdAt;
  final String institutionName;
  final AiReportReason reason;
  final AiReportStatus status;
  final String? comment;

  /// The answer that was reported; null once the report is resolved, when it is deleted.
  final String? reportedAnswer;

  /// What BravyNix did, written when the report was resolved.
  final String? resolutionNote;
  final DateTime? statusChangedAt;
  final DateTime? chatPurgedAt;

  @override
  List<Object?> get props => [
    id,
    createdAt,
    institutionName,
    reason,
    status,
    comment,
    reportedAnswer,
    resolutionNote,
    statusChangedAt,
    chatPurgedAt,
  ];
}

/// A page of reports, newest first. [nextCursor] is null on the last page.
class AiReportsBatch extends Equatable {
  const new(this.items, {this.nextCursor});

  final List<AiReport> items;
  final String? nextCursor;

  @override
  List<Object?> get props => [items, nextCursor];
}
