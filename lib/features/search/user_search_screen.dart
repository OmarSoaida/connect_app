import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:connect_app/chat/chat_screen.dart';
import 'friend_requests_screen.dart';
// ✅ Import your new profile page here (Update path if needed)
import 'package:connect_app/profiles/other_user_profile_page.dart';

class UserSearchScreen extends StatefulWidget {
  const UserSearchScreen({super.key});

  @override
  _UserSearchScreenState createState() => _UserSearchScreenState();
}

class _UserSearchScreenState extends State<UserSearchScreen> {
  final supabase = Supabase.instance.client;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;

  Future<void> _searchUsers(String query) async {
    if (query.isEmpty) return;
    setState(() => _isLoading = true);

    try {
      final currentUserId = supabase.auth.currentUser!.id;
      final response = await supabase
          .from('profiles')
          .select('id, username, avatar_url')
          .ilike('username', '%$query%')
          .neq('id', currentUserId);

      setState(() {
        _searchResults = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendFriendRequest(String receiverId) async {
    try {
      final myId = supabase.auth.currentUser!.id;

      final existing = await supabase.from('friend_requests').select().or(
          'and(sender_id.eq.$myId,receiver_id.eq.$receiverId),and(sender_id.eq.$receiverId,receiver_id.eq.$myId)');

      if (existing.isNotEmpty) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content:
                  Text('Request already exists or you are already friends!')));
        }
        return;
      }

      await supabase.from('friend_requests').insert({
        'sender_id': myId,
        'receiver_id': receiverId,
        'status': 'pending',
      });

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Request sent!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Search Users"),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications),
            tooltip: "Friend Requests",
            onPressed: () {
              Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const FriendRequestsScreen()));
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search by username...",
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    setState(() => _searchResults = []);
                  },
                ),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onSubmitted: _searchUsers,
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _searchResults.isEmpty
                    ? const Center(child: Text("No users found"))
                    : ListView.builder(
                        itemCount: _searchResults.length,
                        itemBuilder: (context, index) {
                          final user = _searchResults[index];
                          final username = user['username'] ?? 'Unknown';
                          final userId = user['id'];
                          final avatarUrl = user['avatar_url'];

                          return ListTile(
                            // ✅ ADDED: Navigation to OtherUserProfilePage
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      OtherUserProfilePage(userId: userId),
                                ),
                              );
                            },
                            leading: CircleAvatar(
                              backgroundColor: Colors.grey[200],
                              backgroundImage: avatarUrl != null
                                  ? NetworkImage(avatarUrl)
                                  : null,
                              child: avatarUrl == null
                                  ? Text(username[0].toUpperCase())
                                  : null,
                            ),
                            title: Text(username),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.person_add,
                                      color: Colors.green),
                                  onPressed: () => _sendFriendRequest(userId),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.chat_bubble,
                                      color: Colors.blue),
                                  onPressed: () {
                                    Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => ChatScreen(
                                              chatPartnerId: userId,
                                              chatPartnerName: username),
                                        ));
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
