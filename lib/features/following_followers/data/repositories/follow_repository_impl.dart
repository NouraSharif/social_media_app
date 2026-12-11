import 'package:social_media_app/features/following_followers/data/datasources/follow_remote_data_source.dart';
import 'package:social_media_app/features/following_followers/domain/entites/follow_user_entity.dart';
import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class FollowRepositoryImpl implements FollowRepository {
  final FollowRemoteDataSource dataSource;
  const FollowRepositoryImpl(this.dataSource);
  @override
  Future<void> addFollow(String otherUsedrId) {
    return dataSource.addFollow(otherUsedrId);
  }

  @override
  Future<void> deleteFollowing(String otherUsedrId) {
    return dataSource.deleteFollowing(otherUsedrId);
  }

  @override
  Future<bool> isFollowing(String otherUserId) {
    return dataSource.isFollowing(otherUserId);
  }

  @override
  Future<int> getFollowersCount(String userId) {
    return dataSource.getFollowersCount(userId);
  }

  @override
  Future<int> getFollowingCount(String userId) {
    return dataSource.getFollowingCount(userId);
  }

  @override
  Future<List<FollowUserEntity>> getFollowing(String userId) {
    return dataSource.getFollowing(userId);
  }

  @override
  Future<List<FollowUserEntity>> getFollowers(String userId) {
    return dataSource.getFollowers(userId);
  }

  @override
  Future<void> deleteFollowers(String otherUserId) {
    return dataSource.deleteFollowers(otherUserId);
  }
}
