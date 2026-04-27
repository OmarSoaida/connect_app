import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'chat_screen.dart';

class ChatHistoryScreen extends StatefulWidget {
  const ChatHistoryScreen({super.key});

  @override
  State<ChatHistoryScreen> createState() => _ChatHistoryScreenState();
}

class _ChatHistoryScreenState extends State<ChatHistoryScreen> {
  final supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _recentChats = [];

  @override
  void initState() {
    super.initState();
    _fetchChatHistory();
  }

  Future<void> _fetchChatHistory() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;

    try {
      // Fetch recent messages where the user is either sender or receiver
      final response = await supabase
          .from('messages')
          .select(
              '*, profiles:sender_id(username, avatar_url), receiver:receiver_id(username, avatar_url)')
          .or('sender_id.eq.$myId,receiver_id.eq.$myId')
          .order('created_at', ascending: false);

      final List<dynamic> data = response;
      final Map<String, Map<String, dynamic>> latestChats = {};

      for (var msg in data) {
        final otherId =
            msg['sender_id'] == myId ? msg['receiver_id'] : msg['sender_id'];
        if (!latestChats.containsKey(otherId)) {
          final otherProfile =
              msg['sender_id'] == myId ? msg['receiver'] : msg['profiles'];
          latestChats[otherId] = {
            'id': otherId,
            'username': otherProfile['username'],
            'avatar_url': otherProfile['avatar_url'],
            'last_message': msg['content'],
            'time': DateTime.parse(msg['created_at']),
          };
        }
      }

      setState(() {
        _recentChats = latestChats.values.toList();
        _isLoading = false;
      });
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
      appBar: AppBar(title: const Text("Messages")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _recentChats.isEmpty
              ? const Center(child: Text("No recent chats"))
              : ListView.builder(
                  itemCount: _recentChats.length,
                  itemBuilder: (context, index) {
                    final chat = _recentChats[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundImage: chat['avatar_url'] != null
                            ? NetworkImage(chat['avatar_url'])
                            : null,
                        child: chat['avatar_url'] == null
                            ? const Icon(Icons.person)
                            : null,
                      ),
                      title: Text(chat['username']),
                      subtitle: Text(chat['last_message'],
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      trailing: Text(
                          "${chat['time'].hour}:${chat['time'].minute.toString().padLeft(2, '0')}"),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChatScreen(
                              chatPartnerId: chat['id'],
                              chatPartnerName: chat['username'],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
    );
  }
}
