import 'package:equatable/equatable.dart';
import '../../domain/entities/story.dart';

/// Base state for stories feature
abstract class StoriesState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Initial state
class StoriesInitial extends StoriesState {}

/// Loading state
class StoriesLoading extends StoriesState {}

/// Loaded state with stories
class StoriesLoaded extends StoriesState {
  final List<Story> stories;
  final Map<String, List<Story>> storiesByUser;

  StoriesLoaded({
    required this.stories,
    required this.storiesByUser,
  });

  @override
  List<Object?> get props => [stories, storiesByUser];

  /// Get stories for a specific user
  List<Story> getStoriesForUser(String userId) {
    return storiesByUser[userId] ?? [];
  }

  /// Check if a user has stories
  bool hasStories(String userId) {
    return storiesByUser.containsKey(userId) &&
        storiesByUser[userId]!.isNotEmpty;
  }

  /// Get list of user IDs who have stories
  List<String> get userIdsWithStories => storiesByUser.keys.toList();
}

/// Error state
class StoriesError extends StoriesState {
  final String message;

  StoriesError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Uploading state
class StoriesUploading extends StoriesState {
  final double progress;

  StoriesUploading(this.progress);

  @override
  List<Object?> get props => [progress];
}

/// Upload success state
class StoryUploadSuccess extends StoriesState {
  final Story story;

  StoryUploadSuccess(this.story);

  @override
  List<Object?> get props => [story];
}

/// Upload error state
class StoryUploadError extends StoriesState {
  final String message;

  StoryUploadError(this.message);

  @override
  List<Object?> get props => [message];
}
