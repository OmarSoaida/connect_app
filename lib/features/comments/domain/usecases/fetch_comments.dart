import '../entities/comment.dart';
import '../repositories/comments_repository.dart';

/// Use case for fetching comments
class FetchComments {
  final CommentsRepository repository;

  FetchComments(this.repository);

  /// Get a stream of comments for a post
  Stream<List<Comment>> forPost(String postId) {
    return repository.getPostCommentsStream(postId);
  }

  /// Get a stream of comments for a story
  Stream<List<Comment>> forStory(String storyId) {
    return repository.getStoryCommentsStream(storyId);
  }

  /// Get comment count for a post
  Future<int> getPostCommentCount(String postId) {
    return repository.getPostCommentCount(postId);
  }

  /// Get comment count for a story
  Future<int> getStoryCommentCount(String storyId) {
    return repository.getStoryCommentCount(storyId);
  }
}
