import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:social_media_app/core/injection_container.dart';
import 'package:social_media_app/core/routes/app_routes.dart';
import 'package:social_media_app/features/auth/presentation/bloc/auth/auth_bloc.dart';
import 'package:social_media_app/features/auth/presentation/bloc/verification/verification_cubit.dart';
import 'package:social_media_app/features/auth/presentation/pages/auth/auth_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/check_email/check_email_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/login/login_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/new_password/new_password_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/reset_password/reset_password_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/signup/signup_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/splash/splash_page.dart';
import 'package:social_media_app/features/auth/presentation/pages/verification/verification_page.dart';
import 'package:social_media_app/features/chat/presentation/bloc/chat/chat_bloc.dart';
import 'package:social_media_app/features/search/presentation/bloc/search_users_cubit.dart';
import 'package:social_media_app/features/chat/presentation/bloc/chats/chats_cubit.dart';
import 'package:social_media_app/features/chat/presentation/pages/chat_page.dart';
import 'package:social_media_app/features/chat/presentation/pages/messages_page.dart';
import 'package:social_media_app/features/chat/presentation/pages/search_chat_page.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_cubit.dart';
import 'package:social_media_app/features/following_followers/presentation/bloc/follow_user_cubit.dart';
import 'package:social_media_app/features/following_followers/presentation/pages/followers_profile.dart';
import 'package:social_media_app/features/following_followers/presentation/pages/following_profile.dart';
import 'package:social_media_app/features/following_followers/presentation/pages/user_profile_page.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_bloc.dart';
import 'package:social_media_app/features/home/presentation/bloc/post_feed_event.dart';
import 'package:social_media_app/features/posts/domain/usecases/get_posts_usecase.dart';
import 'package:social_media_app/features/posts/domain/usecases/toggle_post_like_usecase.dart';
import 'package:social_media_app/features/profile/presentation/bloc/profile/profile_cubit.dart';
import 'package:social_media_app/features/profile/presentation/pages/complete_profile_page.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:social_media_app/core/theme/app_text_styles.dart';
import 'package:social_media_app/features/create_post/presentation/pages/create_post_page.dart';
import 'package:social_media_app/features/home/presentation/pages/home_page.dart';
import 'package:social_media_app/features/post_details/presentation/pages/post_details.dart';

import '../../features/home/presentation/pages/home_shell.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: FirebaseAuth.instance.currentUser != null
      ? AppRoutes.home
      : AppRoutes.auth,

  routes: [
    GoRoute(
      path: AppRoutes.splash,
      builder: (context, builder) => const SplashPage(),
    ),
    GoRoute(path: AppRoutes.auth, builder: (context, builder) => AuthPage()),
    GoRoute(path: AppRoutes.login, builder: (context, builder) => LoginPage()),
    GoRoute(
      path: AppRoutes.signup,
      builder: (context, builder) => SignUpPage(),
    ),
    GoRoute(
      path: AppRoutes.resetPassword,
      builder: (context, builder) => BlocProvider(
        create: (context) => AuthBloc(
          signupUseCase,
          loginUseCase,
          sendResetOtpUseCase,
          verifyResetUseCase,
          resetPasswordUseCase,

          createBasicProfile,
        ),
        child: ResetPasswordPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.checkEmail,
      builder: (context, builder) => BlocProvider(
        create: (context) => AuthBloc(
          signupUseCase,
          loginUseCase,
          sendResetOtpUseCase,
          verifyResetUseCase,
          resetPasswordUseCase,
          createBasicProfile,
        ),
        child: CheckEmailPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.newPassword,
      builder: (context, builder) => BlocProvider(
        create: (context) => AuthBloc(
          signupUseCase,
          loginUseCase,
          sendResetOtpUseCase,
          verifyResetUseCase,
          resetPasswordUseCase,
          createBasicProfile,
        ),
        child: NewPasswordPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.verification,
      builder: (context, builder) {
        return BlocProvider(
          create: (context) => VerificationCubit(verificationUseCase),
          child: VerificationPage(),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.completeProfile,
      builder: (context, state) {
        final user = FirebaseAuth.instance.currentUser;
        if (user == null) {
          return const Scaffold(
            body: Center(
              child: Text('Please log in first.', style: AppTextStyles.body),
            ),
          );
        }
        return BlocProvider(
          create: (context) => ProfileCubit(
            saveProfile: saveProfile,
            getProfile: getProfile,
            uploadProfileImage: uploadProfileImage,
            updateProfileUseCase: updateProfile,
          ),
          child: CompleteProfilePage(uid: user.uid),
        );
      },
    ),

    GoRoute(
      path: AppRoutes.postDetails,
      builder: (context, state) {
        final postId = state.pathParameters['postId'];
        return PostDetailsPage(postId: postId!);
      },
    ),
    GoRoute(
      path: AppRoutes.createPost,
      builder: (context, state) {
        return CreatePostPage();
      },
    ),
    // home shell navigation
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return HomeShell(navigationShell: navigationShell);
      },

      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.home,
              builder: (context, state) {
                return const HomePage();
              },
            ),
          ],
        ),

        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.community,
              builder: (context, state) {
                return Container();
              },
            ),
          ],
        ),

        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.messages,
              builder: (context, state) => BlocProvider(
                create: (context) => ChatsCubit(
                  getChatsUseCase: getChatsUseCase,
                  deleteChatUseCase: deleteChatUseCase,
                  getUnreadMessageCountUseCase: getUnreadMessageCountUseCase,
                  getChatsWithUnreadMessagesUseCase:
                      getChatsWithUnreadMessagesUseCase,
                ),
                child: MessagesPage(),
              ),
            ),
          ],
        ),

        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.profile,
              builder: (context, state) {
                return Container();
              },
            ),
          ],
        ),
      ],
    ),
    GoRoute(
      path: AppRoutes.searchChat,
      builder: (context, builder) => BlocProvider(
        create: (((context) => SearchUsersCubit(searchUsersUsecase))),
        child: SearchChatPage(),
      ),
    ),
    GoRoute(
      path: AppRoutes.chat,
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;

        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => ChatBloc(
                sendMessageUseCase: sendMessageUseCase,
                getMessagesUseCase: getMessagesUseCase,
                uploadChatImageUseCase: uploadChatImageUseCase,
                getOrCreateChatUseCase: getOrCreateChatUseCase,
                markMessagesAsReadUseCase: markMessagesAsReadUseCase,
              ),
            ),
            BlocProvider(
              create: (context) => ProfileCubit(
                getProfile: getProfile,
                saveProfile: saveProfile,
                uploadProfileImage: uploadProfileImage,
                updateProfileUseCase: updateProfile,
              ),
            ),
          ],
          child: ChatPage(
            otherUserId: data['otherUserId'] as String,
            chatId: data['chatId'] as String?,
          ),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.userProfile,
      builder: (context, state) {
        final userId = state.extra as String;

        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (context) => PostFeedBloc(
                togglePostLikeUseCase: sl<TogglePostLikeUseCase>(),
                getPostsUseCase: sl<GetPostsUseCase>(),
              )..add(const PostFeedRequested()),
            ),
            BlocProvider(
              create: ((context) => FollowCubit(
                addFollowUsecase: addFollowUsecase,
                deleteFollowingUsecase: deleteFollowingUsecase,
                isFollowingUsecase: isFollowingUsecase,
                followingCountUsecase: followingCountUsecase,
                followersCountUsecase: followersCountUsecase,
              )),
            ),
            BlocProvider(
              create: ((context) => ProfileCubit(
                getProfile: getProfile,
                saveProfile: saveProfile,
                uploadProfileImage: uploadProfileImage,
                updateProfileUseCase: updateProfile,
              )),
            ),
          ],
          child: UserProfilePage(userId: userId),
        );
      },
    ),
    GoRoute(
      path: AppRoutes.followingProfile,
      builder: (context, state) {
        final userId = state.extra as String;
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: ((context) => FollowUserCubit(
                getFollowingUsecase: getFollowingUsecase,
                getFollowersUsecase: getFollowersUsecase,
                deleteFollowersUsecase: deleteFollowersUsecase,
              )),
            ),
            BlocProvider(
              create: ((context) => FollowCubit(
                addFollowUsecase: addFollowUsecase,
                deleteFollowingUsecase: deleteFollowingUsecase,
                isFollowingUsecase: isFollowingUsecase,
                followingCountUsecase: followingCountUsecase,
                followersCountUsecase: followersCountUsecase,
              )),
            ),
          ],
          child: FollowingProfile(userId: userId),
        );
      },
    ),

    GoRoute(
      path: AppRoutes.followersProfile,
      builder: (context, state) {
        final userId = state.extra as String;
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: ((context) => FollowUserCubit(
                getFollowingUsecase: getFollowingUsecase,
                getFollowersUsecase: getFollowersUsecase,
                deleteFollowersUsecase: deleteFollowersUsecase,
              )),
            ),
            BlocProvider(
              create: ((context) => FollowCubit(
                addFollowUsecase: addFollowUsecase,
                deleteFollowingUsecase: deleteFollowingUsecase,
                isFollowingUsecase: isFollowingUsecase,
                followingCountUsecase: followingCountUsecase,
                followersCountUsecase: followersCountUsecase,
              )),
            ),
          ],
          child: FollowersProfile(userId: userId),
        );
      },
    ),
  ],
);
