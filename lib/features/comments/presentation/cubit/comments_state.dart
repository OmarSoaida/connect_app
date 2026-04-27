import 'package:equatable/equatable.dart';
import '../../domain/entities/comment.dart';

/// Base state for comments feature
abstract class CommentsState extends Equatable {
  @override
  List<Object?> get props => [];
}

/// Initial state
class CommentsInitial extends CommentsState {}

/// Loading state
class CommentsLoading extends CommentsState {}

/// Loaded state with comments
class CommentsLoaded extends CommentsState {
  final List<Comment> comments;
  final int commentCount;

  CommentsLoaded({
    required this.comments,
    required this.commentCount,
  });

  @override
  List<Object?> get props => [comments, commentCount];
}

/// Error state
class CommentsError extends CommentsState {
  final String message;

  CommentsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Adding comment state
class CommentAdding extends CommentsState {}

/// Comment added successfully
class CommentAdded extends CommentsState {
  final Comment comment;

  CommentAdded(this.comment);

  @override
  List<Object?> get props => [comment];
}

/// Comment add error
class CommentAddError extends CommentsState {
  final String message;

  CommentAddError(this.message);

  @override
  List<Object?> get props => [message];
}
