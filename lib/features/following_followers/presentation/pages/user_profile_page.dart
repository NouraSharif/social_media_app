import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/constants/app_colors.dart';
import 'package:social_media_app/core/routes/app_routes.dart';
import 'package:social_media_app/core/theme/app_text_styles.dart';
import 'package:social_media_app/core/widgets/app_snack_bar.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/profile_action_buttons.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/profile_header.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_bloc.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_event.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_state.dart';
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
              BlocConsumer<PostFeedBloc, PostFeedState>(
                listener: (context, state) {
                  if (state.errorMessage != null) {
                    AppSnackBar.showError(context, state.errorMessage!);
                  }
                },
                builder: (context, state) {
                  switch (state.status) {
                    case PostFeedStatus.initial:
                    case PostFeedStatus.loading:
                      return const Center(child: CircularProgressIndicator());

                    case PostFeedStatus.failure:
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text(
                              'Could not load posts. Please try again.',
                            ),
                            TextButton(
                              onPressed: () => context.read<PostFeedBloc>().add(
                                const PostFeedRequested(),
                              ),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      );

                    case PostFeedStatus.success:
                      if (state.posts.isEmpty) {
                        return const Center(
                          child: Text('No posts yet. Create the first one!'),
                        );
                      }
                      return ListView.builder(
                        itemCount: state.posts.length,
                        itemBuilder: (_, index) {
                          final post = state.posts[index];
                          Future<void> openPostDetails() async {
                            final deleted = await context.push<bool>(
                              AppRoutes.postDetailsPath(post.id),
                            );
                            if (context.mounted) {
                              if (deleted == true) {
                                AppSnackBar.showSuccess(
                                  context,
                                  'Post deleted successfully.',
                                );
                                context.read<PostFeedBloc>().add(
                                  PostFeedPostDeleted(post.id),
                                );
                              }
                              context.read<PostFeedBloc>().add(
                                const PostFeedRequested(),
                              );
                            }
                          }

                          return PostCard(
                            key: ValueKey(post.id),
                            post: post,
                            onDeleted: () {
                              if (!context.mounted) return;
                              AppSnackBar.showSuccess(
                                context,
                                'Post deleted successfully.',
                              );
                              context.read<PostFeedBloc>().add(
                                PostFeedPostDeleted(post.id),
                              );
                            },
                            onLikeTap: state.likingPostIds.contains(post.id)
                                ? null
                                : () {
                                    context.read<PostFeedBloc>().add(
                                      PostFeedLikeToggled(post),
                                    );
                                  },
                            onTap: openPostDetails,
                            onCommentTap: openPostDetails,
                          );
                        },
                      );
                  }
                },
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
