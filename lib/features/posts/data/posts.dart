class Post {
  final String id;
  final String userId;
  final String content;
  final String? imageUrl; // ✅ Added to support image posts
  final DateTime createdAt;

  // ✅ Added to store the author's info fetched from the profile relationship
  final String? username;
  final String? avatarUrl;

  const Post({
    required this.id,
    required this.userId,
    required this.content,
    required this.createdAt,
    this.imageUrl,
    this.username,
    this.avatarUrl,
  });
}
