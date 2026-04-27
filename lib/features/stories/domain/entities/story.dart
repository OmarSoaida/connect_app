import 'package:equatable/equatable.dart';

class Story extends Equatable {
  final String id;
  final String userId;
  final String mediaUrl;
  final String mediaType; // 'image' or 'video'
  final DateTime createdAt;
  final DateTime expiresAt;

  const Story({
    required this.id,
    required this.userId,
    required this.mediaUrl,
    required this.mediaType,
    required this.createdAt,
    required this.expiresAt,
  });

  /// Check if the story has expired
  bool get isExpired => DateTime.now().isAfter(expiresAt);

  /// Get time remaining until expiration
  Duration get timeRemaining => expiresAt.difference(DateTime.now());

  @override
  List<Object?> get props => [
        id,
        userId,
        mediaUrl,
        mediaType,
        createdAt,
        expiresAt,
      ];
}
