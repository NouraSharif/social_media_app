import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:social_media_app/features/following_followers/domain/usecases/add_follow_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/delete_following_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/followers_count_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/following_count_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/is_following_usecase.dart';

import 'package:social_media_app/features/following_followers/presentation/bloc/follow_state.dart';

class FollowCubit extends Cubit<FollowState> {
  final AddFollowUsecase addFollowUsecase;
  final DeleteFollowingUsecase deleteFollowingUsecase;
  final IsFollowingUsecase isFollowingUsecase;
  final FollowingCountUseCase followingCountUsecase;
  final FollowersCountUseCase followersCountUsecase;

  FollowCubit({
    required this.addFollowUsecase,
    required this.deleteFollowingUsecase,
    required this.isFollowingUsecase,
    required this.followingCountUsecase,
    required this.followersCountUsecase,
  }) : super(const FollowState());

  Future<void> addFollow(String otherUserId) async {
    emit(
      state.copyWith(
        isActionLoading: true,
        actionStatus: FollowActionStatus.loading,
        clearError: true,
      ),
    );

    try {
      await addFollowUsecase.call(otherUserId);

      if (isClosed) return;

      emit(
        state.copyWith(
          isActionLoading: false,
          actionStatus: FollowActionStatus.added,
        ),
      );

      // Refresh counts
      await getFollowCounts(otherUserId);
    } catch (e) {
      emit(
        state.copyWith(
          isActionLoading: false,
          actionStatus: FollowActionStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> deleteFollowing(String otherUserId) async {
    emit(
      state.copyWith(
        isActionLoading: true,
        actionStatus: FollowActionStatus.loading,
        clearError: true,
      ),
    );

    try {
      await deleteFollowingUsecase.call(otherUserId);

      if (isClosed) return;

      emit(
        state.copyWith(
          isActionLoading: false,
          actionStatus: FollowActionStatus.deleted,
        ),
      );

      // Refresh counts
      await getFollowCounts(otherUserId);
    } catch (e) {
      emit(
        state.copyWith(
          isActionLoading: false,
          actionStatus: FollowActionStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<bool> isFollowing(String otherUserId) async {
    bool isFollowing = false;

    emit(
      state.copyWith(
        isActionLoading: true,
        actionStatus: FollowActionStatus.loading,
        clearError: true,
      ),
    );

    try {
      isFollowing = await isFollowingUsecase.call(otherUserId);

      if (isClosed) return isFollowing;

      emit(
        state.copyWith(
          isActionLoading: false,
          actionStatus: isFollowing
              ? FollowActionStatus.added
              : FollowActionStatus.deleted,
        ),
      );
    } catch (e) {
      if (isClosed) return isFollowing;

      emit(
        state.copyWith(
          isActionLoading: false,
          actionStatus: FollowActionStatus.error,
          errorMessage: e.toString(),
        ),
      );
    }

    return isFollowing;
  }

  // Get Followers and Following Counts
  Future<void> getFollowCounts(String userId) async {
    emit(state.copyWith(isCountsLoading: true, clearError: true));

    try {
      final results = await Future.wait([
        followersCountUsecase.call(userId),
        followingCountUsecase.call(userId),
      ]);

      if (isClosed) return;

      emit(
        state.copyWith(
          followersCount: results[0],
          followingCount: results[1],
          isCountsLoading: false,
        ),
      );
    } catch (e) {
      if (isClosed) return;

      emit(state.copyWith(isCountsLoading: false, errorMessage: e.toString()));
    }
  }
}
