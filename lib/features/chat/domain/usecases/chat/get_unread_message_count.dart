import 'package:social_media_app/features/chat/domain/repository/chat_repository.dart';

class GetUnreadMessageCountUseCase {
  final ChatRepository repository;
  const GetUnreadMessageCountUseCase(this.repository);

  Future<int> call(String chatId) {
    return repository.getUnreadMessageCount(chatId);
  }
}
