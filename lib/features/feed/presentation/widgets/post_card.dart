import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';

class PostCard extends StatelessWidget {
  final String userName;
  final String userImage;
  final String? postText;
  final String? postImage;
  final DateTime timestamp;
  final int likesCount;
  final int commentsCount;
  final bool isLiked;
  final VoidCallback? onLikePressed;
  final VoidCallback? onCommentPressed;
  final VoidCallback? onSharePressed;
  final VoidCallback? onMorePressed;

  const PostCard({
    super.key,
    required this.userName,
    required this.userImage,
    this.postText,
    this.postImage,
    required this.timestamp,
    this.likesCount = 0,
    this.commentsCount = 0,
    this.isLiked = false,
    this.onLikePressed,
    this.onCommentPressed,
    this.onSharePressed,
    this.onMorePressed,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          _buildHeader(context),
          
          // Content
          if (postText != null && postText!.isNotEmpty) _buildTextContent(),
          if (postImage != null && postImage!.isNotEmpty) _buildImageContent(),
          
          // Stats
          _buildStatsRow(),
          
          // Actions
          _buildActionButtons(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          // User Avatar
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border, width: 1),
            ),
            child: ClipOval(
              child: userImage.isNotEmpty
                  ? CachedNetworkImage(
                      imageUrl: userImage,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: AppColors.divider,
                      ),
                      errorWidget: (context, url, error) => Icon(
                        Icons.person,
                        color: AppColors.textHint,
                      ),
                    )
                  : Icon(
                      Icons.person,
                      color: AppColors.textHint,
                    ),
            ),
          ),
          
          const SizedBox(width: AppSpacing.sm),
          
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  _getTimeAgo(timestamp),
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),
          
          // More Options
          IconButton(
            onPressed: onMorePressed,
            icon: Icon(
              Icons.more_vert,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextContent() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Text(
        postText!,
        style: AppTextStyles.bodyLarge,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildImageContent() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      height: AppSpacing.postImageHeight,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        child: CachedNetworkImage(
          imageUrl: postImage!,
          fit: BoxFit.cover,
          width: double.infinity,
          placeholder: (context, url) => Container(
            color: AppColors.divider,
          ),
          errorWidget: (context, url, error) => Container(
            color: AppColors.divider,
            child: Icon(
              Icons.broken_image,
              color: AppColors.textHint,
              size: 40,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          // Likes
          Row(
            children: [
              Icon(
                Icons.favorite,
                color: AppColors.error,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                likesCount.toString(),
                style: AppTextStyles.caption,
              ),
            ],
          ),
          
          const SizedBox(width: AppSpacing.lg),
          
          // Comments
          Row(
            children: [
              Icon(
                Icons.comment,
                color: AppColors.textSecondary,
                size: 16,
              ),
              const SizedBox(width: 4),
              Text(
                '\$commentsCount comments',
                style: AppTextStyles.caption,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Like Button
          _buildActionButton(
            icon: isLiked ? Icons.favorite : Icons.favorite_border,
            label: 'Like',
            color: isLiked ? AppColors.error : AppColors.textSecondary,
            onPressed: onLikePressed,
          ),
          
          // Comment Button
          _buildActionButton(
            icon: Icons.comment_outlined,
            label: 'Comment',
            onPressed: onCommentPressed,
          ),
          
          // Share Button
          _buildActionButton(
            icon: Icons.share_outlined,
            label: 'Share',
            onPressed: onSharePressed,
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    VoidCallback? onPressed,
    Color? color,
  }) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color ?? AppColors.textSecondary,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.sm,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: AppSpacing.xs),
          Text(
            label,
            style: AppTextStyles.bodySmall.copyWith(
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _getTimeAgo(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);
    
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '\${difference.inMinutes}m ago';
    if (difference.inHours < 24) return '\${difference.inHours}h ago';
    if (difference.inDays < 7) return '\${difference.inDays}d ago';
    if (difference.inDays < 30) return '\${difference.inDays ~/ 7}w ago';
    if (difference.inDays < 365) return '\${difference.inDays ~/ 30}mo ago';
    return '\${difference.inDays ~/ 365}y ago';
  }
}
