import 'package:flutter/cupertino.dart';
import 'package:social_media_app/core/constants/app_colors.dart';
import 'package:social_media_app/core/utils/context_extension.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/stat_item.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader({
    super.key,
    this.image,
    required this.displayName,
    required this.postCount,
    required this.followersCount,
    required this.followingCount,
    required this.onTapFollowers,
    required this.onTapFollowing,
  });

  final String? image;
  final String displayName;
  final String postCount;
  final String followersCount;
  final String followingCount;
  final void Function() onTapFollowers;
  final void Function() onTapFollowing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            height: 81,
            width: 81,
            decoration: BoxDecoration(
              color: const Color(0xFFCED5DC),
              borderRadius: BorderRadius.circular(10),
            ),
            child: image != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      image!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            CupertinoIcons.person_fill,
                            color: Color(0xFF9397A8),
                            size: 43,
                          ),
                        );
                      },
                    ),
                  )
                : const Icon(
                    CupertinoIcons.person_fill,
                    color: Color(0xFF9397A8),
                    size: 43,
                  ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  spacing: context.w(46),
                  children: [
                    Expanded(
                      child: StatItem(title: 'Posts', number: postCount),
                    ),
                    Expanded(
                      child: StatItem(
                        title: 'Followers',
                        number: followersCount,
                        onTap: onTapFollowers,
                      ),
                    ),
                    Expanded(
                      child: StatItem(
                        title: 'Following',
                        number: followingCount,
                        onTap: onTapFollowing,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
