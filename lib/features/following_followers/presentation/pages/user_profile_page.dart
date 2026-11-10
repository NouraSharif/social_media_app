import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/constants/app_colors.dart';
import 'package:social_media_app/core/theme/app_text_styles.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/profile_action_buttons.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/profile_header.dart';
import 'package:social_media_app/features/posts/domain/entities/post_entity.dart';
import 'package:social_media_app/features/posts/presentation/widgets/post_card.dart';

class UserProfilePage extends StatefulWidget {
  const UserProfilePage({super.key});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool isFollowing = false;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Profile'),
          actions: [
            Container(
              height: 44,
              width: 44,
              margin: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: IconButton(
                onPressed: () {},
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.secondaryIconColor,
                ),
              ),
            ),
          ],
        ),
        body: NestedScrollView(
          floatHeaderSlivers: true,
          headerSliverBuilder: (context, innerBoxIsScrolled) => [
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileHeader(
                    displayName: 'Ahmed M. Al-Azaiza',
                    image: null,
                    postCount: '20',
                    followersCount: '100K',
                    followingCount: '250',
                  ),
                  Container(
                    padding: const EdgeInsets.only(
                      bottom: 16,
                      left: 20,
                      right: 20,
                    ),
                    child: const Text(
                      "Business account: @uxui.master\nUXUI Designer @crowdbotics👨‍💼",
                    ),
                  ),
                  ProfileActionButtons(
                    displayName: 'Ahmed M. Al-Azaiza',
                    isFollowing: isFollowing,
                    onFollow: () {
                      setState(() {
                        isFollowing = true;
                      });
                    },
                    onRemoveUser: () {
                      setState(() {
                        isFollowing = false;
                      });
                      context.pop();
                    },
                    onChat: () {},
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            ),
            SliverPersistentHeader(
              pinned: true,
              delegate: _TabBarDelegate(
                TabBar(
                  overlayColor: WidgetStateProperty.all(Colors.transparent),
                  splashFactory: NoSplash.splashFactory,
                  unselectedLabelStyle: AppTextStyles.body.copyWith(
                    color: const Color(0xFF7C7C7C),
                    fontSize: 16,
                  ),
                  labelStyle: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                  labelColor: AppColors.iconColor,
                  tabs: const [
                    Tab(text: 'Wall'),
                    Tab(text: 'Media'),
                    Tab(text: 'Likes'),
                  ],
                ),
              ),
            ),
          ],
          body: TabBarView(
            children: [
              ListView.builder(
                itemCount: 10,
                itemBuilder: (context, index) => PostCard(
                  post: PostEntity(
                    id: '3',
                    displayName: 'Ahmed M. Al-Azaiza',
                    timeAgo: '2 hours ago',
                    content: 'This is a sample post.',
                    likesCount: 10,
                    commentsCount: 5,
                    repostsCount: 2,
                  ),
                ),
              ),
              const Center(child: Text('Media')),
              const Center(child: Text('Likes')),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height + 2;

  @override
  double get maxExtent => tabBar.preferredSize.height + 2;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Divider(height: 1, color: Colors.grey[300]),
          tabBar,
          Divider(height: 1, color: Colors.grey[300]),
        ],
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarDelegate oldDelegate) =>
      tabBar != oldDelegate.tabBar;
}
