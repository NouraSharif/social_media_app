import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class IsFollowingUsecase {
  final FollowRepository repository;
  const IsFollowingUsecase(this.repository);

  Future<bool> call(String otherUserId) {
    return repository.isFollowing(otherUserId);
  }
}
