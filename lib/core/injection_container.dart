import 'package:social_media_app/features/following_followers/data/datasources/follow_remote_data_source_impl.dart';
import 'package:social_media_app/features/following_followers/data/repositories/follow_repository_impl.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/add_follow_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/delete_followers_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/delete_following_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/followers_count_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/following_count_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/get_followers_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/get_following_usecase.dart';
import 'package:social_media_app/features/following_followers/domain/usecases/is_following_usecase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:get_it/get_it.dart';
import 'package:social_media_app/features/create_post/data/datasources/create_post_remote_datasource.dart';
import 'package:social_media_app/features/create_post/data/repositories/create_post_repository_impl.dart';
import 'package:social_media_app/features/create_post/domain/repositories/create_post_repository.dart';

import '../features/post_details/data/datasources/comment_remote_datasource.dart';
import '../features/post_details/data/repositories/comment_repository_impl.dart';
import '../features/post_details/domain/repositories/comment_repository.dart';
import '../features/post_details/domain/usecases/get_comments_usecase.dart';
import '../features/post_details/domain/usecases/add_comment_usecase.dart';
import '../features/post_details/domain/usecases/toggle_comment_like_usecase.dart';
import '../features/create_post/domain/usecases/create_post_usecase.dart';
import '../features/posts/data/datasources/post_remote_datasource.dart';
import 'data/profile_avatar_cache.dart';
import '../features/posts/data/repositories/post_repository_impl.dart';
import '../features/posts/domain/repositories/post_repository.dart';
import '../features/posts/domain/usecases/get_post_by_id_usecase.dart';
import '../features/posts/domain/usecases/get_posts_usecase.dart';
import '../features/posts/domain/usecases/delete_post_usecase.dart';
import '../features/posts/domain/usecases/toggle_post_like_usecase.dart';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:social_media_app/features/auth/data/datasources/auth_remote_data_source_impl.dart';
import 'package:social_media_app/features/auth/data/datasources/verification_remote_data_source_impl.dart';
import 'package:social_media_app/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:social_media_app/features/auth/data/repositories/verification_repository_impl.dart';
import 'package:social_media_app/features/auth/domain/repositories/verification_repository.dart';
import 'package:social_media_app/features/auth/domain/usecases/login.dart';
import 'package:social_media_app/features/auth/domain/usecases/reset_password.dart';
import 'package:social_media_app/features/auth/domain/usecases/send_reset_otp.dart';
import 'package:social_media_app/features/auth/domain/usecases/signup.dart';
import 'package:social_media_app/features/auth/domain/usecases/verification.dart';
import 'package:social_media_app/features/auth/domain/usecases/verify_reset_otp.dart';
import 'package:social_media_app/features/auth/presentation/bloc/verification/verification_cubit.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/get_unread_message_count.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/mark_messages_as_read.dart';
import 'package:social_media_app/features/chat/domain/usecases/chats/get_chats_with_unread_messages.dart';
import 'package:social_media_app/features/search/data/datasource/search_users_remote_data_source_impl.dart';
import 'package:social_media_app/features/chat/data/datasource/new_message_user_remote_data_sorce_impl.dart';
import 'package:social_media_app/features/search/data/repository/search_users_repository_impl.dart';
import 'package:social_media_app/features/chat/data/repository/new_message_user_repository_iml.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/get_or_create_chat.dart';
import 'package:social_media_app/features/search/domain/usecase/search_users_usecase.dart';
import 'package:social_media_app/features/chat/domain/usecases/new_message_search_users_usecase.dart';
import 'package:social_media_app/features/chat/domain/usecases/new_message_user_usecase.dart';
import 'package:social_media_app/features/profile/data/datasource/profile_remote_data_source_impl.dart';
import 'package:social_media_app/features/profile/data/repository/profile_repository_impl.dart';
import 'package:social_media_app/features/profile/domain/usecase/create_basic_profile.dart';
import 'package:social_media_app/features/profile/domain/usecase/get_profile.dart';
import 'package:social_media_app/features/profile/domain/usecase/save_profile.dart';
import 'package:social_media_app/features/profile/domain/usecase/update_profile.dart';
import 'package:social_media_app/features/chat/data/datasource/chat/chat_image_storage_data_source_impl.dart';
import 'package:social_media_app/features/chat/data/datasource/chat/chat_remote_data_source_impl.dart';
import 'package:social_media_app/features/chat/data/datasource/chats/chats_remote_data_source_impl.dart';
import 'package:social_media_app/features/chat/data/repository/chat_image_storage_repository_impl.dart';
import 'package:social_media_app/features/chat/data/repository/chat_repository_impl.dart';
import 'package:social_media_app/features/chat/data/repository/chats_repository_impl.dart';
import 'package:social_media_app/features/chat/domain/usecases/chats/delete_chat.dart';
import 'package:social_media_app/features/chat/domain/usecases/chats/get_chats.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/get_messages.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/send_message.dart';
import 'package:social_media_app/features/chat/domain/usecases/chat/upload_chat_image_usecase.dart';
import 'package:social_media_app/features/profile/domain/usecase/upload_profile_image.dart';

// Authentication

final firebaseAuth = FirebaseAuth.instance;
final authRemoteDataSource = AuthRemoteDataSourceImpl(firebaseAuth);
final authRepository = AuthRepositoryImpl(authRemoteDataSource);
final signupUseCase = SignupUseCase(authRepository);
final loginUseCase = LoginUseCase(authRepository);

final sendResetOtpUseCase = SendResetOtpUseCase(authRepository);
final verifyResetUseCase = VerifyResetUseCase(authRepository);
final resetPasswordUseCase = ResetPasswordUseCase(authRepository);

// Verification

final supabase = SupabaseClient(
  'https://lprernyrsvifiohgaenb.supabase.co',
  'sb_publishable_-9Nm3TUzEZp96f2r0PIyJA_Rp3tXjyc',
  accessToken: () async {
    final token = await FirebaseAuth.instance.currentUser?.getIdToken(false);

    return token;
  },
);

final verificationRemoteDataSource = VerificationRemoteDataSourceImpl(
  supabase,
  firebaseAuth,
);

final VerificationRepository verificationRepository =
    VerificationRepositoryImpl(verificationRemoteDataSource);

final verificationUseCase = VerificationUseCase(verificationRepository);

final verificationCubit = VerificationCubit(verificationUseCase);

// Complete Profile

final firestore = FirebaseFirestore.instance;
final profileDataSource = ProfileRemoteDataSourceImpl(
  firestore,
  firebaseAuth,
  supabase,
);
final profileRepository = ProfileRepositoryImpl(
  profileDataSource,
  firebaseAuth,
  firestore,
);
final getProfile = GetProfile(profileRepository);
final saveProfile = SaveProfile(profileRepository);
final uploadProfileImage = UploadProfileImage(profileRepository);

final createBasicProfile = CreateBasicProfile(profileRepository);
final updateProfile = UpdateProfile(profileRepository);

// Chat

final chatsRemoteDataSource = ChatsRemoteDataSourceImpl(
  firebaseAuth,
  firestore,
);
final chatsRepository = ChatsRepositoryImpl(chatsRemoteDataSource);
final getChatsUseCase = GetChatsUseCase(chatsRepository);
final deleteChatUseCase = DeleteChatUseCase(chatsRepository);
final getChatsWithUnreadMessagesUseCase = GetChatsWithUnreadMessagesUseCase(
  chatsRepository,
);

final newMessageUserRemoteDataSorce = NewMessageUserRemoteDataSorceImpl(
  firebaseAuth,
  firestore,
);
final newMessageUserRepository = NewMessageUserRepositoryImp(
  newMessageUserRemoteDataSorce,
);
final newMessageUserUseCase = NewMessageUserUsecase(newMessageUserRepository);
final newMessageSearchUsersUsecase = NewMessageSearchUsersUsecase(
  newMessageUserRepository,
);

final chatDataSource = ChatRemoteDataSourceImpl(firestore, firebaseAuth);
final chatRepository = ChatRepositoryImpl(chatDataSource);
final sendMessageUseCase = SendMessageUseCase(chatRepository);
final getMessagesUseCase = GetMessagesUseCase(chatRepository);
final getOrCreateChatUseCase = GetOrCreateChatUseCase(chatRepository);

final chatImageStorageDataSource = ChatImageStorageDataSourceImpl(
  Supabase.instance.client,
  firebaseAuth,
);

final chatImageStorageRepository = ChatImageStorageRepositoryImpl(
  chatImageStorageDataSource,
);

final uploadChatImageUseCase = UploadChatImageUseCase(
  chatImageStorageRepository,
);

final getUnreadMessageCountUseCase = GetUnreadMessageCountUseCase(
  chatRepository,
);

final markMessagesAsReadUseCase = MarkMessagesAsReadUseCase(chatRepository);

// Search

final searchUsersRemoteDataSource = SearchUsersRemoteDataSourceImpl(
  firebaseAuth,
  firestore,
);
final searchUsersRepository = SearchUsersRepositoryImpl(
  searchUsersRemoteDataSource,
);
final searchUsersUsecase = SearchUsersUsecase(searchUsersRepository);

// Following-Followers

final followRemoteDataSource = FollowRemoteDataSourceImpl(
  firebaseAuth,
  firestore,
);
final followRepository = FollowRepositoryImpl(followRemoteDataSource);
final addFollowUsecase = AddFollowUsecase(followRepository);
final deleteFollowingUsecase = DeleteFollowingUsecase(followRepository);
final isFollowingUsecase = IsFollowingUsecase(followRepository);
final followingCountUsecase = FollowingCountUseCase(followRepository);
final followersCountUsecase = FollowersCountUseCase(followRepository);
final getFollowingUsecase = GetFollowingUsecase(followRepository);
final getFollowersUsecase = GetFollowersUsecase(followRepository);
final deleteFollowersUsecase = DeleteFollowersUsecase(followRepository);

final GetIt sl = GetIt.instance;

void setupDependencies() {
  if (!sl.isRegistered<ProfileAvatarCache>()) {
    sl.registerLazySingleton<ProfileAvatarCache>(
      () => ProfileAvatarCache(firestore),
    );
  }
  // Home - Post and Comment
  /// datasources - lazy singletons
  sl.registerLazySingleton<PostRemoteDataSource>(
    () => PostRemoteDataSource(firestore, firebaseAuth, supabase),
  );
  sl.registerLazySingleton<CommentRemoteDataSource>(
    () => CommentRemoteDataSource(firestore, firebaseAuth),
  );
  sl.registerLazySingleton<CreatePostRemoteDataSource>(
    () => CreatePostRemoteDataSourceImpl(firestore, firebaseAuth, supabase),
  );

  // repositories
  sl.registerLazySingleton<PostRepository>(() => PostRepositoryImpl(sl()));
  sl.registerLazySingleton<CommentRepository>(
    () => CommentRepositoryImpl(sl()),
  );
  sl.registerLazySingleton<CreatePostRepository>(
    () => CreatePostRepositoryImpl(sl()),
  );

  // usecases - factory new instance in each call
  sl.registerFactory(() => GetPostsUseCase(sl()));
  sl.registerFactory(() => DeletePostUseCase(sl()));
  sl.registerFactory(() => GetPostByIdUseCase(sl()));
  sl.registerFactory(() => TogglePostLikeUseCase(sl()));
  sl.registerFactory(() => CreatePostUseCase(sl()));
  //------------------
  sl.registerFactory(() => GetCommentsUseCase(sl()));
  sl.registerFactory(() => AddCommentUseCase(sl()));
  sl.registerFactory(() => ToggleCommentLikeUseCase(sl()));
}
