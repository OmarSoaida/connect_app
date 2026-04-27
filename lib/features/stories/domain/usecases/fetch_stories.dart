import '../entities/story.dart';
import '../repositories/stories_repository.dart';

/// Use case for fetching active stories
class FetchStories {
  final StoriesRepository repository;

  FetchStories(this.repository);

  /// Get a stream of all active (non-expired) stories
  /// The 24-hour filtering is handled at the repository/database level
  Stream<List<Story>> getStoriesStream() {
    return repository.getStoriesStream();
  }

  /// Get active stories as a one-time fetch
  Future<List<Story>> getActiveStories() {
    return repository.getActiveStories();
  }

  /// Get stories for a specific user
  Future<List<Story>> getUserStories(String userId) {
    return repository.getUserStories(userId);
  }
}
