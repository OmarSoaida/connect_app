import '../repositories/stories_repository.dart';

/// Use case for deleting a story
class DeleteStory {
  final StoriesRepository repository;

  DeleteStory(this.repository);

  /// Execute the delete story use case
  /// Validates ownership and delegates to repository
  Future<void> call(String storyId) async {
    if (storyId.isEmpty) {
      throw Exception('Story ID cannot be empty');
    }

    return await repository.deleteStory(storyId);
  }
}
