import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../cubit/stories_cubit.dart';
import '../cubit/stories_state.dart';
import '../widgets/story_circle.dart';
import '../pages/story_viewer_page.dart';
import '../widgets/story_upload_dialog.dart';

class StoriesList extends StatelessWidget {
  const StoriesList({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoriesCubit, StoriesState>(
      builder: (context, state) {
        if (state is StoriesLoading) {
          return const SizedBox(
            height: 100,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is StoriesError) {
          return const SizedBox.shrink();
        }

        if (state is StoriesLoaded) {
          final userIdsWithStories = state.userIdsWithStories;

          return SizedBox(
            height: 100,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount:
                  userIdsWithStories.length + 1, // +1 for "Add Story" button
              itemBuilder: (context, index) {
                // First item: "Add Story" button
                if (index == 0) {
                  return StoryCircle(
                    isAddButton: true,
                    onTap: () => _showUploadDialog(context),
                  );
                }

                // Story items
                final userIndex = index - 1;
                final userId = userIdsWithStories[userIndex];
                final userStories = state.getStoriesForUser(userId);

                if (userStories.isEmpty) return const SizedBox.shrink();

                return StoryCircle(
                  imageUrl: _getUserProfileImage(userId),
                  userName: _getUserName(userId),
                  isSeen: false, // TODO: Implement seen logic
                  storyCount: userStories.length,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider.value(
                          value: context.read<StoriesCubit>(),
                          child: StoryViewerPage(
                            stories: userStories,
                            initialIndex: 0,
                            userId: userId,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  void _showUploadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => BlocProvider.value(
        value: context.read<StoriesCubit>(),
        child: const StoryUploadDialog(),
      ),
    );
  }

  // TODO: Implement proper user profile fetching
  String? _getUserProfileImage(String userId) {
    return null; // For now, will show default avatar
  }

  String _getUserName(String userId) {
    // TODO: Fetch from profiles table
    return 'User';
  }
}
