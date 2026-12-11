import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/delete_followers_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/get_followers_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/get_following_usecase.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_user_state.dart';

class FollowUserCubit extends Cubit<FollowUserState> {
  final GetFollowingUsecase getFollowingUsecase;
  final GetFollowersUsecase getFollowersUsecase;
  final DeleteFollowersUsecase deleteFollowersUsecase;
  FollowUserCubit({
    required this.getFollowingUsecase,
    required this.getFollowersUsecase,
    required this.deleteFollowersUsecase,
  }) : super(FollowUserInitial());

  Future getFollowing(String userId) async {
    emit(FollowUserLoading());

    try {
      final data = await getFollowingUsecase.call(userId);
      emit(FollowingLoaded(following: data));
    } catch (e) {
      emit(FollowUserError(message: e.toString()));
    }
  }

  Future getFollowers(String userId) async {
    emit(FollowUserLoading());

    try {
      final data = await getFollowersUsecase.call(userId);
      emit(FollowersLoaded(followers: data));
    } catch (e) {
      emit(FollowUserError(message: e.toString()));
    }
  }

  Future<void> deleteFollowers(String otherUserId) async {
    emit(FollowUserLoading());

    try {
      await deleteFollowersUsecase.call(otherUserId);
      emit(FollowUserInitial());
    } catch (e) {
      emit(FollowUserError(message: e.toString()));
    }
  }
}
