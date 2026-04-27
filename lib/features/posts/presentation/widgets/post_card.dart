// lib/posts/post_card.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../cubit/posts_cubit.dart';
import 'package:intl/intl.dart';
import '../../../comments/presentation/widgets/comments_bottom_sheet.dart';
import 'heart_animation.dart';

class PostCard extends StatelessWidget {
  final Map<String, dynamic> post;

  const PostCard({
    super.key,
    required this.post,
  });

  String _formatDateTime(String isoString) {
    try {
      final date = DateTime.parse(isoString).toLocal();
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inSeconds < 60) return 'Just now';
      if (difference.inMinutes < 60) return '${difference.inMinutes}m ago';
      if (difference.inHours < 24) return '${difference.inHours}h ago';
      if (difference.inDays < 7) return '${difference.inDays}d ago';

      return DateFormat('MMM d').format(date);
    } catch (e) {
      return '';
    }
  }

  void _showComments(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => CommentsBottomSheet(
        targetId: post['id'] as String,
        targetType: CommentTargetType.post,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentUserId = Supabase.instance.client.auth.currentUser?.id ?? '';
    final likes = List<String>.from(post['likes'] ?? []);
    final isLiked = likes.contains(currentUserId);
    final imageUrl = post['image_url'] as String?;
    final content = post['content'] as String? ?? '';
    final createdAt = post['created_at'] as String? ?? '';

    // ✅ Extracting Profile Data (Username and Avatar)
    // Works with both standard joins and the posts_with_profiles View
    final String username =
        post['username'] ?? post['profiles']?['username'] ?? 'Anonymous';
    final String? avatarUrl =
        post['avatar_url'] ?? post['profiles']?['avatar_url'];

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ✅ Profile Header
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: Colors.grey[300],
                  backgroundImage:
                      avatarUrl != null ? NetworkImage(avatarUrl) : null,
                  child: avatarUrl == null
                      ? const Icon(Icons.person, size: 20, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    username,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                IconButton(
                  onPressed:
                      () {}, // Potential for "more" options like delete/report
                  icon: const Icon(Icons.more_horiz, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ✅ Post content
            if (content.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(
                  content,
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),

            // ✅ Post image
            if (imageUrl != null && imageUrl.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    imageUrl,
                    width: double.infinity,
                    height: 250,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 250,
                        color: Colors.grey[100],
                        child: const Center(child: CircularProgressIndicator()),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => Container(
                      height: 200,
                      color: Colors.grey[200],
                      child: const Center(
                          child: Icon(Icons.broken_image, size: 48)),
                    ),
                  ),
                ),
              ),

            // ✅ Action Row
            Row(
              children: [
                HeartAnimation(
                  isLiked: isLiked,
                  size: 24,
                  onTap: () {
                    context.read<PostsCubit>().toggleLike(
                          post['id'] as String,
                          likes,
                        );
                  },
                ),
                const SizedBox(width: 4),
                Text(
                  likes.length.toString(),
                  style: TextStyle(
                    color: isLiked ? Colors.red.shade600 : Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(width: 16),
                IconButton(
                  onPressed: () => _showComments(context),
                  icon: const Icon(Icons.chat_bubble_outline,
                      color: Colors.grey, size: 24),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
                const SizedBox(width: 4),
                Text(
                  (post['comments_count'] ?? 0).toString(),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                Text(
                  _formatDateTime(createdAt),
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
