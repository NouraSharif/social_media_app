import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/constants/app_colors.dart';
import 'package:social_media_app/core/routes/app_routes.dart';
import 'package:social_media_app/core/theme/app_text_styles.dart';
import 'package:social_media_app/core/widgets/app_snack_bar.dart';
import 'package:social_media_app/core/widgets/empty_state_message.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_cubit.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_state.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/profile_action_buttons.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/profile_header.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_bloc.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_event.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_state.dart';
import 'package:social_media_app/features/posts/presentation/widgets/post_card.dart';
import 'package:social_media_app/features/profile/presentation/bloc/profile/profile_cubit.dart';
import 'package:social_media_app/features/profile/presentation/bloc/profile/profile_state.dart';

class UserProfilePage extends StatefulWidget {
  final String userId;

  const UserProfilePage({super.key, required this.userId});

  @override
  State<UserProfilePage> createState() => _UserProfilePageState();
}

class _UserProfilePageState extends State<UserProfilePage> {
  bool isFollowing = false;

  @override
  void initState() {
    super.initState();

    checkFollowing();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<FollowCubit>().getFollowCounts(widget.userId);
    });
    //get user profile
    context.read<ProfileCubit>().get(widget.userId);
  }

  Future<void> checkFollowing() async {
    final result = await context.read<FollowCubit>().isFollowing(widget.userId);

    if (!mounted) return;

    setState(() {
      isFollowing = result;
    });
  }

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
              child: BlocBuilder<ProfileCubit, ProfileState>(
                builder: (context, state) {
                  if (state is ProfileFailure) {
                    AppSnackBar.showError(context, state.message);
                  }

                  if (state is ProfileSuccess) {
                    final user = state.profile;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        BlocBuilder<FollowCubit, FollowState>(
                          builder: (context, followState) {
                            return ProfileHeader(
                              displayName: user.displayName,
                              image: user.profileImageUrl,
                              postCount: '20',
                              followersCount: '${followState.followersCount}',
                              followingCount: '${followState.followingCount}',
                              onTapFollowers: () {
                                context.push(
                                  AppRoutes.followersProfile,
                                  extra: widget.userId,
                                );
                              },
                              onTapFollowing: () {
                                context.push(
                                  AppRoutes.followingProfile,
                                  extra: widget.userId,
                                );
                              },
                            );
                          },
                        ),
                        if (user.bio.isNotEmpty == true)
                          Padding(
                            padding: const EdgeInsets.only(
                              bottom: 16,
                              left: 20,
                              right: 20,
                            ),
                            child: Text(user.bio),
                          ),

                        ProfileActionButtons(
                          displayName: user.displayName,
                          isFollowing: isFollowing,
                          onFollow: () {
                            setState(() {
                              isFollowing = true;
                            });

                            context.read<FollowCubit>().addFollow(
                              widget.userId,
                            );
                          },
                          onRemoveUser: () {
                            setState(() {
                              isFollowing = false;
                            });

                            context.read<FollowCubit>().deleteFollowing(
                              widget.userId,
                            );

                            context.pop();
                          },
                          onChat: () {
                            context.push(
                              AppRoutes.chat,
                              extra: {'otherUserId': widget.userId},
                            );
                          },
                        ),

                        const SizedBox(height: 20),
                      ],
                    );
                  }

                  return const SizedBox.shrink();
                },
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
                        EmptyStateMessage(
                          message: 'No posts yet. Create the first one!',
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
