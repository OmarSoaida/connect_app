import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class FriendRequestsScreen extends StatefulWidget {
  const FriendRequestsScreen({super.key});

  @override
  State<FriendRequestsScreen> createState() => _FriendRequestsScreenState();
}

class _FriendRequestsScreenState extends State<FriendRequestsScreen> {
  final supabase = Supabase.instance.client;
  List<Map<String, dynamic>> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRequests();
  }

  Future<void> _fetchRequests() async {
    try {
      final myId = supabase.auth.currentUser!.id;

      // Fetch pending requests where I am the receiver
      final data = await supabase
          .from('friend_requests')
          .select(
              '*, sender:sender_id(username, avatar_url)') // Join with profiles
          .eq('receiver_id', myId)
          .eq('status', 'pending');

      setState(() {
        _requests = List<Map<String, dynamic>>.from(data);
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Error: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _respondToRequest(String requestId, String status) async {
    try {
      await supabase
          .from('friend_requests')
          .update({'status': status}).eq('id', requestId);

      // Remove from list locally
      setState(() {
        _requests.removeWhere((req) => req['id'] == requestId);
      });

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Request $status')));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Friend Requests")),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _requests.isEmpty
              ? const Center(child: Text("No pending requests"))
              : ListView.builder(
                  itemCount: _requests.length,
                  itemBuilder: (context, index) {
                    final req = _requests[index];
                    final sender = req['sender'] ?? {};
                    final username = sender['username'] ?? 'Unknown';

                    return ListTile(
                      leading: CircleAvatar(
                        child: Text(username[0].toUpperCase()),
                      ),
                      title: Text(username),
                      subtitle: const Text("Sent you a friend request"),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () =>
                                _respondToRequest(req['id'], 'accepted'),
                          ),
                          IconButton(
                            icon: const Icon(Icons.close, color: Colors.red),
                            onPressed: () =>
                                _respondToRequest(req['id'], 'rejected'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
    );
  }
}
