import 'dart:io' show File; // Use 'show File' to keep it contained
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connect_app/features/posts/data/posts.dart';
import 'dart:typed_data'; // ✅ ADD THIS TO FIX Uint8List

class PostsRemoteDataSource {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String> uploadPostImage(XFile imageFile) async {
    final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
    final path = 'posts/$fileName';

    if (kIsWeb) {
      // ✅ WEB FIX: Never use File() here. Read as bytes instead.
      final Uint8List bytes = await imageFile.readAsBytes();
      await _supabase.storage.from('posts').uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
    } else {
      // ✅ MOBILE: Standard File path is fine here.
      await _supabase.storage.from('posts').upload(
            path,
            File(imageFile.path),
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );
    }

    return _supabase.storage.from('posts').getPublicUrl(path);
  }

  Future<Post> createPost({
    required String userId,
    required String content,
    required String imageUrl,
  }) async {
    final response = await _supabase
        .from('posts')
        .insert({
          'user_id': userId,
          'content': content,
          'image_url': imageUrl,
        })
        .select('*, profiles(username, avatar_url)')
        .single();

    return _mapToPost(response);
  }

  Future<List<Post>> getPosts() async {
    final response = await _supabase
        .from('posts')
        .select('*, profiles(username, avatar_url)')
        .order('created_at', ascending: false);

    return (response as List).map((post) => _mapToPost(post)).toList();
  }

  Stream<List<Post>> getPostsStream() {
    // Note: Use the 'posts_with_profiles' view we created earlier for real-time
    return _supabase
        .from('posts_with_profiles')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => _mapToPost(json)).toList());
  }

  Future<void> toggleLike(
      {required String postId, required String userId}) async {
    final existing = await _supabase
        .from('likes')
        .select()
        .eq('post_id', postId)
        .eq('user_id', userId)
        .maybeSingle();

    if (existing != null) {
      await _supabase
          .from('likes')
          .delete()
          .eq('post_id', postId)
          .eq('user_id', userId);
    } else {
      await _supabase
          .from('likes')
          .insert({'post_id': postId, 'user_id': userId});
    }
  }

  Future<void> deletePost(String postId) async {
    await _supabase.from('posts').delete().eq('id', postId);
  }

  Post _mapToPost(Map<String, dynamic> json) {
    return Post(
      id: json['id'].toString(),
      userId: json['user_id'],
      content: json['content'] ?? '',
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
      username: json['username'] ?? json['profiles']?['username'] ?? 'Unknown',
      avatarUrl: json['avatar_url'] ?? json['profiles']?['avatar_url'],
    );
  }
}
