import '../entities/comment.dart';

/// Repository interface for comments operations
abstract class CommentsRepository {
  /// Get a stream of comments for a post
  Stream<List<Comment>> getPostCommentsStream(String postId);

  /// Get a stream of comments for a story
  Stream<List<Comment>> getStoryCommentsStream(String storyId);

  /// Add a comment to a post
  Future<Comment> addPostComment({
    required String postId,
    required String userId,
    required String content,
  });

  /// Add a comment to a story
  Future<Comment> addStoryComment({
    required String storyId,
    required String userId,
    required String content,
  });

  /// Delete a comment
  Future<void> deleteComment(String commentId);

  /// Update a comment
  Future<Comment> updateComment({
    required String commentId,
    required String content,
  });

  /// Get comment count for a post
  Future<int> getPostCommentCount(String postId);

  /// Get comment count for a story
  Future<int> getStoryCommentCount(String storyId);
}
