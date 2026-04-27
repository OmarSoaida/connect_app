import 'dart:typed_data'; // ✅ Needed for Web Image support
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../chat/chat_screen.dart';
import 'edit_profile_screen.dart'; // Make sure this file exists

class UserProfileScreen extends StatefulWidget {
  final String name;
  final String userId;

  const UserProfileScreen({
    super.key,
    required this.name,
    required this.userId,
  });

  @override
  State<UserProfileScreen> createState() => _UserProfileScreenState();
}

class _UserProfileScreenState extends State<UserProfileScreen> {
  final supabase = Supabase.instance.client;

  bool isFriend = false;
  bool isRequestPending = false;

  // ✅ Changed from File? to Uint8List? to support Web & Mobile
  Uint8List? _imageBytes;
  String? _serverAvatarUrl;

  String _bio = "Loading...";
  String _displayName = "";

  // Stats
  int _postCount = 0;
  int _followersCount = 0;
  int _followingCount = 0;

  @override
  void initState() {
    super.initState();
    _displayName = widget.name;
    _fetchProfileData();
    _checkFriendStatus();
  }

  Future<void> _fetchProfileData() async {
    try {
      // 1. Fetch Bio, Name, and Avatar URL
      final profileData = await supabase
          .from('profiles')
          .select('bio, username, avatar_url')
          .eq('id', widget.userId)
          .maybeSingle();

      if (profileData != null) {
        setState(() {
          _bio = profileData['bio'] ?? "No bio yet.";
          _serverAvatarUrl = profileData['avatar_url'];
          if (profileData['username'] != null) {
            _displayName = profileData['username'];
          }
        });
      }

      // 2. Fetch Stats using .count()
      final int posts =
          await supabase.from('posts').count().eq('user_id', widget.userId);

      final int followers = await supabase
          .from('friend_requests')
          .count()
          .eq('receiver_id', widget.userId)
          .eq('status', 'accepted');

      final int following = await supabase
          .from('friend_requests')
          .count()
          .eq('sender_id', widget.userId)
          .eq('status', 'accepted');

      if (mounted) {
        setState(() {
          _postCount = posts;
          _followersCount = followers;
          _followingCount = following;
        });
      }
    } catch (e) {
      debugPrint('Error loading profile: $e');
    }
  }

  Future<void> _checkFriendStatus() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null || widget.userId == myId) return;

    final response = await supabase
        .from('friend_requests')
        .select()
        .or('and(sender_id.eq.$myId,receiver_id.eq.${widget.userId}),and(sender_id.eq.${widget.userId},receiver_id.eq.$myId)')
        .maybeSingle();

    if (response != null) {
      setState(() {
        if (response['status'] == 'accepted') {
          isFriend = true;
          isRequestPending = false;
        } else if (response['status'] == 'pending') {
          isFriend = false;
          isRequestPending = true;
        }
      });
    }
  }

  Future<void> _toggleFriendStatus() async {
    final myId = supabase.auth.currentUser?.id;
    if (myId == null) return;
    if (isFriend) return;

    try {
      await supabase.from('friend_requests').insert({
        'sender_id': myId,
        'receiver_id': widget.userId,
        'status': 'pending',
      });
      setState(() => isRequestPending = true);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("Error: $e")));
    }
  }

  // ✅ FIXED: Image Upload Logic for Web/Mobile
  Future<void> _pickAndUploadImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 70, // Resize to save data
      );

      if (picked == null) return;

      // 1. Read file as Bytes (Works on Web & Mobile)
      final bytes = await picked.readAsBytes();

      // 2. Update Local Preview
      setState(() {
        _imageBytes = bytes;
      });

      final userId = supabase.auth.currentUser!.id;
      final fileExt = picked.path.split('.').last;
      final fileName =
          '$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExt';

      // 3. Upload Binary Data
      await supabase.storage.from('avatars').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: false),
          );

      // 4. Get Public URL
      final imageUrl = supabase.storage.from('avatars').getPublicUrl(fileName);

      // 5. Update Database
      await supabase.from('profiles').update({
        'avatar_url': imageUrl,
      }).eq('id', userId);

      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Profile updated!')));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text("Upload failed: $e")));
      }
    }
  }

  void _navigateToEditProfile() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EditProfileScreen(
          currentName: _displayName,
          currentBio: _bio,
        ),
      ),
    );
    if (result == true) {
      _fetchProfileData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = supabase.auth.currentUser;
    final currentUserId = currentUser?.id;
    final isOwnProfile = widget.userId == currentUserId;

    // Logic to decide which image to show
    ImageProvider? imageProvider;
    if (_imageBytes != null) {
      imageProvider = MemoryImage(_imageBytes!); // ✅ Local bytes (Web safe)
    } else if (_serverAvatarUrl != null) {
      imageProvider = NetworkImage(_serverAvatarUrl!); // Server URL
    } else {
      imageProvider =
          const NetworkImage('https://i.pravatar.cc/300?img=12'); // Default
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_displayName),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (isOwnProfile)
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: "Edit Profile",
              onPressed: _navigateToEditProfile,
            )
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // ✅ CHANGED: Stack added here for Background Image
            Stack(
              alignment: Alignment.center,
              children: [
                // 1. The Background Cover Image
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    image: const DecorationImage(
                      image: NetworkImage(
                          'https://images.unsplash.com/photo-1557683316-973673baf926?w=800&q=80'), // Placeholder Gradient
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                // 2. The Profile Picture (Centered)
                GestureDetector(
                  onTap: isOwnProfile ? _pickAndUploadImage : null,
                  child: CircleAvatar(
                    radius: 64, // Slightly bigger for border effect
                    backgroundColor: Theme.of(context)
                        .scaffoldBackgroundColor, // White border
                    child: CircleAvatar(
                      radius: 60,
                      backgroundImage: imageProvider,
                      child: isOwnProfile
                          ? const Align(
                              alignment: Alignment.bottomRight,
                              child:
                                  Icon(Icons.camera_alt, color: Colors.white70))
                          : null,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              _displayName,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 8),
              child: Text(
                _bio,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _StatItem(label: "Posts", count: _postCount.toString()),
                  _StatItem(
                      label: "Followers", count: _followersCount.toString()),
                  _StatItem(
                      label: "Following", count: _followingCount.toString()),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!isOwnProfile) ...[
                  ElevatedButton(
                    onPressed: isRequestPending || isFriend
                        ? null
                        : _toggleFriendStatus,
                    style: ElevatedButton.styleFrom(
                        backgroundColor: isFriend
                            ? Colors.green
                            : (isRequestPending ? Colors.grey : Colors.blue)),
                    child: Text(
                      isFriend
                          ? "Friends"
                          : (isRequestPending ? "Pending" : "Add Friend"),
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ChatScreen(
                            chatPartnerId: widget.userId,
                            chatPartnerName: _displayName,
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.chat_bubble_outline),
                    label: const Text("Message"),
                  ),
                ] else ...[
                  OutlinedButton.icon(
                    onPressed: _navigateToEditProfile,
                    icon: const Icon(Icons.edit),
                    label: const Text("Edit Profile"),
                  ),
                ]
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String count;
  const _StatItem({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(count,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }
}
