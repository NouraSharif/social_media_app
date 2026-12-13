import 'package:equatable/equatable.dart';
import 'package:social_media_app/features/posts/domain/entities/post_entity.dart';

sealed class PostFeedEvent extends Equatable {
  const PostFeedEvent();

  @override
  List<Object?> get props => [];
}

class PostFeedRequested extends PostFeedEvent {
  const PostFeedRequested();
}

class PostFeedPostDeleted extends PostFeedEvent {
  final String postId;
  const PostFeedPostDeleted(this.postId);

  @override
  List<Object?> get props => [postId];
}

class PostFeedLikeToggled extends PostFeedEvent {
  final PostEntity post;
  const PostFeedLikeToggled(this.post);

  @override
  List<Object?> get props => [post];
}
