import 'dart:io' show File; // ✅ Restricted import: Safe for Web compilation
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connect_app/features/posts/data/posts.dart';
import 'package:connect_app/features/posts/data/posts_repository.dart';

class PostsRepositoryImpl implements PostsRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  @override
  Future<Post> createPost({
    required XFile imageFile,
    required String content,
    required String userId,
  }) async {
    // 1. Upload logic handles Web (bytes) vs Mobile (File) safely
    final imageUrl = await uploadPostImage(imageFile);

    // 2. Insert record
    final response = await _supabase
        .from('posts')
        .insert({
          'user_id': userId,
          'content': content.trim(),
          'image_url': imageUrl,
          'created_at': DateTime.now().toUtc().toIso8601String(),
          'likes': [],
        })
        .select('*, profiles(username, avatar_url)') // Fetch profile info too
        .single();

    return _mapToPost(response);
  }

  @override
  Future<String?> uploadPostImage(XFile imageFile) async {
    try {
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      // ✅ Use 'name' (safe on web) instead of 'path'
      final extension = imageFile.name.split('.').last;
      final fileName = 'post_$timestamp.$extension';
      final bucket = _supabase.storage.from('post_images');

      if (kIsWeb) {
        // ✅ WEB SAFE: Read bytes. Never use File() here.
        final bytes = await imageFile.readAsBytes();
        await bucket.uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(
            contentType: _getContentType(extension),
            upsert: true,
          ),
        );
      } else {
        // ✅ MOBILE ONLY: File() is safe here.
        await bucket.upload(
          fileName,
          File(imageFile.path),
          fileOptions: FileOptions(
            contentType: _getContentType(extension),
            upsert: true,
          ),
        );
      }
      return bucket.getPublicUrl(fileName);
    } catch (e) {
      print('❌ Image upload error: $e');
      return null;
    }
  }

  @override
  Stream<List<Post>> getPostsStream() {
    return _supabase
        .from('posts')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((json) => _mapToPost(json)).toList());
  }

  @override
  Future<void> toggleLike(
      {required String postId, required String userId}) async {
    final response =
        await _supabase.from('posts').select('likes').eq('id', postId).single();
    List<String> likes = List<String>.from(response['likes'] ?? []);

    if (likes.contains(userId)) {
      likes.remove(userId);
    } else {
      likes.add(userId);
    }
    await _supabase.from('posts').update({'likes': likes}).eq('id', postId);
  }

  @override
  Future<List<Post>> getPosts() async {
    final response = await _supabase
        .from('posts')
        .select('*, profiles(username, avatar_url)');
    return (response as List).map((json) => _mapToPost(json)).toList();
  }

  @override
  Future<void> deletePost(String postId) async {
    await _supabase.from('posts').delete().eq('id', postId);
  }

  // ✅ Maps Supabase JSON -> Post Entity
  Post _mapToPost(Map<String, dynamic> json) {
    return Post(
      id: json['id'].toString(),
      userId: json['user_id'],
      content: json['content'] ?? '',
      imageUrl: json['image_url'],
      createdAt: DateTime.parse(json['created_at']),
      // Handle joined profile data safely
      username: json['profiles'] != null
          ? json['profiles']['username']
          : (json['username'] ?? 'Unknown'),
      avatarUrl: json['profiles'] != null
          ? json['profiles']['avatar_url']
          : json['avatar_url'],
    );
  }

  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      default:
        return 'image/jpeg';
    }
  }
}
