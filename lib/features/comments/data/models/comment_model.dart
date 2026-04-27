import '../../domain/entities/comment.dart';

/// Data model for Comment with JSON serialization
class CommentModel extends Comment {
  const CommentModel({
    required super.id,
    required super.userId,
    super.postId,
    super.storyId,
    required super.content,
    required super.createdAt,
    required super.updatedAt,
  });

  /// Create CommentModel from JSON
  factory CommentModel.fromJson(Map<String, dynamic> json) {
    return CommentModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      postId: json['post_id'] as String?,
      storyId: json['story_id'] as String?,
      content: json['content'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );
  }

  /// Convert CommentModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'post_id': postId,
      'story_id': storyId,
      'content': content,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  /// Create CommentModel from Comment entity
  factory CommentModel.fromEntity(Comment comment) {
    return CommentModel(
      id: comment.id,
      userId: comment.userId,
      postId: comment.postId,
      storyId: comment.storyId,
      content: comment.content,
      createdAt: comment.createdAt,
      updatedAt: comment.updatedAt,
    );
  }

  /// Convert to Comment entity
  Comment toEntity() {
    return Comment(
      id: id,
      userId: userId,
      postId: postId,
      storyId: storyId,
      content: content,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
