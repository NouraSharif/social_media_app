import 'package:social_media_app/features/following_followers/data/model/follow_user_model.dart';

abstract class FollowRemoteDataSource {
  Future<void> addFollow(String otherUserId);
  Future<void> deleteFollowing(String otherUserId);
  Future<bool> isFollowing(String otherUserId);
  Future<int> getFollowersCount(String userId);
  Future<int> getFollowingCount(String userId);
  Future<List<FollowUserModel>> getFollowing(String userId);
  Future<List<FollowUserModel>> getFollowers(String userId);
  Future<void> deleteFollowers(String otherUserId);
}
