import 'package:social_media_app/features/chat/domain/entities/chat.dart';
import 'package:social_media_app/features/chat/domain/repository/chats_repository.dart';

class GetChatsWithUnreadMessagesUseCase {
  final ChatsRepository repository;
  const GetChatsWithUnreadMessagesUseCase(this.repository);

  Stream<List<ChatEntity>> call() {
    return repository.getChatsWithUnreadMessages();
  }
}
