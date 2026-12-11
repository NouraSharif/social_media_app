import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class DeleteFollowersUsecase {
  final FollowRepository repository;
  const DeleteFollowersUsecase(this.repository);

  Future<void> call(String otherUserId) {
    return repository.deleteFollowers(otherUserId);
  }
}
