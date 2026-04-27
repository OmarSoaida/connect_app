import 'package:equatable/equatable.dart';

enum CommentType {
  post,
  story,
}

class Comment extends Equatable {
  final String id;
  final String userId;
  final String? postId;
  final String? storyId;
  final String content;
  final DateTime createdAt;
  final DateTime updatedAt;

  const Comment({
    required this.id,
    required this.userId,
    this.postId,
    this.storyId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Get the type of comment (post or story)
  CommentType get type => postId != null ? CommentType.post : CommentType.story;

  /// Get the target ID (either post or story ID)
  String get targetId => postId ?? storyId ?? '';

  @override
  List<Object?> get props => [
        id,
        userId,
        postId,
        storyId,
        content,
        createdAt,
        updatedAt,
      ];
}
