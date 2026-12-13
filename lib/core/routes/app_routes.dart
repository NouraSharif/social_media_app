class AppRoutes {
  AppRoutes._();

  // Authentication
  static const String splash = '/splash';

  static const String auth = '/auth';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String resetPassword = '/resetpassword';
  static const String checkEmail = '/checkemail';
  static const String newPassword = '/newpassword';
  static const String verification = '/verification';
  static const String completeProfile = '/completeprofile';

  // Home
  static const home = '/home';
  static const profile = '/profile';
  static const createPost = '/create-post';
  static const postDetails = '/post-details/:postId';
  static String postDetailsPath(String postId) => '/post-details/$postId';

  //
  static const community = '/community';

  // Chatting
  static const String messages = '/messages';
  static const String searchChat = '/searchchat';
  static const String chat = '/chat';

  // Following and Followers
  static const String userProfile = '/userprofile';
  static const String followingProfile = '/followingprofile';
  static const String followersProfile = '/followersprofile';
}
