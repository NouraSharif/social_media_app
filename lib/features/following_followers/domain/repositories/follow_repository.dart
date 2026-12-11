import 'package:social_media_app/features/following_followers/domain/entites/follow_user_entity.dart';

abstract class FollowRepository {
  Future<void> addFollow(String otherUserId);
  Future<void> deleteFollowing(String otherUserId);
  Future<bool> isFollowing(String otherUserId);
  Future<int> getFollowersCount(String userId);
  Future<int> getFollowingCount(String userId);
  Future<List<FollowUserEntity>> getFollowing(String userId);
  Future<List<FollowUserEntity>> getFollowers(String userId);
  Future<void> deleteFollowers(String otherUserId);
}
