import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class DeleteFollowingUsecase {
  final FollowRepository repository;
  const DeleteFollowingUsecase(this.repository);

  Future<void> call(String otherUserId) {
    return repository.deleteFollowing(otherUserId);
  }
}
