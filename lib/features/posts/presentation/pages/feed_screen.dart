import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:connect_app/features/posts/presentation/cubit/posts_cubit.dart';
import 'package:connect_app/features/posts/presentation/cubit/posts_state.dart';
import 'package:connect_app/features/posts/presentation/widgets/post_card.dart';
import 'package:connect_app/features/posts/presentation/pages/create_post_screen.dart';
import 'package:connect_app/features/auth/presentation/pages/login_page.dart';
import 'package:connect_app/profiles/user_profile_screen.dart';
import 'package:connect_app/features/search/user_search_screen.dart';
import 'package:connect_app/features/search/friend_requests_screen.dart';
// ✅ NEW IMPORT
import 'package:connect_app/chat/chat_history_screen.dart';

class FeedScreen extends StatefulWidget {
  const FeedScreen({super.key});

  @override
  _FeedScreenState createState() => _FeedScreenState();
}

class _FeedScreenState extends State<FeedScreen> {
  final _scrollController = ScrollController();
  final supabase = Supabase.instance.client; // Helper variable
  bool _isRefreshing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PostsCubit>();
    });
  }

  Future<void> _refreshPosts() async {
    if (_isRefreshing) return;
    setState(() => _isRefreshing = true);
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) setState(() => _isRefreshing = false);
  }

  Future<void> _signOut() async {
    await supabase.auth.signOut();
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final myId = supabase.auth.currentUser!.id;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: StreamBuilder<Map<String, dynamic>>(
          stream: supabase
              .from('profiles')
              .stream(primaryKey: ['id'])
              .eq('id', myId)
              .map((data) => data.isNotEmpty ? data.first : {}),
          builder: (context, snapshot) {
            final profile = snapshot.data ?? {};

            final username = profile['username'] ?? 'User';
            final avatarUrl = profile['avatar_url'];

            return GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => UserProfileScreen(
                      name: username,
                      userId: myId,
                    ),
                  ),
                );
              },
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: Colors.grey.shade300,
                    backgroundImage:
                        avatarUrl != null ? NetworkImage(avatarUrl) : null,
                    child: avatarUrl == null
                        ? Text(username[0].toUpperCase(),
                            style: const TextStyle(fontSize: 12))
                        : null,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    username,
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            );
          },
        ),
        actions: [
          // ✅ NEW: Chat History Icon
          IconButton(
            icon: const Icon(Icons.chat_outlined),
            tooltip: "Messages",
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChatHistoryScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const FriendRequestsScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const UserSearchScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
          ),
        ],
      ),
      body: BlocBuilder<PostsCubit, PostsState>(
        builder: (context, state) {
          if (state is PostsInitial || state is PostsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state is PostsLoaded) {
            if (state.posts.isEmpty) {
              return const Center(child: Text("No posts yet"));
            }
            return RefreshIndicator(
              onRefresh: _refreshPosts,
              child: ListView.builder(
                controller: _scrollController,
                itemCount: state.posts.length,
                itemBuilder: (context, index) =>
                    PostCard(post: state.posts[index]),
              ),
            );
          }
          return const Center(child: Text("Something went wrong"));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
                builder: (_) => const CreatePostScreen(),
                fullscreenDialog: true),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
