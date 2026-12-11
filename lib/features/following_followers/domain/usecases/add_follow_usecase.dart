import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class AddFollowUsecase {
  final FollowRepository repository;
  const AddFollowUsecase(this.repository);

  Future<void> call(String otherUserId) {
    return repository.addFollow(otherUserId);
  }
}
