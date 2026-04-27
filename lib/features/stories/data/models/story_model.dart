import '../../domain/entities/story.dart';

/// Data model for Story with JSON serialization
class StoryModel extends Story {
  const StoryModel({
    required super.id,
    required super.userId,
    required super.mediaUrl,
    required super.mediaType,
    required super.createdAt,
    required super.expiresAt,
  });

  /// Create StoryModel from JSON
  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      mediaUrl: json['media_url'] as String,
      mediaType: json['media_type'] as String? ?? 'image',
      createdAt: DateTime.parse(json['created_at'] as String),
      expiresAt: DateTime.parse(json['expires_at'] as String),
    );
  }

  /// Convert StoryModel to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'media_url': mediaUrl,
      'media_type': mediaType,
      'created_at': createdAt.toIso8601String(),
      'expires_at': expiresAt.toIso8601String(),
    };
  }

  /// Create StoryModel from Story entity
  factory StoryModel.fromEntity(Story story) {
    return StoryModel(
      id: story.id,
      userId: story.userId,
      mediaUrl: story.mediaUrl,
      mediaType: story.mediaType,
      createdAt: story.createdAt,
      expiresAt: story.expiresAt,
    );
  }

  /// Convert to Story entity
  Story toEntity() {
    return Story(
      id: id,
      userId: userId,
      mediaUrl: mediaUrl,
      mediaType: mediaType,
      createdAt: createdAt,
      expiresAt: expiresAt,
    );
  }
}
