import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class FollowingCountUseCase {
  final FollowRepository repository;

  FollowingCountUseCase(this.repository);

  Future<int> call(String userId) async {
    return await repository.getFollowingCount(userId);
  }
}
