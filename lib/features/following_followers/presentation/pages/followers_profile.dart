import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/follow_user_item.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/remove_user_bottom_sheet.dart';
import 'package:social_media_app/features/following_followers/presentation/widgets/user_search_field.dart';

class FollowersProfile extends StatefulWidget {
  const FollowersProfile({super.key});

  @override
  State<FollowersProfile> createState() => _FollowersProfileState();
}

class _FollowersProfileState extends State<FollowersProfile> {
  final searchController = TextEditingController();

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<String> users = [
    'John Doe',
    'Ahmed Ali',
    'Sara Khaled',
    'Mohammed Omar',
    'Lina Ahmad',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Followers "${users.length}"')),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            UserSearchField(controller: searchController),
            Expanded(
              child: ListView.builder(
                itemCount: users.length,
                itemBuilder: (context, index) {
                  return FollowUserItem(
                    userImage: null,
                    displayName: users[index],
                    username: '@johndoe',
                    onPressed: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return RemoveUserBottomSheet(
                            displayName: users[index],
                            onPressed: () {
                              setState(() {
                                users.removeAt(index);
                              });
                              context.pop();
                            },
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
