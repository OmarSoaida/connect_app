import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connect_app/chat/chat_screen.dart'; // ✅ Import ChatScreen

class OtherUserProfilePage extends StatefulWidget {
  final String userId;

  const OtherUserProfilePage({super.key, required this.userId});

  @override
  State<OtherUserProfilePage> createState() => _OtherUserProfilePageState();
}

class _OtherUserProfilePageState extends State<OtherUserProfilePage> {
  final _supabase = Supabase.instance.client;
  bool _isFollowing = false;
  bool _isLoadingFollow = true;

  @override
  void initState() {
    super.initState();
    _checkIfFollowing();
  }

  /// Check if the current logged-in user follows this user
  Future<void> _checkIfFollowing() async {
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null) return;

    try {
      final response = await _supabase
          .from('followers')
          .select()
          .eq('follower_id', currentUserId)
          .eq('following_id', widget.userId)
          .maybeSingle();

      if (mounted) {
        setState(() {
          _isFollowing = response != null;
          _isLoadingFollow = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingFollow = false);
    }
  }

  /// Toggle Follow/Unfollow
  Future<void> _toggleFollow() async {
    final currentUserId = _supabase.auth.currentUser?.id;
    if (currentUserId == null) return;

    setState(() => _isFollowing = !_isFollowing);

    try {
      if (_isFollowing) {
        // Follow
        await _supabase.from('followers').insert({
          'follower_id': currentUserId,
          'following_id': widget.userId,
        });
      } else {
        // Unfollow
        await _supabase
            .from('followers')
            .delete()
            .eq('follower_id', currentUserId)
            .eq('following_id', widget.userId);
      }
    } catch (e) {
      // Revert if error
      if (mounted) {
        setState(() => _isFollowing = !_isFollowing);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating follow status: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: FutureBuilder<List<dynamic>>(
        // Fetch Profile Data and Posts in parallel
        future: Future.wait([
          _supabase.from('profiles').select().eq('id', widget.userId).single(),
          _supabase
              .from('posts')
              .select()
              .eq('user_id', widget.userId)
              .order('created_at', ascending: false),
        ]),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return const Center(child: Text('Error loading profile'));
          }

          final profileData = snapshot.data![0] as Map<String, dynamic>;
          final postsData = snapshot.data![1] as List<dynamic>;

          final username = profileData['username'] ?? 'User';
          final bio = profileData['bio'] ?? '';
          final avatarUrl = profileData['avatar_url'];

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // --- Profile Header ---
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 40,
                        backgroundColor: Colors.grey[300],
                        backgroundImage:
                            avatarUrl != null ? NetworkImage(avatarUrl) : null,
                        child: avatarUrl == null
                            ? const Icon(Icons.person,
                                size: 40, color: Colors.grey)
                            : null,
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              username,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            if (bio.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(bio),
                            ],
                            const SizedBox(height: 16),

                            // ✅ Follow & Message Buttons Row
                            if (widget.userId != _supabase.auth.currentUser?.id)
                              Row(
                                children: [
                                  // Follow Button
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: _isLoadingFollow
                                          ? null
                                          : _toggleFollow,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: _isFollowing
                                            ? Colors.grey[300]
                                            : Colors.blue,
                                        foregroundColor: _isFollowing
                                            ? Colors.black
                                            : Colors.white,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 0),
                                      ),
                                      child: Text(_isFollowing
                                          ? 'Following'
                                          : 'Follow'),
                                    ),
                                  ),
                                  const SizedBox(width: 8),

                                  // Chat Button
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (_) => ChatScreen(
                                              chatPartnerId: widget.userId,
                                              chatPartnerName: username,
                                            ),
                                          ),
                                        );
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.grey[200],
                                        foregroundColor: Colors.black,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 0),
                                      ),
                                      child: const Text('Message'),
                                    ),
                                  ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const Divider(),

                // --- Stats Row (Optional) ---
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStatItem('Posts', postsData.length.toString()),
                      _buildStatItem('Followers', '0'), // Placeholder
                      _buildStatItem('Following', '0'), // Placeholder
                    ],
                  ),
                ),

                const Divider(),

                // --- Posts Grid ---
                if (postsData.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32.0),
                    child: Center(child: Text('No posts yet')),
                  )
                else
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 2,
                      mainAxisSpacing: 2,
                    ),
                    itemCount: postsData.length,
                    itemBuilder: (context, index) {
                      final post = postsData[index];
                      final mediaUrl = post['media_url'];

                      return GestureDetector(
                        onTap: () {
                          // TODO: Navigate to full post detail view if needed
                        },
                        child: Container(
                          color: Colors.grey[300],
                          child: mediaUrl != null
                              ? Image.network(mediaUrl, fit: BoxFit.cover)
                              : const Icon(Icons.image),
                        ),
                      );
                    },
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }
}
