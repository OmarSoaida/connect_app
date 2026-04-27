import 'package:image_picker/image_picker.dart';
import 'package:connect_app/features/posts/data/posts.dart';

abstract class PostsRepository {
  Future<Post> createPost({
    required XFile imageFile,
    required String content,
    required String userId,
  });

  Future<String?> uploadPostImage(XFile imageFile);

  Stream<List<Post>> getPostsStream();

  Future<void> toggleLike({
    required String postId,
    required String userId,
  });

  Future<List<Post>> getPosts();

  Future<void> deletePost(String postId);
}
