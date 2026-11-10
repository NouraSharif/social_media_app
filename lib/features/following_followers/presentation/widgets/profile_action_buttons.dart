import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app/core/constants/app_colors.dart';
import 'package:social_media_app/core/utils/context_extension.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/remove_user_bottom_sheet.dart';

class ProfileActionButtons extends StatelessWidget {
  const ProfileActionButtons({
    super.key,
    required this.isFollowing,
    required this.displayName,
    required this.onFollow,
    required this.onRemoveUser,
    required this.onChat,
  });

  final bool isFollowing;
  final String displayName;
  final VoidCallback onFollow;
  final VoidCallback onRemoveUser;
  final VoidCallback onChat;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              style: isFollowing
                  ? ElevatedButton.styleFrom(
                      backgroundColor: AppColors.orangeSurface,
                      foregroundColor: AppColors.primary,
                      elevation: 0,
                      shadowColor: Colors.transparent,
                    )
                  : null,
              onPressed: () {
                if (isFollowing) {
                  showModalBottomSheet(
                    context: context,
                    builder: (context) {
                      return RemoveUserBottomSheet(
                        displayName: displayName,
                        onPressed: onRemoveUser,
                      );
                    },
                  );
                } else {
                  onFollow();
                }
              },
              child: Text(isFollowing ? 'Following' : 'Follow'),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: context.h(50),
            width: context.w(50),
            decoration: BoxDecoration(
              color: AppColors.orangeSurface,
              borderRadius: BorderRadius.circular(10),
            ),
            child: IconButton(
              onPressed: onChat,
              icon: const Icon(
                CupertinoIcons.chat_bubble_text_fill,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
