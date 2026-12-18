import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/routes/app_routes.dart';
import 'package:social_media_app/core/widgets/app_snack_bar.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_user_cubit.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_user_state.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/follow_user_item.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/remove_user_bottom_sheet.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/user_search_field.dart';

class FollowersProfile extends StatefulWidget {
  final String userId;
  const FollowersProfile({super.key, required this.userId});

  @override
  State<FollowersProfile> createState() => _FollowersProfileState();
}

class _FollowersProfileState extends State<FollowersProfile> {
  final searchController = TextEditingController();

  final String currentUserId = FirebaseAuth.instance.currentUser!.uid;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    context.read<FollowUserCubit>().getFollowers(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FollowUserCubit, FollowUserState>(
          builder: (context, state) {
            final count = state is FollowersLoaded ? state.followers.length : 0;

            return Text('Followers "$count"');
          },
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            UserSearchField(controller: searchController),
            Expanded(
              child: BlocConsumer<FollowUserCubit, FollowUserState>(
                listener: (context, state) {
                  if (state is FollowUserError) {
                    AppSnackBar.showError(context, state.message);
                  }
                },
                builder: (context, state) {
                  if (state is FollowUserLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (state is FollowersLoaded) {
                    if (state.followers.isEmpty) {
                      return const Center(child: Text('No followers found.'));
                    }

                    return ListView.builder(
                      itemCount: state.followers.length,
                      itemBuilder: (context, index) {
                        final user = state.followers[index];

                        return FollowUserItem(
                          userImage: user.image,
                          displayName: user.displayName,
                          username: user.username,
                          isOwner: currentUserId == widget.userId,
                          onPressed: () {
                            final followUserCubit = context
                                .read<FollowUserCubit>();
                            showModalBottomSheet(
                              context: context,
                              builder: (bottomSheetContext) {
                                return BlocProvider.value(
                                  value: followUserCubit,
                                  child: RemoveUserBottomSheet(
                                    displayName:
                                        state.followers[index].displayName,
                                    onPressed: () async {
                                      await followUserCubit.deleteFollowers(
                                        user.id,
                                      );

                                      await followUserCubit.getFollowers(
                                        widget.userId,
                                      );

                                      if (bottomSheetContext.mounted) {
                                        Navigator.pop(bottomSheetContext);
                                      }
                                    },
                                  ),
                                );
                              },
                            );
                          },
                          onTap: () {
                            context.push(AppRoutes.userProfile, extra: user.id);
                          },
                        );
                      },
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
