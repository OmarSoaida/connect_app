import 'package:supabase_flutter/supabase_flutter.dart';

class ChatRepository {
  final _supabase = Supabase.instance.client;

  // 1. SEND MESSAGE
  Future<void> sendMessage(String content, String receiverId) async {
    final myId =
        _supabase.auth.currentUser!.id; // Get real ID of logged-in user

    await _supabase.from('messages').insert({
      'content': content,
      'sender_id': myId,
      'receiver_id': receiverId,
      // created_at is automatic
    });
  }

  // 2. GET MESSAGES (Realtime Stream)
  Stream<List<Map<String, dynamic>>> getMessages(String otherUserId) {
    final myId = _supabase.auth.currentUser!.id;

    return _supabase
        .from('messages')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: true) // Sort by time
        .map((data) {
          // Filter: Keep only messages between YOU and THEM
          return data.where((msg) {
            final sender = msg['sender_id'];
            final receiver = msg['receiver_id'];

            return (sender == myId && receiver == otherUserId) ||
                (sender == otherUserId && receiver == myId);
          }).toList();
        });
  }
}
