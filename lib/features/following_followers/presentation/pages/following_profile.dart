import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/routes/app_routes.dart';
import 'package:social_media_app/core/widgets/app_snack_bar.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_cubit.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_user_cubit.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_user_state.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/follow_user_item.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/remove_user_bottom_sheet.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/user_search_field.dart';

class FollowingProfile extends StatefulWidget {
  final String userId;
  const FollowingProfile({super.key, required this.userId});

  @override
  State<FollowingProfile> createState() => _FollowingProfileState();
}

class _FollowingProfileState extends State<FollowingProfile> {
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

    context.read<FollowUserCubit>().getFollowing(widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: BlocBuilder<FollowUserCubit, FollowUserState>(
          builder: (context, state) {
            final count = state is FollowingLoaded ? state.following.length : 0;

            return Text('Following "$count"');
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

                  if (state is FollowingLoaded) {
                    if (state.following.isEmpty) {
                      return const Center(
                        child: Text('No following users found.'),
                      );
                    }

                    return ListView.builder(
                      itemCount: state.following.length,
                      itemBuilder: (context, index) {
                        final user = state.following[index];

                        return FollowUserItem(
                          userImage: user.image,
                          displayName: user.displayName,
                          username: user.username,
                          isOwner: currentUserId == widget.userId,
                          onPressed: () {
                            final followCubit = context.read<FollowCubit>();
                            final followUserCubit = context
                                .read<FollowUserCubit>();

                            showModalBottomSheet(
                              context: context,
                              builder: (bottomSheetContext) {
                                return BlocProvider.value(
                                  value: followCubit,
                                  child: RemoveUserBottomSheet(
                                    displayName: user.displayName,
                                    onPressed: () async {
                                      await followCubit.deleteFollowing(
                                        user.id,
                                      );
                                      await followUserCubit.getFollowing(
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
