import 'dart:io';
import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/story.dart';
import '../../domain/usecases/fetch_stories.dart';
import '../../domain/usecases/upload_story.dart';
import '../../domain/usecases/delete_story.dart';
import 'stories_state.dart';

/// Cubit for managing stories state
class StoriesCubit extends Cubit<StoriesState> {
  final FetchStories fetchStories;
  final UploadStory uploadStory;
  final DeleteStory deleteStory;

  StreamSubscription<List<Story>>? _storiesSubscription;

  StoriesCubit({
    required this.fetchStories,
    required this.uploadStory,
    required this.deleteStory,
  }) : super(StoriesInitial());

  /// Load stories and subscribe to real-time updates
  void loadStories() {
    emit(StoriesLoading());

    // Cancel previous subscription if exists
    _storiesSubscription?.cancel();

    // Subscribe to stories stream
    _storiesSubscription = fetchStories.getStoriesStream().listen(
      (stories) {
        // Group stories by user
        final storiesByUser = <String, List<Story>>{};
        for (final story in stories) {
          if (!storiesByUser.containsKey(story.userId)) {
            storiesByUser[story.userId] = [];
          }
          storiesByUser[story.userId]!.add(story);
        }

        emit(StoriesLoaded(
          stories: stories,
          storiesByUser: storiesByUser,
        ));
      },
      onError: (error) {
        emit(StoriesError('Failed to load stories: $error'));
      },
    );
  }

  /// Upload a new story
  Future<void> upload({
    required File mediaFile,
    required String userId,
    required String mediaType,
  }) async {
    try {
      emit(StoriesUploading(0.5)); // Show upload progress

      final story = await uploadStory(
        mediaFile: mediaFile,
        userId: userId,
        mediaType: mediaType,
      );

      emit(StoryUploadSuccess(story));

      // Reload stories to show the new one
      loadStories();
    } catch (e) {
      emit(StoryUploadError('Failed to upload story: $e'));
      // Return to previous state
      loadStories();
    }
  }

  /// Delete a story
  Future<void> delete(String storyId) async {
    try {
      await deleteStory(storyId);
      // Stories will automatically update via stream
    } catch (e) {
      emit(StoriesError('Failed to delete story: $e'));
    }
  }

  /// Get stories for a specific user
  Future<List<Story>> getStoriesForUser(String userId) async {
    try {
      return await fetchStories.getUserStories(userId);
    } catch (e) {
      print('❌ Error fetching user stories: $e');
      return [];
    }
  }

  @override
  Future<void> close() {
    _storiesSubscription?.cancel();
    return super.close();
  }
}
