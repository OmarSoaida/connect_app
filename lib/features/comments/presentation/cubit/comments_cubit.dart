import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/comment.dart';
import '../../domain/usecases/add_comment.dart';
import '../../domain/usecases/fetch_comments.dart';
import '../../domain/usecases/delete_comment.dart';
import 'comments_state.dart';

/// Cubit for managing comments state
class CommentsCubit extends Cubit<CommentsState> {
  final FetchComments fetchComments;
  final AddComment addComment;
  final DeleteComment deleteComment;

  StreamSubscription<List<Comment>>? _commentsSubscription;

  CommentsCubit({
    required this.fetchComments,
    required this.addComment,
    required this.deleteComment,
  }) : super(CommentsInitial());

  /// Load comments for a post
  void loadPostComments(String postId) {
    emit(CommentsLoading());

    // Cancel previous subscription
    _commentsSubscription?.cancel();

    // Subscribe to comments stream
    _commentsSubscription = fetchComments.forPost(postId).listen(
      (comments) {
        emit(CommentsLoaded(
          comments: comments,
          commentCount: comments.length,
        ));
      },
      onError: (error) {
        emit(CommentsError('Failed to load comments: $error'));
      },
    );
  }

  /// Load comments for a story
  void loadStoryComments(String storyId) {
    emit(CommentsLoading());

    // Cancel previous subscription
    _commentsSubscription?.cancel();

    // Subscribe to comments stream
    _commentsSubscription = fetchComments.forStory(storyId).listen(
      (comments) {
        emit(CommentsLoaded(
          comments: comments,
          commentCount: comments.length,
        ));
      },
      onError: (error) {
        emit(CommentsError('Failed to load comments: $error'));
      },
    );
  }

  /// Add a comment to a post
  Future<void> addPostComment({
    required String postId,
    required String userId,
    required String content,
  }) async {
    try {
      emit(CommentAdding());

      final comment = await addComment.toPost(
        postId: postId,
        userId: userId,
        content: content,
      );

      emit(CommentAdded(comment));
    } catch (e) {
      emit(CommentAddError('Failed to add comment: $e'));
    }
  }

  /// Add a comment to a story
  Future<void> addStoryComment({
    required String storyId,
    required String userId,
    required String content,
  }) async {
    try {
      emit(CommentAdding());

      final comment = await addComment.toStory(
        storyId: storyId,
        userId: userId,
        content: content,
      );

      emit(CommentAdded(comment));
    } catch (e) {
      emit(CommentAddError('Failed to add comment: $e'));
    }
  }

  /// Delete a comment
  Future<void> delete(String commentId) async {
    try {
      await deleteComment(commentId);
      // Comments will automatically update via stream
    } catch (e) {
      emit(CommentsError('Failed to delete comment: $e'));
    }
  }

  @override
  Future<void> close() {
    _commentsSubscription?.cancel();
    return super.close();
  }
}
