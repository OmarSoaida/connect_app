// lib/posts/posts_cubit.dart
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb; // ✅ Added for Web check
import 'package:image_picker/image_picker.dart'; // ✅ Added for XFile
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'posts_state.dart';

class PostsCubit extends Cubit<PostsState> {
  final SupabaseClient _client = Supabase.instance.client;
  StreamSubscription<List<Map<String, dynamic>>>? _postsSubscription;
  final User? _currentUser;

  PostsCubit()
      : _currentUser = Supabase.instance.client.auth.currentUser,
        super(const PostsInitial()) {
    _subscribeToPosts();
  }

  /// Subscribe to posts stream from Supabase
  void _subscribeToPosts() {
    _postsSubscription?.cancel();

    try {
      _postsSubscription = _client
          .from('posts')
          .stream(primaryKey: ['id'])
          .order('created_at')
          .asyncMap((posts) async {
            // Enrich each post with comment count
            final enrichedPosts = await Future.wait(
              posts.map((post) async {
                try {
                  final commentCount = await _client
                      .from('comments')
                      .select('id')
                      .eq('post_id', post['id'])
                      .count();

                  return {
                    ...post,
                    'comments_count': commentCount.count,
                  };
                } catch (e) {
                  print(
                      'Error fetching comment count for post ${post['id']}: $e');
                  return {
                    ...post,
                    'comments_count': 0,
                  };
                }
              }),
            );
            return enrichedPosts;
          })
          .listen(
            (posts) {
              emit(PostsLoaded(posts));
            },
            onError: (error) {
              emit(PostsError('Failed to load posts: $error'));
            },
          );
    } catch (e) {
      emit(PostsError('Failed to subscribe to posts: $e'));
    }
  }

  /// Create a simple text post
  Future<void> createTextPost(String content) async {
    if (content.trim().isEmpty) {
      emit(const PostsError('Post content cannot be empty'));
      return;
    }
    if (_currentUser == null) {
      emit(const PostsError('User not authenticated'));
      return;
    }

    try {
      await _client.from('posts').insert({
        'content': content.trim(),
        'user_id': _currentUser!.id,
      });
      // Stream will update automatically
    } catch (e) {
      emit(PostsError('Failed to create post: $e'));
      _subscribeToPosts();
    }
  }

  /// ✅ FIXED: Renamed to createPost and changed File to XFile for Web compatibility
  Future<void> createPost({
    required String content,
    required XFile imageFile,
  }) async {
    if (_currentUser == null) {
      emit(const PostsError('User not authenticated'));
      return;
    }

    try {
      final path = 'posts/${DateTime.now().millisecondsSinceEpoch}.jpg';

      // ✅ Web-Safe Upload Logic
      if (kIsWeb) {
        final bytes = await imageFile.readAsBytes();
        await _client.storage.from('post-images').uploadBinary(
              path,
              bytes,
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
      } else {
        await _client.storage.from('post-images').upload(
              path,
              File(imageFile.path),
              fileOptions: const FileOptions(contentType: 'image/jpeg'),
            );
      }

      final imageUrl = _client.storage.from('post-images').getPublicUrl(path);

      await _client.from('posts').insert({
        'content': content.trim(),
        'user_id': _currentUser!.id,
        'image_url': imageUrl,
      });
    } catch (e) {
      emit(PostsError('Failed to create post with image: $e'));
      _subscribeToPosts();
    }
  }

  /// Toggle like/unlike (local state only - doesn't persist to database)
  Future<void> toggleLike(String postId, List<String> currentLikes) async {
    if (_currentUser == null) {
      print('❌ No current user');
      return;
    }

    final userId = _currentUser!.id;
    final isLiked = currentLikes.contains(userId);

    print('❤️ Toggling like locally for post $postId, isLiked: $isLiked');

    // Create new likes list
    List<String> newLikes = List.from(currentLikes);

    // Toggle like
    if (isLiked) {
      newLikes.remove(userId);
      print('👎 Removing like, new count: ${newLikes.length}');
    } else {
      if (!newLikes.contains(userId)) {
        newLikes.add(userId);
        print('👍 Adding like, new count: ${newLikes.length}');
      }
    }

    // Update local state immediately
    if (state is PostsLoaded) {
      final currentPosts = (state as PostsLoaded).posts;
      final updatedPosts = currentPosts.map((post) {
        if (post['id'] == postId) {
          return {...post, 'likes': newLikes};
        }
        return post;
      }).toList();

      emit(PostsLoaded(updatedPosts));
      print('✅ Updated local state - likes are now: ${newLikes.length}');
    }
  }

  @override
  Future<void> close() {
    _postsSubscription?.cancel();
    return super.close();
  }
}
