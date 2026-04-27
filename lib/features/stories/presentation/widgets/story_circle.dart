import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/text_styles.dart';
import '../../../../core/theme/spacing.dart';

class StoryCircle extends StatelessWidget {
  final String? imageUrl;
  final String? userName;
  final bool isAddButton;
  final bool isSeen;
  final bool isLive;
  final int? storyCount; // Number of stories for this user
  final VoidCallback? onTap;

  const StoryCircle({
    super.key,
    this.imageUrl,
    this.userName,
    this.isAddButton = false,
    this.isSeen = false,
    this.isLive = false,
    this.storyCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: AppSpacing.storySize,
        margin: const EdgeInsets.symmetric(horizontal: 6),
        child: Column(
          children: [
            // Story Circle
            Stack(
              alignment: Alignment.center,
              children: [
                // Gradient Border
                Container(
                  width: AppSpacing.storySize + AppSpacing.storyRingWidth * 2,
                  height: AppSpacing.storySize + AppSpacing.storyRingWidth * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: isAddButton
                        ? null
                        : isSeen
                            ? LinearGradient(
                                colors: [
                                  Colors.grey.shade300,
                                  Colors.grey.shade400
                                ],
                              )
                            : LinearGradient(
                                colors: [
                                  Color(0xFFF59E0B),
                                  Color(0xFFEF4444),
                                  Color(0xFF8B5CF6)
                                ],
                                stops: [0.0, 0.5, 1.0],
                              ),
                  ),
                ),

                // Profile Image
                Container(
                  width: AppSpacing.storySize,
                  height: AppSpacing.storySize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipOval(
                    child: isAddButton
                        ? Container(
                            color: AppColors.background,
                            child: Icon(
                              Icons.add,
                              color: AppColors.primary,
                              size: 24,
                            ),
                          )
                        : imageUrl != null
                            ? CachedNetworkImage(
                                imageUrl: imageUrl!,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  color: AppColors.divider,
                                ),
                                errorWidget: (context, url, error) => Container(
                                  color: AppColors.divider,
                                  child: Icon(
                                    Icons.person,
                                    color: AppColors.textHint,
                                  ),
                                ),
                              )
                            : Container(
                                color: AppColors.divider,
                                child: Icon(
                                  Icons.person,
                                  color: AppColors.textHint,
                                  size: 24,
                                ),
                              ),
                  ),
                ),

                // Live Badge
                if (isLive && !isAddButton)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.error,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        'LIVE',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 8,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                // Story Count Badge
                if (storyCount != null && storyCount! > 1 && !isAddButton)
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 1.5,
                        ),
                      ),
                      child: Text(
                        '$storyCount',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 4),

            // Username
            if (userName != null && !isAddButton)
              Text(
                userName!.length > 8
                    ? '\${userName!.substring(0, 8)}...'
                    : userName!,
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

            if (isAddButton)
              Text(
                'Your Story',
                style: AppTextStyles.caption.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
