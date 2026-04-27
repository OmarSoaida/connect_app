import 'dart:io';
import '../entities/story.dart';
import '../repositories/stories_repository.dart';

/// Use case for uploading a new story
class UploadStory {
  final StoriesRepository repository;

  UploadStory(this.repository);

  /// Execute the upload story use case
  /// Validates file and delegates to repository
  Future<Story> call({
    required File mediaFile,
    required String userId,
    required String mediaType,
  }) async {
    // Validate file exists
    if (!await mediaFile.exists()) {
      throw Exception('Media file does not exist');
    }

    // Validate media type
    if (mediaType != 'image' && mediaType != 'video') {
      throw Exception('Invalid media type. Must be "image" or "video"');
    }

    return await repository.uploadStory(
      mediaFile: mediaFile,
      userId: userId,
      mediaType: mediaType,
    );
  }
}
