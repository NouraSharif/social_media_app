import 'package:equatable/equatable.dart';
import 'package:social_media_app/features/following_followers/domain/entites/follow_user_entity.dart';

sealed class FollowUserState extends Equatable {
  const FollowUserState();

  @override
  List<Object?> get props => [];
}

class FollowUserInitial extends FollowUserState {}

class FollowUserLoading extends FollowUserState {}

class FollowingLoaded extends FollowUserState {
  final List<FollowUserEntity> following;

  const FollowingLoaded({required this.following});

  @override
  List<Object?> get props => [following];
}

class FollowersLoaded extends FollowUserState {
  final List<FollowUserEntity> followers;

  const FollowersLoaded({required this.followers});

  @override
  List<Object?> get props => [followers];
}

class FollowUserError extends FollowUserState {
  final String message;

  const FollowUserError({required this.message});

  @override
  List<Object?> get props => [message];
}
