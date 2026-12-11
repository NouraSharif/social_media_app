import 'package:equatable/equatable.dart';

enum FollowActionStatus { initial, loading, added, deleted, error }

class FollowState extends Equatable {
  // Counts
  final int followersCount;
  final int followingCount;

  // Loading states
  final bool isCountsLoading;
  final bool isActionLoading;

  // Follow action status
  final FollowActionStatus actionStatus;

  // Error
  final String? errorMessage;

  const FollowState({
    this.followersCount = 0,
    this.followingCount = 0,
    this.isCountsLoading = false,
    this.isActionLoading = false,
    this.actionStatus = FollowActionStatus.initial,
    this.errorMessage,
  });

  FollowState copyWith({
    int? followersCount,
    int? followingCount,
    bool? isCountsLoading,
    bool? isActionLoading,
    FollowActionStatus? actionStatus,
    String? errorMessage,
    bool clearError = false,
  }) {
    return FollowState(
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
      isCountsLoading: isCountsLoading ?? this.isCountsLoading,
      isActionLoading: isActionLoading ?? this.isActionLoading,
      actionStatus: actionStatus ?? this.actionStatus,
      errorMessage: clearError ? null : errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [
    followersCount,
    followingCount,
    isCountsLoading,
    isActionLoading,
    actionStatus,
    errorMessage,
  ];
}
