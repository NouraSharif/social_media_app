import 'package:social_media_app/features/following_followers/domain/entites/follow_user_entity.dart';
import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class GetFollowingUsecase {
  final FollowRepository repository;
  const GetFollowingUsecase(this.repository);

  Future<List<FollowUserEntity>> call(String userId) {
    return repository.getFollowing(userId);
  }
}
