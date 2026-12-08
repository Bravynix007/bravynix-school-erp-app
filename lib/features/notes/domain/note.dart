import 'package:equatable/equatable.dart';

/// One of the person's own notes (NOTE-01): private, so no other person or role reads it.
class Note extends Equatable {
  const new({
    required this.id,
    required this.content,
    required this.isPinned,
    required this.createdAt,
    required this.updatedAt,
    this.title,
  });

  final String id;

  /// Optional: a note may be only its text.
  final String? title;
  final String content;
  final bool isPinned;
  final DateTime createdAt;
  final DateTime updatedAt;

  @override
  List<Object?> get props => [id, title, content, isPinned, createdAt, updatedAt];
}
