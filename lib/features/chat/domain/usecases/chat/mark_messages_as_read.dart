import 'package:social_media_app/features/chat/domain/repository/chat_repository.dart';

class MarkMessagesAsReadUseCase {
  final ChatRepository repository;
  const MarkMessagesAsReadUseCase(this.repository);

  Future<void> call(String chatId) {
    return repository.markMessagesAsRead(chatId);
  }
}
