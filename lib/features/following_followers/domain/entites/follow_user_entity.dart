class FollowUserEntity {
  final String id;
  final String displayName;
  final String username;
  final String? image;

  const FollowUserEntity({
    required this.id,
    required this.displayName,
    required this.username,
    this.image,
  });
}
