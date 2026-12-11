import 'package:social_media_app/features/following_followers/domain/repositories/follow_repository.dart';

class FollowersCountUseCase {
  final FollowRepository repository;

  FollowersCountUseCase(this.repository);

  Future<int> call(String userId) async {
    return await repository.getFollowersCount(userId);
  }
}
