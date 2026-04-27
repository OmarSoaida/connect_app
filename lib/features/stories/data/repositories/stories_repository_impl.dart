import 'dart:io';
import '../../domain/entities/story.dart';
import '../../domain/repositories/stories_repository.dart';
import '../datasources/stories_remote_datasource.dart';

/// Implementation of StoriesRepository
class StoriesRepositoryImpl implements StoriesRepository {
  final StoriesRemoteDatasource remoteDatasource;

  StoriesRepositoryImpl(this.remoteDatasource);

  @override
  Future<Story> uploadStory({
    required File mediaFile,
    required String userId,
    required String mediaType,
  }) async {
    try {
      // Upload media to storage
      final mediaUrl = await remoteDatasource.uploadMedia(mediaFile, mediaType);

      // Create story record in database
      final storyModel = await remoteDatasource.createStory(
        userId: userId,
        mediaUrl: mediaUrl,
        mediaType: mediaType,
      );

      return storyModel.toEntity();
    } catch (e) {
      throw Exception('Failed to upload story: $e');
    }
  }

  @override
  Future<void> deleteStory(String storyId) async {
    try {
      await remoteDatasource.deleteStory(storyId);
    } catch (e) {
      throw Exception('Failed to delete story: $e');
    }
  }

  @override
  Future<List<Story>> getActiveStories() async {
    try {
      final storyModels = await remoteDatasource.getActiveStories();
      return storyModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch stories: $e');
    }
  }

  @override
  Stream<List<Story>> getStoriesStream() {
    try {
      return remoteDatasource.getStoriesStream().map(
            (models) => models.map((model) => model.toEntity()).toList(),
          );
    } catch (e) {
      print('❌ Stories stream error: $e');
      return Stream.value([]);
    }
  }

  @override
  Future<List<Story>> getUserStories(String userId) async {
    try {
      final storyModels = await remoteDatasource.getUserStories(userId);
      return storyModels.map((model) => model.toEntity()).toList();
    } catch (e) {
      throw Exception('Failed to fetch user stories: $e');
    }
  }
}
