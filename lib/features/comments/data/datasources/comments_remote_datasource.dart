import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/comment_model.dart';

/// Remote datasource for comments using Supabase
class CommentsRemoteDatasource {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Get comments stream for a post
  Stream<List<CommentModel>> getPostCommentsStream(String postId) {
    try {
      return _supabase
          .from('comments')
          .stream(primaryKey: ['id'])
          .eq('post_id', postId)
          .order('created_at', ascending: true)
          .map((data) {
            return data.map((json) => CommentModel.fromJson(json)).toList();
          });
    } catch (e) {
      print('❌ Comments stream error: $e');
      return Stream.value([]);
    }
  }

  /// Get comments stream for a story
  Stream<List<CommentModel>> getStoryCommentsStream(String storyId) {
    try {
      return _supabase
          .from('comments')
          .stream(primaryKey: ['id'])
          .eq('story_id', storyId)
          .order('created_at', ascending: true)
          .map((data) {
            return data.map((json) => CommentModel.fromJson(json)).toList();
          });
    } catch (e) {
      print('❌ Comments stream error: $e');
      return Stream.value([]);
    }
  }

  /// Add a comment to a post
  Future<CommentModel> addPostComment({
    required String postId,
    required String userId,
    required String content,
  }) async {
    try {
      final now = DateTime.now().toUtc();

      final commentData = {
        'user_id': userId,
        'post_id': postId,
        'story_id': null,
        'content': content,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final response = await _supabase
          .from('comments')
          .insert(commentData)
          .select()
          .single();

      return CommentModel.fromJson(response);
    } catch (e) {
      print('❌ Add post comment error: $e');
      rethrow;
    }
  }

  /// Add a comment to a story
  Future<CommentModel> addStoryComment({
    required String storyId,
    required String userId,
    required String content,
  }) async {
    try {
      final now = DateTime.now().toUtc();

      final commentData = {
        'user_id': userId,
        'post_id': null,
        'story_id': storyId,
        'content': content,
        'created_at': now.toIso8601String(),
        'updated_at': now.toIso8601String(),
      };

      final response = await _supabase
          .from('comments')
          .insert(commentData)
          .select()
          .single();

      return CommentModel.fromJson(response);
    } catch (e) {
      print('❌ Add story comment error: $e');
      rethrow;
    }
  }

  /// Delete a comment
  Future<void> deleteComment(String commentId) async {
    try {
      await _supabase.from('comments').delete().eq('id', commentId);
    } catch (e) {
      print('❌ Delete comment error: $e');
      rethrow;
    }
  }

  /// Update a comment
  Future<CommentModel> updateComment({
    required String commentId,
    required String content,
  }) async {
    try {
      final now = DateTime.now().toUtc();

      final response = await _supabase
          .from('comments')
          .update({
            'content': content,
            'updated_at': now.toIso8601String(),
          })
          .eq('id', commentId)
          .select()
          .single();

      return CommentModel.fromJson(response);
    } catch (e) {
      print('❌ Update comment error: $e');
      rethrow;
    }
  }

  /// Get comment count for a post
  Future<int> getPostCommentCount(String postId) async {
    try {
      final response =
          await _supabase.from('comments').select('id').eq('post_id', postId);

      return (response as List).length;
    } catch (e) {
      print('❌ Get post comment count error: $e');
      return 0;
    }
  }

  /// Get comment count for a story
  Future<int> getStoryCommentCount(String storyId) async {
    try {
      final response =
          await _supabase.from('comments').select('id').eq('story_id', storyId);

      return (response as List).length;
    } catch (e) {
      print('❌ Get story comment count error: $e');
      return 0;
    }
  }
}
