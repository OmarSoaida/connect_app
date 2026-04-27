import '../entities/comment.dart';
import '../repositories/comments_repository.dart';

/// Use case for adding a comment
class AddComment {
  final CommentsRepository repository;

  AddComment(this.repository);

  /// Add a comment to a post
  Future<Comment> toPost({
    required String postId,
    required String userId,
    required String content,
  }) async {
    if (content.trim().isEmpty) {
      throw Exception('Comment content cannot be empty');
    }

    if (content.length > 1000) {
      throw Exception('Comment is too long (max 1000 characters)');
    }

    return await repository.addPostComment(
      postId: postId,
      userId: userId,
      content: content.trim(),
    );
  }

  /// Add a comment to a story
  Future<Comment> toStory({
    required String storyId,
    required String userId,
    required String content,
  }) async {
    if (content.trim().isEmpty) {
      throw Exception('Comment content cannot be empty');
    }

    if (content.length > 1000) {
      throw Exception('Comment is too long (max 1000 characters)');
    }

    return await repository.addStoryComment(
      storyId: storyId,
      userId: userId,
      content: content.trim(),
    );
  }
}
