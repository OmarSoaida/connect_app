import 'dart:io';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/story_model.dart';

/// Remote datasource for stories using Supabase
class StoriesRemoteDatasource {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// Upload media file to Supabase Storage
  /// Returns the public URL of the uploaded file
  Future<String> uploadMedia(File mediaFile, String mediaType) async {
    try {
      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final userId = _supabase.auth.currentUser?.id ?? 'unknown';
      final extension = mediaType == 'video' ? 'mp4' : 'jpg';
      final fileName = 'story_${userId}_$timestamp.$extension';

      // For web, read file as bytes
      if (kIsWeb) {
        final bytes = await mediaFile.readAsBytes();
        await _supabase.storage.from('story_media').uploadBinary(
              fileName,
              bytes,
              fileOptions: FileOptions(
                contentType: _getContentType(extension),
                upsert: true,
              ),
            );
      } else {
        // For mobile/desktop, use file path
        await _supabase.storage.from('story_media').upload(
              fileName,
              mediaFile,
              fileOptions: FileOptions(
                contentType: _getContentType(extension),
                upsert: true,
              ),
            );
      }

      // Get and return public URL
      final publicUrl =
          _supabase.storage.from('story_media').getPublicUrl(fileName);
      return publicUrl;
    } catch (e) {
      print('❌ Media upload error: $e');
      rethrow;
    }
  }

  /// Get content type based on file extension
  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'gif':
        return 'image/gif';
      case 'mp4':
        return 'video/mp4';
      case 'mov':
        return 'video/quicktime';
      default:
        return 'application/octet-stream';
    }
  }

  /// Create a new story in the database
  Future<StoryModel> createStory({
    required String userId,
    required String mediaUrl,
    required String mediaType,
  }) async {
    try {
      final now = DateTime.now().toUtc();
      final expiresAt = now.add(const Duration(hours: 24));

      final storyData = {
        'user_id': userId,
        'media_url': mediaUrl,
        'media_type': mediaType,
        'created_at': now.toIso8601String(),
        'expires_at': expiresAt.toIso8601String(),
      };

      final response =
          await _supabase.from('stories').insert(storyData).select().single();

      return StoryModel.fromJson(response);
    } catch (e) {
      print('❌ Create story error: $e');
      rethrow;
    }
  }

  /// Get all active (non-expired) stories
  /// Filters stories where expires_at > current time
  Future<List<StoryModel>> getActiveStories() async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();

      final response = await _supabase
          .from('stories')
          .select()
          .gt('expires_at', now) // Only get stories that haven't expired
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => StoryModel.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Fetch stories error: $e');
      return [];
    }
  }

  /// Get a real-time stream of active stories
  /// Automatically filters expired stories
  Stream<List<StoryModel>> getStoriesStream() {
    try {
      final now = DateTime.now().toUtc().toIso8601String();

      return _supabase
          .from('stories')
          .stream(primaryKey: ['id'])
          .gt('expires_at', now) // Filter expired stories
          .order('created_at', ascending: false)
          .map((data) {
            return data.map((json) => StoryModel.fromJson(json)).toList();
          });
    } catch (e) {
      print('❌ Stories stream error: $e');
      return Stream.value([]);
    }
  }

  /// Delete a story
  Future<void> deleteStory(String storyId) async {
    try {
      await _supabase.from('stories').delete().eq('id', storyId);
    } catch (e) {
      print('❌ Delete story error: $e');
      rethrow;
    }
  }

  /// Get stories for a specific user
  Future<List<StoryModel>> getUserStories(String userId) async {
    try {
      final now = DateTime.now().toUtc().toIso8601String();

      final response = await _supabase
          .from('stories')
          .select()
          .eq('user_id', userId)
          .gt('expires_at', now)
          .order('created_at', ascending: false);

      return (response as List)
          .map((json) => StoryModel.fromJson(json))
          .toList();
    } catch (e) {
      print('❌ Fetch user stories error: $e');
      return [];
    }
  }

  /// Delete media from storage
  Future<void> deleteMediaFromStorage(String mediaUrl) async {
    try {
      // Extract filename from URL
      final uri = Uri.parse(mediaUrl);
      final pathSegments = uri.pathSegments;
      final fileName = pathSegments.last;

      await _supabase.storage.from('story_media').remove([fileName]);
    } catch (e) {
      print('❌ Delete media error: $e');
      // Don't rethrow - we don't want to fail if media deletion fails
    }
  }
}
