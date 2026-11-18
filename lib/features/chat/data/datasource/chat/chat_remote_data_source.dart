import 'package:social_media_app/features/chat/domain/entities/message.dart';

abstract class ChatRemoteDataSource {
  Future<void> sendMessage(Message message);
  Stream<List<Message>> getMessages(String chatId);
  Future<String> getOrCreateChat(String otherUserId);
  Future<int> getUnreadMessageCount(String chatId);
  Future<void> markMessagesAsRead(String chatId);
}
