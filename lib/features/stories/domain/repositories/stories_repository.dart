import 'dart:io';
import '../entities/story.dart';

/// Repository interface for stories operations
abstract class StoriesRepository {
  /// Get a stream of all active (non-expired) stories
  /// Sorted by creation time, grouped by user
  Stream<List<Story>> getStoriesStream();

  /// Fetch all active stories (one-time fetch)
  Future<List<Story>> getActiveStories();

  /// Upload a new story
  /// Returns the created story
  Future<Story> uploadStory({
    required File mediaFile,
    required String userId,
    required String mediaType,
  });

  /// Delete a story
  /// Only the owner can delete their story
  Future<void> deleteStory(String storyId);

  /// Get stories for a specific user
  Future<List<Story>> getUserStories(String userId);
}
