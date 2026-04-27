// lib/core/services/firebase_service.dart

class FirebaseService {
  // This is a stub implementation
  // Person 1 will implement actual Firebase methods
  
  Future<void> createUserDocument(String userId, Map<String, dynamic> data) async {
    await Future.delayed(const Duration(seconds: 1));
    print('Creating user document for \$userId');
  }

  Future<Map<String, dynamic>> getUserDocument(String userId) async {
    await Future.delayed(const Duration(seconds: 1));
    return {
      'id': userId,
      'email': 'user@example.com',
      'username': 'User',
      'createdAt': DateTime.now(),
    };
  }

  Future<String> uploadFile(String path, String filePath) async {
    await Future.delayed(const Duration(seconds: 2));
    return 'https://example.com/uploaded-file.jpg';
  }

  // Stub collections
  List<Map<String, dynamic>> getPosts() {
    return [
      {
        'id': '1',
        'userId': 'user1',
        'username': 'John Doe',
        'userImage': '',
        'text': 'Having a great day!',
        'imageUrl': '',
        'likes': 42,
        'comments': 8,
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
      },
    ];
  }

  List<Map<String, dynamic>> getStories() {
    return [
      {
        'id': '1',
        'userId': 'user1',
        'username': 'John',
        'imageUrl': '',
        'timestamp': DateTime.now().subtract(const Duration(hours: 5)),
      },
    ];
  }

  List<Map<String, dynamic>> getChats() {
    return [
      {
        'id': '1',
        'userId': 'user1',
        'username': 'John Doe',
        'lastMessage': 'Hey, how are you?',
        'timestamp': DateTime.now().subtract(const Duration(minutes: 30)),
      },
    ];
  }
}
