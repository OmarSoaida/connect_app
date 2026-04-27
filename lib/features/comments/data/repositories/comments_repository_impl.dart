import '../../domain/entities/comment.dart';
import '../../domain/repositories/comments_repository.dart';
import '../datasources/comments_remote_datasource.dart';

/// Implementation of CommentsRepository
class CommentsRepositoryImpl implements CommentsRepository {
  final CommentsRemoteDatasource remoteDatasource;

  CommentsRepositoryImpl(this.remoteDatasource);

  @override
  Stream<List<Comment>> getPostCommentsStream(String postId) {
    try {
      return remoteDatasource.getPostCommentsStream(postId).map(
            (models) => models.map((model) => model.toEntity()).toList(),
          );
    } catch (e) {
      print('❌ Get post comments stream error: $e');
      return Stream.value([]);
    }
  }

  @override
  Stream<List<Comment>> getStoryCommentsStream(String storyId) {
    try {
      return remoteDatasource.getStoryCommentsStream(storyId).map(
            (models) => models.map((model) => model.toEntity()).toList(),
          );
    } catch (e) {
      print('❌ Get story comments stream error: $e');
      return Stream.value([]);
    }
  }

  @override
  Future<Comment> addPostComment({
    required String postId,
    required String userId,
    required String content,
  }) async {
    try {
      final commentModel = await remoteDatasource.addPostComment(
        postId: postId,
        userId: userId,
        content: content,
      );
      return commentModel.toEntity();
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  @override
  Future<Comment> addStoryComment({
    required String storyId,
    required String userId,
    required String content,
  }) async {
    try {
      final commentModel = await remoteDatasource.addStoryComment(
        storyId: storyId,
        userId: userId,
        content: content,
      );
      return commentModel.toEntity();
    } catch (e) {
      throw Exception('Failed to add comment: $e');
    }
  }

  @override
  Future<void> deleteComment(String commentId) async {
    try {
      await remoteDatasource.deleteComment(commentId);
    } catch (e) {
      throw Exception('Failed to delete comment: $e');
    }
  }

  @override
  Future<Comment> updateComment({
    required String commentId,
    required String content,
  }) async {
    try {
      final commentModel = await remoteDatasource.updateComment(
        commentId: commentId,
        content: content,
      );
      return commentModel.toEntity();
    } catch (e) {
      throw Exception('Failed to update comment: $e');
    }
  }

  @override
  Future<int> getPostCommentCount(String postId) async {
    try {
      return await remoteDatasource.getPostCommentCount(postId);
    } catch (e) {
      print('❌ Get post comment count error: $e');
      return 0;
    }
  }

  @override
  Future<int> getStoryCommentCount(String storyId) async {
    try {
      return await remoteDatasource.getStoryCommentCount(storyId);
    } catch (e) {
      print('❌ Get story comment count error: $e');
      return 0;
    }
  }
}
