import 'package:social_media_app/features/following_followers/domain/entites/follow_user_entity.dart';

class FollowUserModel extends FollowUserEntity {
  const FollowUserModel({
    required super.id,
    required super.displayName,
    required super.username,
    super.image,
  });

  factory FollowUserModel.fromModel(Map<String, dynamic> json, String userId) {
    return FollowUserModel(
      id: userId,
      displayName: json['displayName'] ?? '',
      username: json['username'] ?? '',
      image: json['image'],
    );
  }
}
