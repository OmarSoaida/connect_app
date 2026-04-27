import '../repositories/comments_repository.dart';

/// Use case for deleting a comment
class DeleteComment {
  final CommentsRepository repository;

  DeleteComment(this.repository);

  /// Delete a comment by ID
  Future<void> call(String commentId) async {
    if (commentId.isEmpty) {
      throw Exception('Comment ID cannot be empty');
    }

    return await repository.deleteComment(commentId);
  }
}
